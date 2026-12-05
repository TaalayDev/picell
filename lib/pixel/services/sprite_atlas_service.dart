import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import '../../data.dart';

/// Tight non-transparent pixel bounding box for a frame.
class SpriteTrimBounds {
  const SpriteTrimBounds({
    required this.x,
    required this.y,
    required this.w,
    required this.h,
  });

  final int x;
  final int y;
  final int w;
  final int h;
}

/// Generates game-engine sprite sheet metadata (Aseprite JSON Hash/Array,
/// Godot SpriteFrames `.tres`) and computes tight trim bounds / power-of-two
/// sheet sizes.
abstract final class SpriteAtlasService {
  /// Returns the smallest power of two `>= value` (minimum 1).
  static int nextPowerOfTwo(int value) {
    if (value <= 1) return 1;
    var p = 1;
    while (p < value) {
      p <<= 1;
    }
    return p;
  }

  /// Computes the tight non-transparent bounding box across visible layers of [frame].
  static SpriteTrimBounds computeTrimBounds(
    AnimationFrame frame,
    int width,
    int height,
  ) {
    var minX = width;
    var minY = height;
    var maxX = -1;
    var maxY = -1;

    for (final layer in frame.layers) {
      if (!layer.isVisible || layer.opacity == 0) continue;
      final pixels = layer.processedPixels(width, height);
      for (var y = 0; y < height; y++) {
        final row = y * width;
        for (var x = 0; x < width; x++) {
          if (((pixels[row + x] >> 24) & 0xFF) != 0) {
            if (x < minX) minX = x;
            if (y < minY) minY = y;
            if (x > maxX) maxX = x;
            if (y > maxY) maxY = y;
          }
        }
      }
    }

    if (maxX < minX || maxY < minY) {
      return const SpriteTrimBounds(x: 0, y: 0, w: 1, h: 1);
    }
    return SpriteTrimBounds(
      x: minX,
      y: minY,
      w: maxX - minX + 1,
      h: maxY - minY + 1,
    );
  }

  /// Builds an Aseprite-compatible JSON Hash atlas (supported by Godot, Unity,
  /// Phaser 3, PixiJS, and LibGDX importers).
  static String encodeAsepriteJson({
    required String imageFileName,
    required List<AnimationFrame> frames,
    required List<AnimationStateModel> states,
    required int frameWidth,
    required int frameHeight,
    required int columns,
    int spacing = 0,
    int scale = 1,
    bool trim = false,
    bool powerOfTwoSheet = false,
  }) {
    final cols = math.max(1, columns);
    final rows = frames.isEmpty ? 1 : (frames.length / cols).ceil();
    final cellW = frameWidth * scale;
    final cellH = frameHeight * scale;
    final rawSheetW = cols * cellW + (cols - 1) * spacing;
    final rawSheetH = rows * cellH + (rows - 1) * spacing;
    final sheetW = powerOfTwoSheet ? nextPowerOfTwo(rawSheetW) : rawSheetW;
    final sheetH = powerOfTwoSheet ? nextPowerOfTwo(rawSheetH) : rawSheetH;

    final framesMap = <String, dynamic>{};
    for (var i = 0; i < frames.length; i++) {
      final frame = frames[i];
      final col = i % cols;
      final row = i ~/ cols;
      final x = col * (cellW + spacing);
      final y = row * (cellH + spacing);
      final bounds = trim
          ? computeTrimBounds(frame, frameWidth, frameHeight)
          : SpriteTrimBounds(x: 0, y: 0, w: frameWidth, h: frameHeight);
      final key = '${frame.name.isEmpty ? 'frame_$i' : frame.name} #$i';

      framesMap[key] = {
        'frame': {'x': x, 'y': y, 'w': cellW, 'h': cellH},
        'rotated': false,
        'trimmed': trim,
        'spriteSourceSize': {
          'x': bounds.x * scale,
          'y': bounds.y * scale,
          'w': bounds.w * scale,
          'h': bounds.h * scale,
        },
        'sourceSize': {'w': cellW, 'h': cellH},
        'duration': frame.duration,
      };
    }

    final frameTags = <Map<String, dynamic>>[];
    for (final state in states) {
      int? firstIdx;
      int? lastIdx;
      for (var i = 0; i < frames.length; i++) {
        if (frames[i].stateId == state.id) {
          firstIdx ??= i;
          lastIdx = i;
        }
      }
      if (firstIdx != null && lastIdx != null) {
        frameTags.add({
          'name': state.name,
          'from': firstIdx,
          'to': lastIdx,
          'direction': 'forward',
        });
      }
    }

    final payload = {
      'frames': framesMap,
      'meta': {
        'app': 'Picell',
        'version': '1.0',
        'image': imageFileName,
        'format': 'RGBA8888',
        'size': {'w': sheetW, 'h': sheetH},
        'scale': '$scale',
        'frameTags': frameTags,
      },
    };
    return const JsonEncoder.withIndent('  ').convert(payload);
  }
}
