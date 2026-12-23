import '../pixel_point.dart';
import '../tools.dart';
import 'brush_stamp.dart';

/// Pencil and eraser share interpolation, clipping and frame batching.
abstract class FreehandTool extends Tool {
  FreehandTool(super.type);

  List<PixelPoint<int>> _stroke = [];
  final Set<int> _occupied = {};
  int _unchanged = 0;
  PixelPoint<int>? _previous;
  PixelPoint<int>? _beforeTip;
  int _tipStart = 0;

  // Reuse one footprint across all the interpolated cells of a wide brush.
  int _size = 0;
  BrushShape? _shape;
  List<(int, int)> _offsets = const [];
  final _edges = <(int, int), List<(int, int)>>{};
  PixelPoint<int>? _lastCenter;
  Set<(int, int)>? _footprint;

  void _reset() {
    _stroke = [];
    _occupied.clear();
    _lastCenter = null;
    _unchanged = 0;
    _previous = null;
    _beforeTip = null;
    _tipStart = 0;
  }

  @override
  void onStart(PixelDrawDetails details) {
    _reset();
    onMove(details);
  }

  @override
  void onMove(PixelDrawDetails details) {
    if (_extend(details)) _publish(details);
  }

  void moveBatch(List<PixelDrawDetails> samples) {
    final previousLength = _stroke.length;
    for (final sample in samples) {
      _extend(sample);
    }
    if (_unchanged != _stroke.length || previousLength != _stroke.length) {
      _publish(samples.last);
    }
  }

  @override
  void onEnd(PixelDrawDetails details) {
    if (_previous != null && _previous != _point(details)) onMove(details);
    _reset();
  }

  void _publish(PixelDrawDetails details) {
    final update = details.onStrokeUpdated;
    if (update == null) {
      details.onPixelsUpdated(_stroke);
    } else {
      update(_stroke, _unchanged);
    }
    _unchanged = _stroke.length;
  }

  PixelPoint<int> _point(PixelDrawDetails details) =>
      isEraser ? details.pixelPosition.copyWith(color: 0) : details.pixelPosition;

  bool _extend(PixelDrawDetails details) {
    final end = _point(details);
    if (end.x < 0 || end.y < 0 || end.x >= details.width || end.y >= details.height) {
      return false;
    }
    // Bresenham in place, without allocating a list for each pointer sample.
    final start = _previous ?? end;
    var x = start.x;
    var y = start.y;
    final dx = (end.x - x).abs();
    final dy = (end.y - y).abs();
    final sx = x < end.x ? 1 : -1;
    final sy = y < end.y ? 1 : -1;
    var error = dx - dy;
    while (true) {
      _stamp(PixelPoint(x, y, color: start.color), details);
      if (x == end.x && y == end.y) break;
      final twice = 2 * error;
      if (twice > -dy) {
        error -= dy;
        x += sx;
      }
      if (twice < dx) {
        error += dx;
        y += sy;
      }
    }
    _previous = end;
    return true;
  }

  void _stamp(PixelPoint<int> point, PixelDrawDetails details) {
    if (isPencil && details.strokeWidth == 1 && details.pixelPerfect) {
      final tip = _previous;
      if (tip != null && tip.x == point.x && tip.y == point.y) return;
      final a = _beforeTip;
      if (a != null && tip != null && _isCorner(a, tip, point)) {
        // Remove only the last stamp, including newly mirrored cells.
        // Cells occupied before that stamp survive overlaps and retracing.
        if (_tipStart < _unchanged) _unchanged = _tipStart;
        while (_stroke.length > _tipStart) {
          final removed = _stroke.removeLast();
          _occupied.remove(removed.y * details.width + removed.x);
        }
      } else {
        _beforeTip = tip;
      }
      _tipStart = _stroke.length;
      _previous = point;
    } else {
      _beforeTip = null;
    }

    if (details.strokeWidth <= 1) {
      _lastCenter = null;
      _add(point.x, point.y, point.color, details);
      return;
    }
    if (_size != details.strokeWidth || _shape != details.brushShape) {
      _size = details.strokeWidth;
      _shape = details.brushShape;
      _offsets = brushStampOffsets(_size, details.brushShape);
      _edges.clear();
      _footprint = null;
      _lastCenter = null;
    }
    final color = isEraser ? 0 : details.color.toARGB32();
    // Bresenham steps are adjacent. The overlap with the previous stamp
    // is already occupied, even at clipped canvas edges.
    final previous = _lastCenter;
    _lastCenter = point;
    var offsets = _offsets;
    if (previous != null) {
      final stepX = point.x - previous.x;
      final stepY = point.y - previous.y;
      if (stepX == 0 && stepY == 0) return;
      offsets = _edges.putIfAbsent((stepX, stepY), () {
        final footprint = _footprint ??= _offsets.toSet();
        return [
          for (final offset in _offsets)
            if (!footprint.contains((offset.$1 + stepX, offset.$2 + stepY))) offset,
        ];
      });
    }
    for (final (dx, dy) in offsets) {
      _add(point.x + dx, point.y + dy, color, details);
    }
  }

  bool _isCorner(PixelPoint<int> a, PixelPoint<int> b, PixelPoint<int> c) =>
      (a.x - b.x).abs() + (a.y - b.y).abs() == 1 &&
      (b.x - c.x).abs() + (b.y - c.y).abs() == 1 &&
      (a.x - c.x).abs() == 1 &&
      (a.y - c.y).abs() == 1;

  void _add(int x, int y, int color, PixelDrawDetails details) {
    final width = details.width;
    final height = details.height;
    if (x < 0 || y < 0 || x >= width || y >= height || !_occupied.add(y * width + x)) {
      return;
    }
    final point = PixelPoint(x, y, color: color);
    _stroke.add(point);
    final modifier = details.modifier;
    if (modifier == null) return;
    for (final p in modifier.apply(point, width, height)) {
      if (p.x >= 0 && p.y >= 0 && p.x < width && p.y < height && _occupied.add(p.y * width + p.x)) {
        _stroke.add(isEraser ? p.copyWith(color: 0) : p);
      }
    }
  }
}
