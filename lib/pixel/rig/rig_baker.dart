import 'dart:isolate';
import 'dart:typed_data';

import '../../data/models/layer.dart';
import '../../data/models/rig/rig.dart';
import '../pixel_utils.dart';
import 'affine2.dart';
import 'part_rasterizer.dart';
import 'pose_interpolator.dart';
import 'rig_solver.dart';
import 'rotsprite.dart';
import 'rig_layer_influences.dart';

/// Turns a [Rig] and one of its [RigClip]s into pixel frames.
///
/// Pure: reads the rest-pose [layers] and returns fresh buffers, so it can be
/// run on an isolate and never touches state that undo snapshots may alias.
class RigBaker {
  final Rig rig;
  final int width;
  final int height;

  /// Rest-pose layers carrying `Layer.stableKey`s that the parts refer to.
  final List<Layer> layers;

  final Map<String, Uint32List> _partCache = {};
  final Map<String, RotSpriteSource> _sprites = {};
  late final _parts = RigLayerInfluences.resolve(rig, width, height);

  RigBaker({required this.rig, required this.width, required this.height, required this.layers});

  /// The composite of every layer at [time] of [clip]: parts moved by their
  /// bones, plus layers no bone drives, which stay where they are. Always a
  /// new buffer.
  Uint32List bakeFrame(RigClip clip, double time) {
    final world = RigSolver.solveClip(rig, clip, time).world;
    final bones = {for (final bone in rig.bones) bone.id: bone};
    final byKey = {
      for (final layer in layers)
        if (layer.stableKey != null) layer.stableKey!: layer,
    };
    final boundKeys = {for (final part in _parts) part.layerKey};
    final orderOffsets = PoseInterpolator.sampleOrder(clip, time);
    final swaps = PoseInterpolator.sampleSwaps(clip, time);
    // Any layer referenced by a slot swap keyframe is treated as a swap variant
    // rather than an always-on static background layer.
    final swapVariantKeys = {
      for (final k in clip.swapKeyframes)
        if (k.layerKey != null) k.layerKey!,
    };

    // Everything to draw, with its stacking position. Parts carry the order
    // the editor gave them (their layer's position); still layers use their
    // own position, so both interleave exactly like the layer stack.
    // A moved part sits half a step past the layer it lands on, so it never
    // ties with that layer.
    double orderOf(RigPart part) {
      final offset = orderOffsets[part.boneId] ?? 0;
      return part.drawOrder + offset + (offset == 0 ? 0 : (offset > 0 ? .5 : -.5));
    }

    final entries = <({double order, Layer layer, RigPart? part})>[
      for (final part in _parts)
        if (byKey[swaps[part.boneId] ?? part.layerKey] case final layer?)
          (
            order: orderOf(part),
            layer: layer,
            // When swapped to another layer, clear any pixel mask that belonged
            // to the original layer so the full replacement sprite draws cleanly.
            part: swaps.containsKey(part.boneId) && swaps[part.boneId] != part.layerKey
                ? part.copyWith(layerKey: swaps[part.boneId]!, mask: () => null)
                : part,
          ),
      for (final (index, layer) in layers.indexed)
        if (layer.stableKey == null ||
            (!boundKeys.contains(layer.stableKey) && !swapVariantKeys.contains(layer.stableKey)))
          (order: index.toDouble(), layer: layer, part: null),
    ];
    // Lowest first: composite bottom-to-top using Porter-Duff source-over so
    // semi-transparent pixels and layer opacity < 1 blend naturally over
    // background layers while opaque pixels overwrite at zero extra cost.
    entries.sort((p, q) => p.order.compareTo(q.order));

    final bridge = rig.settings.bridgeJointGaps;
    final snapGrid = rig.settings.snapJointsToPixelGrid;
    final cleanOrphans = rig.settings.cleanOrphanPixels;

    // Track per-layer composite buffers when gap bridging is enabled so
    // cracks between split parts of the same layer can be healed cleanly
    // without touching outer silhouettes or unrelated layers.
    final splitLayerCounts = <String, int>{};
    if (bridge) {
      for (final entry in entries) {
        final p = entry.part;
        if (p != null && p.attachmentId == null) {
          splitLayerCounts[p.layerKey] = (splitLayerCounts[p.layerKey] ?? 0) + 1;
        }
      }
    }

    final bridgedPixels = <String, Uint32List>{};
    final bridgedOwners = <String, Int16List>{};
    final bridgedOrder = <String, double>{};
    final bridgedLayer = <String, Layer>{};
    var ownerCounter = 1;

    final drawSteps = <({double order, Layer layer, Uint32List pixels})>[];

    for (final entry in entries) {
      final layer = entry.layer;
      if (!layer.isVisible || layer.opacity <= 0) continue;

      final Uint32List pixels;
      final part = entry.part;
      if (part == null) {
        pixels = layer.processedPixels(width, height);
      } else {
        final bone = bones[part.boneId];
        if (bone == null) continue;
        var transform = world[bone.id] ?? Affine2.identity;
        final socket = rig.attachments.where((a) => a.id == part.attachmentId).firstOrNull;
        if (socket != null) {
          final pivot = part.pivotOverride ?? bone.head;
          transform = Affine2.translation(-pivot.dx, -pivot.dy).then(RigSolver.attachmentTransform(rig, socket, world));
        } else if (snapGrid) {
          transform = transform.withIntegerDisplacementAt(bone.head);
        }
        pixels = _rasterize(part, layer, transform, cleanOrphans: cleanOrphans);

        if (bridge && part.attachmentId == null && (splitLayerCounts[part.layerKey] ?? 0) >= 2) {
          final buf = bridgedPixels.putIfAbsent(part.layerKey, () => Uint32List(width * height));
          final own = bridgedOwners.putIfAbsent(part.layerKey, () => Int16List(width * height));
          bridgedOrder[part.layerKey] = entry.order;
          bridgedLayer[part.layerKey] = layer;
          final tag = ownerCounter++;
          for (var i = 0; i < buf.length; i++) {
            final src = pixels[i];
            if (src == 0) continue;
            buf[i] = src;
            own[i] = tag;
          }
          continue;
        }
      }
      drawSteps.add((order: entry.order, layer: layer, pixels: pixels));
    }

    for (final key in bridgedPixels.keys) {
      final buf = bridgedPixels[key]!;
      final own = bridgedOwners[key]!;
      bridgeSplitGaps(buf, own, width, height);
      drawSteps.add((order: bridgedOrder[key]!, layer: bridgedLayer[key]!, pixels: buf));
    }

    drawSteps.sort((p, q) => p.order.compareTo(q.order));

    final out = Uint32List(width * height);
    for (final step in drawSteps) {
      final pixels = step.pixels;
      final opacity = step.layer.opacity.clamp(0.0, 1.0);
      for (var i = 0; i < out.length; i++) {
        final src = pixels[i];
        if (src == 0) continue;
        final srcAlphaByte = (src >> 24) & 0xFF;
        if (srcAlphaByte == 0) continue;
        if (srcAlphaByte == 255 && opacity >= 1.0) {
          out[i] = src;
          continue;
        }
        final dst = out[i];
        if (dst == 0) {
          out[i] = PixelUtils.applyAlpha(src, opacity);
          continue;
        }
        out[i] = _blendSourceOver(dst, src, opacity);
      }
    }
    return out;
  }

  /// Heals 1px seam cracks between two distinct parts of the same split layer.
  ///
  /// Only fills empty pixels that touch at least two different part IDs among
  /// their 4-connected (or opposite diagonal) neighbours, using a neighbouring
  /// source colour so the palette is strictly preserved and outer silhouettes
  /// are never bloated.
  static void bridgeSplitGaps(Uint32List pixels, Int16List owners, int width, int height) {
    final filled = <(int, int)>[];
    for (var y = 0; y < height; y++) {
      for (var x = 0; x < width; x++) {
        final i = y * width + x;
        if (pixels[i] != 0) continue;

        int firstOwner = 0;
        int firstColor = 0;
        var hasSecondOwner = false;

        void check(int nx, int ny) {
          if (nx < 0 || ny < 0 || nx >= width || ny >= height) return;
          final ni = ny * width + nx;
          final o = owners[ni];
          if (o == 0) return;
          if (firstOwner == 0) {
            firstOwner = o;
            firstColor = pixels[ni];
          } else if (o != firstOwner) {
            hasSecondOwner = true;
          }
        }

        check(x - 1, y);
        check(x + 1, y);
        check(x, y - 1);
        check(x, y + 1);

        if (hasSecondOwner) {
          filled.add((i, firstColor));
        }
      }
    }
    for (final (i, color) in filled) {
      pixels[i] = color;
    }
  }

  /// Removes isolated 1px speckles that have zero 8-connected opaque neighbours.
  static Uint32List removeOrphanPixels(Uint32List input, int width, int height) {
    var opaqueCount = 0;
    for (var i = 0; i < input.length; i++) {
      if (input[i] != 0) opaqueCount++;
    }
    if (opaqueCount <= 1) return input;
    final out = Uint32List.fromList(input);
    for (var y = 0; y < height; y++) {
      for (var x = 0; x < width; x++) {
        final i = y * width + x;
        if (input[i] == 0) continue;
        var hasNeighbor = false;
        for (var dy = -1; dy <= 1 && !hasNeighbor; dy++) {
          final ny = y + dy;
          if (ny < 0 || ny >= height) continue;
          for (var dx = -1; dx <= 1; dx++) {
            if (dx == 0 && dy == 0) continue;
            final nx = x + dx;
            if (nx < 0 || nx >= width) continue;
            if (input[ny * width + nx] != 0) {
              hasNeighbor = true;
              break;
            }
          }
        }
        if (!hasNeighbor) out[i] = 0;
      }
    }
    return out;
  }

  /// Straight ARGB Porter-Duff source-over blending with layer [opacity].
  static int _blendSourceOver(int dst, int src, double opacity) {
    final sa = (((src >> 24) & 0xFF) / 255.0) * opacity;
    if (sa <= 0) return dst;
    if (sa >= 1.0) return src;
    final da = ((dst >> 24) & 0xFF) / 255.0;
    final invSa = 1.0 - sa;
    final outA = sa + da * invSa;
    if (outA <= 0) return 0;

    final sr = (src >> 16) & 0xFF;
    final sg = (src >> 8) & 0xFF;
    final sb = src & 0xFF;
    final dr = (dst >> 16) & 0xFF;
    final dg = (dst >> 8) & 0xFF;
    final db = dst & 0xFF;

    final r = ((sr * sa + dr * da * invSa) / outA).round().clamp(0, 255);
    final g = ((sg * sa + dg * da * invSa) / outA).round().clamp(0, 255);
    final b = ((sb * sa + db * da * invSa) / outA).round().clamp(0, 255);
    final a = (outA * 255.0).round().clamp(0, 255);
    return (a << 24) | (r << 16) | (g << 8) | b;
  }

  /// One buffer per frame of [clip], times `0 .. length - 1`.
  List<Uint32List> bakeClip(RigClip clip) => [for (var t = 0; t < clip.length; t++) bakeFrame(clip, t.toDouble())];

  /// Below this many canvas pixels times frames a clip bakes in a moment,
  /// so it stays on the calling isolate; above it the UI would stall.
  static const backgroundThreshold = 128 * 128 * 24;

  /// [bakeClip] for [rig]'s [clip] without blocking the UI: big jobs run on
  /// a background isolate, which sends the frames back one by one and
  /// reports [onProgress] (0..1) as it goes. Small jobs bake right here.
  static Future<List<Uint32List>> bakeClipInBackground({
    required Rig rig,
    required RigClip clip,
    required int width,
    required int height,
    required List<Layer> layers,
    void Function(double progress)? onProgress,
  }) async {
    if (width * height * clip.length <= backgroundThreshold) {
      final frames = RigBaker(rig: rig, width: width, height: height, layers: layers).bakeClip(clip);
      onProgress?.call(1);
      return frames;
    }

    // The rig with this clip active, and the layers, travel as JSON.
    final job = (
      rig: rig.copyWith(clips: [clip], activeClipId: () => clip.id).toJson(),
      layers: [for (final layer in layers) layer.toJson()],
      width: width,
      height: height,
    );
    final port = ReceivePort();
    final frames = <Uint32List>[];
    try {
      await Isolate.spawn(_bakeOnIsolate, (port.sendPort, job), onError: port.sendPort, onExit: port.sendPort);
      await for (final message in port) {
        switch (message) {
          case TransferableTypedData():
            frames.add(message.materialize().asUint32List());
            onProgress?.call(frames.length / clip.length);
          case [final Object? error, final Object? stack]:
            throw RemoteError('$error', '$stack');
          case null:
            break; // the isolate exited
        }
        if (message == null || frames.length == clip.length) break;
      }
    } finally {
      port.close();
    }
    if (frames.length != clip.length) {
      throw StateError('Baking stopped after ${frames.length} of ${clip.length} frames.');
    }
    return frames;
  }

  static void _bakeOnIsolate(
    (SendPort, ({Map<String, dynamic> rig, List<Map<String, dynamic>> layers, int width, int height})) request,
  ) {
    final (port, job) = request;
    final rig = Rig.fromJson(job.rig);
    final clip = rig.activeClip!;
    final baker = RigBaker(
      rig: rig,
      width: job.width,
      height: job.height,
      layers: [for (final json in job.layers) Layer.fromJson(json)],
    );
    for (var t = 0; t < clip.length; t++) {
      port.send(TransferableTypedData.fromList([baker.bakeFrame(clip, t.toDouble())]));
    }
  }

  // Equal poses recur constantly (snapped angles, stepped easing, loops), so
  // a rasterized part is reused whenever its transform repeats. Cached
  // buffers are only read by bakeFrame, never handed out.
  Uint32List _rasterize(RigPart part, Layer layer, Affine2 transform, {bool cleanOrphans = false}) {
    final key = '${part.id}|${layer.id}|${transform.cacheKey}|${cleanOrphans ? 1 : 0}';
    final cached = _partCache[key];
    if (cached != null) return cached;

    Uint32List drawn;
    if (rig.settings.rotationModeFor(part.layerKey) == RigRotationMode.rotsprite) {
      // The enlarged image is built once per part; poses only sample it.
      final sprite = _sprites[part.id] ??=
          RotSpriteSource(layer.processedPixels(width, height), width, height, mask: part.mask);
      drawn = sprite.rasterize(transform);
    } else {
      drawn = PartRasterizer.rasterize(
        layer.processedPixels(width, height),
        width,
        height,
        transform,
        mask: part.mask,
      );
    }
    if (cleanOrphans && !RotSpriteSource.isAxisAligned(transform)) {
      drawn = removeOrphanPixels(drawn, width, height);
    }
    return _partCache[key] = drawn;
  }
}
