import 'dart:typed_data';

import 'package:flutter/painting.dart';

/// Pure pixel-buffer operations for canvas resizing, nearest-neighbor sprite
/// scaling, and direct color adjustments on a layer.
abstract final class CanvasOpsService {
  /// Resizes a layer buffer from [oldWidth]×[oldHeight] to [newWidth]×[newHeight]
  /// anchored by [anchorX] and [anchorY] (`-1` = start, `0` = center, `1` = end).
  static Uint32List resizeCanvasPixels(
    Uint32List pixels, {
    required int oldWidth,
    required int oldHeight,
    required int newWidth,
    required int newHeight,
    int anchorX = 0,
    int anchorY = 0,
  }) {
    final out = Uint32List(newWidth * newHeight);
    final offsetX = switch (anchorX) {
      < 0 => 0,
      > 0 => newWidth - oldWidth,
      _ => (newWidth - oldWidth) ~/ 2,
    };
    final offsetY = switch (anchorY) {
      < 0 => 0,
      > 0 => newHeight - oldHeight,
      _ => (newHeight - oldHeight) ~/ 2,
    };

    for (var y = 0; y < oldHeight; y++) {
      final ny = y + offsetY;
      if (ny < 0 || ny >= newHeight) continue;
      for (var x = 0; x < oldWidth; x++) {
        final nx = x + offsetX;
        if (nx < 0 || nx >= newWidth) continue;
        out[ny * newWidth + nx] = pixels[y * oldWidth + x];
      }
    }
    return out;
  }

  /// Nearest-neighbor whole-sprite scaling (preserves crisp pixel edges).
  static Uint32List scaleSpriteNearest(
    Uint32List pixels, {
    required int oldWidth,
    required int oldHeight,
    required int newWidth,
    required int newHeight,
  }) {
    final out = Uint32List(newWidth * newHeight);
    for (var y = 0; y < newHeight; y++) {
      final sy = (y * oldHeight ~/ newHeight).clamp(0, oldHeight - 1);
      for (var x = 0; x < newWidth; x++) {
        final sx = (x * oldWidth ~/ newWidth).clamp(0, oldWidth - 1);
        out[y * newWidth + x] = pixels[sy * oldWidth + sx];
      }
    }
    return out;
  }

  /// Shifts hue (`-180..180`), saturation (`-1..1`), and lightness (`-1..1`) on
  /// all non-transparent pixels.
  static Uint32List adjustHsl(
    Uint32List pixels, {
    double hueDelta = 0,
    double saturationDelta = 0,
    double lightnessDelta = 0,
  }) {
    final out = Uint32List(pixels.length);
    for (var i = 0; i < pixels.length; i++) {
      final px = pixels[i];
      final a = (px >> 24) & 0xFF;
      if (a == 0) continue;
      final hsl = HSLColor.fromColor(Color(px));
      final adjusted = hsl
          .withHue((hsl.hue + hueDelta) % 360)
          .withSaturation((hsl.saturation + saturationDelta).clamp(0.0, 1.0))
          .withLightness((hsl.lightness + lightnessDelta).clamp(0.0, 1.0))
          .toColor();
      out[i] = (a << 24) | (adjusted.toARGB32() & 0x00FFFFFF);
    }
    return out;
  }

  /// Adjusts brightness (`-1..1`) and contrast (`-1..1`) on non-transparent pixels.
  static Uint32List adjustBrightnessContrast(
    Uint32List pixels, {
    double brightness = 0,
    double contrast = 0,
  }) {
    final out = Uint32List(pixels.length);
    final bOffset = brightness * 255.0;
    final cFactor = (1.0 + contrast) / (1.0 - contrast.clamp(-0.99, 0.99));

    for (var i = 0; i < pixels.length; i++) {
      final px = pixels[i];
      final a = (px >> 24) & 0xFF;
      if (a == 0) continue;
      int adj(int ch) => (((ch - 128) * cFactor + 128) + bOffset).round().clamp(0, 255);
      final r = adj((px >> 16) & 0xFF);
      final g = adj((px >> 8) & 0xFF);
      final b = adj(px & 0xFF);
      out[i] = (a << 24) | (r << 16) | (g << 8) | b;
    }
    return out;
  }

  /// Inverts RGB channels of all non-transparent pixels.
  static Uint32List invertColors(Uint32List pixels) {
    final out = Uint32List(pixels.length);
    for (var i = 0; i < pixels.length; i++) {
      final px = pixels[i];
      final a = (px >> 24) & 0xFF;
      if (a == 0) continue;
      final r = 255 - ((px >> 16) & 0xFF);
      final g = 255 - ((px >> 8) & 0xFF);
      final b = 255 - (px & 0xFF);
      out[i] = (a << 24) | (r << 16) | (g << 8) | b;
    }
    return out;
  }

  /// Draws a 1 px 4-connected outline around opaque pixels in [pixels].
  static Uint32List outlineLayer(
    Uint32List pixels, {
    required int width,
    required int height,
    required int outlineArgb,
  }) {
    final out = Uint32List.fromList(pixels);
    bool isOpaque(int x, int y) {
      if (x < 0 || x >= width || y < 0 || y >= height) return false;
      return ((pixels[y * width + x] >> 24) & 0xFF) > 0;
    }

    for (var y = 0; y < height; y++) {
      for (var x = 0; x < width; x++) {
        if (isOpaque(x, y)) continue;
        if (isOpaque(x - 1, y) ||
            isOpaque(x + 1, y) ||
            isOpaque(x, y - 1) ||
            isOpaque(x, y + 1)) {
          out[y * width + x] = outlineArgb;
        }
      }
    }
    return out;
  }
}
