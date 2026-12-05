import '../pixel_point.dart';
import '../tools.dart';
import 'brush_stamp.dart';

/// Ordered dithering pattern for [DitherBrushTool].
enum DitherPattern {
  checkerboard,
  bayer2x2,
  bayer4x4,
}

/// Live pixel-art dithering brush using ordered Bayer / checkerboard matrices.
class DitherBrushTool extends Tool {
  DitherBrushTool({
    this.pattern = DitherPattern.checkerboard,
    this.density = 0.5,
  }) : super(PixelTool.textureBrush);

  final DitherPattern pattern;
  final double density;

  static const _bayer2 = [
    [0, 2],
    [3, 1],
  ];

  static const _bayer4 = [
    [0, 8, 2, 10],
    [12, 4, 14, 6],
    [3, 11, 1, 9],
    [15, 7, 13, 5],
  ];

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
      _stampDither(point, details);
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
        _stampDither(p, details);
      }
    } else {
      _stampDither(point, details);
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

  bool _passesMask(int x, int y) {
    switch (pattern) {
      case DitherPattern.checkerboard:
        return ((x + y) & 1) == 0;
      case DitherPattern.bayer2x2:
        final threshold = (_bayer2[y & 1][x & 1] + 0.5) / 4.0;
        return density >= threshold;
      case DitherPattern.bayer4x4:
        final threshold = (_bayer4[y & 3][x & 3] + 0.5) / 16.0;
        return density >= threshold;
    }
  }

  void _stampDither(PixelPoint<int> center, PixelDrawDetails details) {
    final w = details.width;
    final h = details.height;
    final color = details.color.toARGB32();

    void tryPaint(int x, int y) {
      if (x < 0 || x >= w || y < 0 || y >= h) return;
      if (!_passesMask(x, y)) return;
      if (_occupied.add(y * w + x)) {
        _currentPixels.add(PixelPoint(x, y, color: color));
      }
    }

    for (final (dx, dy) in brushStampOffsets(details.strokeWidth, details.brushShape)) {
      final px = center.x + dx;
      final py = center.y + dy;
      tryPaint(px, py);
      if (details.modifier != null) {
        for (final mp in details.modifier!.apply(PixelPoint(px, py, color: color), w, h)) {
          tryPaint(mp.x, mp.y);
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
