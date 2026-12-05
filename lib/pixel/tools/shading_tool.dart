import 'dart:ui';

import 'package:flutter/painting.dart' show HSLColor;

import '../pixel_point.dart';
import '../tools.dart';
import 'brush_stamp.dart';

/// Hue-shifted pixel-art shading brush: lightens (positive [amount]) or darkens
/// (negative [amount]) existing opaque pixels on the active layer.
class ShadingTool extends Tool {
  ShadingTool({this.amount = 0.08, this.hueShift = 6.0}) : super(PixelTool.brush);

  /// Lightness delta per stroke (`> 0` lightens, `< 0` darkens).
  final double amount;

  /// Degrees to shift hue toward warm highlights / cool shadows.
  final double hueShift;

  List<PixelPoint<int>> _currentPixels = [];
  final Set<int> _occupied = {};
  PixelPoint<int>? _previousPoint;

  @override
  void onStart(PixelDrawDetails details) {
    _currentPixels = [];
    _occupied.clear();
    _previousPoint = null;

    final point = details.pixelPosition;
    if (_inBounds(point, details.width, details.height)) {
      _shadeStamp(point, details);
      _previousPoint = point;
      details.onPixelsUpdated(_currentPixels);
    }
  }

  @override
  void onMove(PixelDrawDetails details) {
    final point = details.pixelPosition;
    if (!_inBounds(point, details.width, details.height)) return;

    if (_previousPoint != null) {
      for (final p in _line(_previousPoint!, point)) {
        _shadeStamp(p, details);
      }
    } else {
      _shadeStamp(point, details);
    }
    _previousPoint = point;
    details.onPixelsUpdated(_currentPixels);
  }

  @override
  void onEnd(PixelDrawDetails details) {
    _currentPixels = [];
    _occupied.clear();
    _previousPoint = null;
  }

  void _shadeStamp(PixelPoint<int> center, PixelDrawDetails details) {
    final pixels = details.currentLayer.pixels;
    final w = details.width;
    final h = details.height;

    void shadeCell(int x, int y) {
      if (x < 0 || x >= w || y < 0 || y >= h) return;
      final idx = y * w + x;
      if (!_occupied.add(idx)) return;
      final existing = pixels[idx];
      final a = (existing >> 24) & 0xFF;
      if (a == 0) return;

      final hsl = HSLColor.fromColor(Color(existing));
      final nextL = (hsl.lightness + amount).clamp(0.0, 1.0);
      final nextH = (hsl.hue + (amount >= 0 ? -hueShift : hueShift)) % 360;
      final shaded = hsl.withHue(nextH < 0 ? nextH + 360 : nextH).withLightness(nextL).toColor();
      final argb = (a << 24) | (shaded.toARGB32() & 0x00FFFFFF);
      _currentPixels.add(PixelPoint(x, y, color: argb));
    }

    for (final (dx, dy) in brushStampOffsets(details.strokeWidth, details.brushShape)) {
      final px = center.x + dx;
      final py = center.y + dy;
      shadeCell(px, py);
      if (details.modifier != null) {
        for (final mp in details.modifier!.apply(PixelPoint(px, py), w, h)) {
          shadeCell(mp.x, mp.y);
        }
      }
    }
  }

  bool _inBounds(PixelPoint<int> p, int w, int h) => p.x >= 0 && p.x < w && p.y >= 0 && p.y < h;

  List<PixelPoint<int>> _line(PixelPoint<int> a, PixelPoint<int> b) {
    final pts = <PixelPoint<int>>[];
    var x0 = a.x, y0 = a.y;
    final x1 = b.x, y1 = b.y;
    final dx = (x1 - x0).abs(), dy = (y1 - y0).abs();
    final sx = x0 < x1 ? 1 : -1, sy = y0 < y1 ? 1 : -1;
    var err = dx - dy;
    while (true) {
      pts.add(PixelPoint(x0, y0));
      if (x0 == x1 && y0 == y1) break;
      final e2 = 2 * err;
      if (e2 > -dy) {
        err -= dy;
        x0 += sx;
      }
      if (e2 < dx) {
        err += dx;
        y0 += sy;
      }
    }
    return pts;
  }
}
