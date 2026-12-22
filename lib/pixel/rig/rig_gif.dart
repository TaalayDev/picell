import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show compute;
import 'package:image/image.dart' as img;

import '../../data/models/layer.dart';
import '../../data/models/rig/rig.dart';
import '../../gifencoder/gifencoder.dart' as gifencoder;
import '../pixel_utils.dart';
import 'rig_baker.dart';

/// What [encodeRigGif] needs, in a form an isolate can receive.
typedef RigGifJob = ({List<Uint32List> frames, int width, int height, int scale, int fps});

/// Extended job supporting an optional opaque background [matteColor].
typedef RigGifOptionsJob = ({List<Uint32List> frames, int width, int height, int scale, int fps, int? matteColor});

/// Encodes already-composited frames as an animated GIF, each pixel enlarged
/// [scale] times (nearest neighbour, so pixel art stays crisp).
///
/// Top-level so it can run on an isolate. Transparent pixels stay
/// transparent; partly transparent ones are snapped to opaque or clear,
/// since GIF only has 1-bit transparency.
Uint8List encodeRigGif(RigGifJob job) => encodeRigGifWithOptions((
      frames: job.frames,
      width: job.width,
      height: job.height,
      scale: job.scale,
      fps: job.fps,
      matteColor: null,
    ));

/// Like [encodeRigGif], with optional [matteColor] (0xAARRGGBB) flattening.
Uint8List encodeRigGifWithOptions(RigGifOptionsJob job) {
  final outWidth = job.width * job.scale, outHeight = job.height * job.scale;
  final gif = gifencoder.GifBuffer(outWidth, outHeight);
  final matte = job.matteColor;

  for (final frame in job.frames) {
    final straight = Uint32List.fromList(frame);
    if (matte != null) {
      final mr = (matte >> 16) & 0xFF;
      final mg = (matte >> 8) & 0xFF;
      final mb = matte & 0xFF;
      for (var i = 0; i < straight.length; i++) {
        final pixel = straight[i];
        final a = (pixel >> 24) & 0xFF;
        if (a == 0) {
          straight[i] = (255 << 24) | (mr << 16) | (mg << 8) | mb;
        } else if (a < 255) {
          final sa = a / 255.0;
          final inv = 1.0 - sa;
          final r = (((pixel >> 16) & 0xFF) * sa + mr * inv).round().clamp(0, 255);
          final g = (((pixel >> 8) & 0xFF) * sa + mg * inv).round().clamp(0, 255);
          final b = ((pixel & 0xFF) * sa + mb * inv).round().clamp(0, 255);
          straight[i] = (255 << 24) | (r << 16) | (g << 8) | b;
        }
      }
    } else {
      // Layer opacity leaves colours scaled by their alpha; undo that for the
      // pixels that survive the 1-bit cut, so they keep their real colour.
      for (var i = 0; i < straight.length; i++) {
        final pixel = straight[i];
        final a = (pixel >> 24) & 0xFF;
        if (a == 0 || a == 255) continue;
        if (a < 128) {
          straight[i] = 0;
          continue;
        }
        final k = 255.0 / a;
        final r = (((pixel >> 16) & 0xFF) * k).round().clamp(0, 255);
        final g = (((pixel >> 8) & 0xFF) * k).round().clamp(0, 255);
        final b = ((pixel & 0xFF) * k).round().clamp(0, 255);
        straight[i] = (255 << 24) | (r << 16) | (g << 8) | b;
      }
    }

    final sized = job.scale == 1
        ? straight
        : PixelUtils.resizeWithImagePackage(
            straight,
            job.width,
            job.height,
            outWidth,
            outHeight,
            interpolation: img.Interpolation.nearest,
          );
    gif.add(PixelUtils.aarrggbbToRgbaForGif(sized));
  }
  return Uint8List.fromList(gif.build(job.fps));
}

/// Top-level PNG sprite sheet encoder: packs [rows] (one row per clip, frames
/// left to right) enlarged by [scale] using crisp nearest-neighbour scaling.
Uint8List encodeRigSpriteSheet(
  ({List<List<Uint32List>> rows, int width, int height, int scale}) job,
) {
  final maxCols = job.rows.fold<int>(0, (m, r) => math.max(m, r.length));
  if (maxCols == 0 || job.rows.isEmpty) return Uint8List(0);
  final s = job.scale.clamp(1, 16);
  final cellW = job.width * s;
  final cellH = job.height * s;
  final sheet = img.Image(width: cellW * maxCols, height: cellH * job.rows.length, numChannels: 4);

  for (var r = 0; r < job.rows.length; r++) {
    final row = job.rows[r];
    for (var c = 0; c < row.length; c++) {
      final frame = row[c];
      final ox = c * cellW;
      final oy = r * cellH;
      for (var y = 0; y < job.height; y++) {
        for (var x = 0; x < job.width; x++) {
          final px = frame[y * job.width + x];
          final a = (px >> 24) & 0xFF;
          if (a == 0) continue;
          final red = (px >> 16) & 0xFF;
          final green = (px >> 8) & 0xFF;
          final blue = px & 0xFF;
          for (var sy = 0; sy < s; sy++) {
            for (var sx = 0; sx < s; sx++) {
              sheet.setPixelRgba(ox + x * s + sx, oy + y * s + sy, red, green, blue, a);
            }
          }
        }
      }
    }
  }
  return Uint8List.fromList(img.encodePng(sheet));
}

/// Renders a rig's clip as a GIF or PNG sprite sheet.
abstract final class RigGif {
  /// The enlargement that brings a [width] x [height] sprite to about
  /// [target] pixels on its longer side (never below 1, never past 1024).
  static int scaleFor(int width, int height, {int target = 256}) {
    final longest = math.max(width, height);
    return (target ~/ longest).clamp(1, math.max(1, 1024 ~/ longest));
  }

  /// Bakes [rig]'s selected clip against [restLayers] and encodes it. Uses the
  /// rig as it is now, unsaved edits included. The encoding runs on an
  /// isolate. Throws a [StateError] if the rig has nothing to animate.
  static Future<Uint8List> render({
    required Rig rig,
    required List<Layer> restLayers,
    required int width,
    required int height,
    int target = 256,
    int? scale,
    int? matteColor,
  }) async {
    if (rig.clips.isEmpty ||
        (rig.activeClip!.keyframes.isEmpty &&
            rig.activeClip!.ikKeyframes.isEmpty &&
            rig.activeClip!.orderKeyframes.isEmpty &&
            rig.activeClip!.swapKeyframes.isEmpty &&
            rig.activeClip!.freezes.isEmpty)) {
      throw StateError('The rig has no keyframes to preview.');
    }
    final clip = rig.activeClip!;
    final frames = await RigBaker.bakeClipInBackground(
      rig: rig,
      clip: clip,
      width: width,
      height: height,
      layers: restLayers,
    );
    return compute(encodeRigGifWithOptions, (
      frames: frames,
      width: width,
      height: height,
      scale: scale ?? scaleFor(width, height, target: target),
      fps: clip.fps,
      matteColor: matteColor,
    ));
  }

  /// Renders the active clip (or all bakeable clips when [allClips] is true)
  /// as a crisp nearest-neighbour PNG sprite sheet.
  static Future<Uint8List> renderSpriteSheet({
    required Rig rig,
    required List<Layer> restLayers,
    required int width,
    required int height,
    int scale = 1,
    bool allClips = false,
  }) async {
    final clips = allClips
        ? [
            for (final c in rig.clips)
              if (c.keyframes.isNotEmpty ||
                  c.ikKeyframes.isNotEmpty ||
                  c.orderKeyframes.isNotEmpty ||
                  c.swapKeyframes.isNotEmpty ||
                  c.freezes.isNotEmpty)
                c,
          ]
        : [if (rig.activeClip != null) rig.activeClip!];
    if (clips.isEmpty) throw StateError('The rig has no keyframes to export.');

    final rows = <List<Uint32List>>[];
    for (final clip in clips) {
      rows.add(await RigBaker.bakeClipInBackground(
        rig: rig,
        clip: clip,
        width: width,
        height: height,
        layers: restLayers,
      ));
    }
    return compute(encodeRigSpriteSheet, (rows: rows, width: width, height: height, scale: scale));
  }
}
