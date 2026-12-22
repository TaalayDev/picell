import 'dart:typed_data';
import 'dart:ui';

import '../../data/models/rig/rig.dart';

/// Edits which bone owns which pixels of a layer, so one layer can be split
/// across several bones. Pure: returns new part lists and masks, never
/// modifies its inputs (undo snapshots may alias them).
abstract final class RigInfluencePaint {
  /// Gives the canvas pixels [pixels] (indices into a `width * height` grid)
  /// of [layerKey] to [boneId], taking them from whichever bone owned them.
  /// A null [boneId] erases: the pixels end up owned by nobody and stay still.
  ///
  /// A part without a mask owns the whole layer, so it is turned into an
  /// explicit mask first. Parts left with no pixels are dropped, and a part
  /// that owns everything goes back to having no mask. Part order, ids and
  /// draw order of untouched parts are kept; [drawOrder] and [newId] are used
  /// only when [boneId] gets its first part on this layer.
  static List<RigPart> paint(
    List<RigPart> parts, {
    required String layerKey,
    required String? boneId,
    required Iterable<int> pixels,
    required int width,
    required int height,
    required int drawOrder,
    required String Function() newId,
  }) {
    final size = width * height;
    final targets = [
      for (final p in pixels)
        if (p >= 0 && p < size) p,
    ];
    if (targets.isEmpty) return parts;

    final out = <RigPart>[];
    RigPart? mine;
    for (final part in parts) {
      if (part.layerKey != layerKey || part.attachmentId != null) {
        out.add(part);
        continue;
      }
      final mask = part.mask == null ? (Uint8List(size)..fillRange(0, size, 1)) : Uint8List.fromList(part.mask!);
      if (part.boneId == boneId) {
        for (final p in targets) {
          mask[p] = 1;
        }
        mine = part.copyWith(mask: () => mask);
        out.add(mine);
        continue;
      }
      var changed = false;
      for (final p in targets) {
        if (mask[p] != 0) {
          mask[p] = 0;
          changed = true;
        }
      }
      out.add(changed ? part.copyWith(mask: () => mask) : part);
    }

    if (boneId != null && mine == null) {
      final mask = Uint8List(size);
      for (final p in targets) {
        mask[p] = 1;
      }
      out.add(RigPart(id: newId(), boneId: boneId, layerKey: layerKey, mask: mask, drawOrder: drawOrder));
    }

    return _normalized(out, layerKey, size);
  }

  static List<RigPart> _normalized(List<RigPart> parts, String layerKey, int size) {
    final result = <RigPart>[];
    for (final part in parts) {
      final mask = part.mask;
      if (part.layerKey != layerKey || part.attachmentId != null || mask == null) {
        result.add(part);
        continue;
      }
      var owned = 0;
      for (final v in mask) {
        if (v != 0) owned++;
      }
      if (owned == 0) continue;
      result.add(owned == size ? part.copyWith(mask: () => null) : part);
    }
    return result;
  }

  /// Pixel indices of a round brush of [diameter] pixels centred on the
  /// pixel containing ([x], [y]), clipped to the canvas.
  static List<int> brush(double x, double y, int diameter, int width, int height) {
    final cx = x.floor(), cy = y.floor();
    final r = diameter / 2;
    final lo = -(diameter ~/ 2);
    final centre = lo + r;
    final out = <int>[];
    for (var dy = lo; dy < lo + diameter; dy++) {
      for (var dx = lo; dx < lo + diameter; dx++) {
        final ox = dx + .5 - centre, oy = dy + .5 - centre;
        // Keep 3px and smaller brushes square-ish so they never lose pixels.
        if (diameter > 3 && ox * ox + oy * oy > r * r) continue;
        final px = cx + dx, py = cy + dy;
        if (px < 0 || py < 0 || px >= width || py >= height) continue;
        out.add(py * width + px);
      }
    }
    return out;
  }

  /// Returns all 4-connected opaque pixel indices belonging to the contiguous
  /// island containing ([x], [y]) in [pixels]. Empty if the seed is out of
  /// bounds or transparent.
  static List<int> connectedIsland(double x, double y, Uint32List pixels, int width, int height) {
    final sx = x.floor(), sy = y.floor();
    if (sx < 0 || sy < 0 || sx >= width || sy >= height) return const [];
    final start = sy * width + sx;
    if (start >= pixels.length || (pixels[start] >> 24) == 0) return const [];

    final visited = Uint8List(width * height);
    final queue = <int>[start];
    visited[start] = 1;
    final out = <int>[];

    for (var head = 0; head < queue.length; head++) {
      final i = queue[head];
      out.add(i);
      final px = i % width;
      final py = i ~/ width;
      if (px > 0) {
        final n = i - 1;
        if (visited[n] == 0 && (pixels[n] >> 24) != 0) {
          visited[n] = 1;
          queue.add(n);
        }
      }
      if (px + 1 < width) {
        final n = i + 1;
        if (visited[n] == 0 && (pixels[n] >> 24) != 0) {
          visited[n] = 1;
          queue.add(n);
        }
      }
      if (py > 0) {
        final n = i - width;
        if (visited[n] == 0 && (pixels[n] >> 24) != 0) {
          visited[n] = 1;
          queue.add(n);
        }
      }
      if (py + 1 < height) {
        final n = i + width;
        if (visited[n] == 0 && (pixels[n] >> 24) != 0) {
          visited[n] = 1;
          queue.add(n);
        }
      }
    }
    return out;
  }

  /// Automatically partitions every opaque pixel of [layerKey] across [bones]
  /// by nearest bone segment, creating explicit editable masks so the user can
  /// refine the result with the influence brush.
  static List<RigPart> autoWeightLayer(
    List<RigPart> parts, {
    required List<Bone> bones,
    required String layerKey,
    required Uint32List pixels,
    required int width,
    required int height,
    required int drawOrder,
    required String Function() newId,
  }) {
    if (bones.isEmpty) return parts;
    final size = width * height;
    if (pixels.length != size) return parts;

    final masks = <String, Uint8List>{};
    final counts = <String, int>{};

    for (var i = 0; i < size; i++) {
      if ((pixels[i] >> 24) == 0) continue;
      final point = Offset((i % width) + 0.5, (i ~/ width) + 0.5);
      var bestBone = bones.first;
      var bestDist = double.infinity;
      for (final bone in bones) {
        final axis = bone.tail - bone.head;
        final len2 = axis.distanceSquared;
        final v = point - bone.head;
        final t = len2 == 0 ? 0.0 : ((v.dx * axis.dx + v.dy * axis.dy) / len2).clamp(0.0, 1.0);
        final d = (point - bone.head - axis * t).distanceSquared;
        if (d < bestDist) {
          bestDist = d;
          bestBone = bone;
        }
      }
      final mask = masks.putIfAbsent(bestBone.id, () => Uint8List(size));
      mask[i] = 1;
      counts[bestBone.id] = (counts[bestBone.id] ?? 0) + 1;
    }

    if (masks.isEmpty) return parts;

    // Keep untouched parts and socket attachments; replace rigid parts of layerKey.
    final out = <RigPart>[
      for (final p in parts)
        if (p.layerKey != layerKey || p.attachmentId != null) p,
    ];
    for (final entry in masks.entries) {
      final isWhole = masks.length == 1 && counts[entry.key] == size;
      out.add(RigPart(
        id: newId(),
        boneId: entry.key,
        layerKey: layerKey,
        mask: isWhole ? null : entry.value,
        drawOrder: drawOrder,
      ));
    }
    return out;
  }
}
