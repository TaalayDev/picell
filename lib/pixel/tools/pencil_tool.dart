import '../pixel_point.dart';
import '../tools.dart';
import 'brush_stamp.dart';

class PencilTool extends Tool {
  List<PixelPoint<int>> _currentPixels = [];
  // Cells already painted this stroke, keyed by y * width + x. A List
  // .contains scan here is O(stroke length) per pixel and makes long
  // strokes quadratic.
  final Set<int> _occupiedCells = {};
  // Ordered primary stroke spine used for live Pixel-Perfect L-corner pruning.
  final List<PixelPoint<int>> _spine = [];
  PixelPoint<int>? _previousPoint;

  PencilTool() : super(PixelTool.pencil);

  @override
  void onStart(PixelDrawDetails details) {
    _currentPixels = [];
    _occupiedCells.clear();
    _spine.clear();
    _previousPoint = null;

    final point = details.pixelPosition;
    if (_isValidPoint(point, details.width, details.height)) {
      _addPixelPoints(point, details);
      _previousPoint = point;
    }
  }

  @override
  void onMove(PixelDrawDetails details) {
    final point = details.pixelPosition;

    if (_isValidPoint(point, details.width, details.height)) {
      if (_previousPoint != null) {
        final linePoints = _getLinePoints(_previousPoint!, point);
        for (final p in linePoints) {
          _addPixelPoints(p, details, notify: false);
        }
        details.onPixelsUpdated(_currentPixels);
      } else {
        _addPixelPoints(point, details);
      }
      _previousPoint = point;
    }
  }

  @override
  void onEnd(PixelDrawDetails details) {
    final point = details.pixelPosition;
    if (_previousPoint != null &&
        _previousPoint != point &&
        _isValidPoint(point, details.width, details.height)) {
      final linePoints = _getLinePoints(_previousPoint!, point);
      for (final p in linePoints) {
        _addPixelPoints(p, details, notify: false);
      }
      details.onPixelsUpdated(_currentPixels);
    }

    _currentPixels = [];
    _occupiedCells.clear();
    _spine.clear();
    _previousPoint = null;
  }

  bool _isValidPoint(PixelPoint<int> point, int width, int height) {
    return point.x >= 0 && point.x < width && point.y >= 0 && point.y < height;
  }

  void _addPixelPoints(
    PixelPoint<int> point,
    PixelDrawDetails details, {
    bool notify = true,
  }) {
    if (details.strokeWidth == 1 && details.pixelPerfect) {
      if (_spine.isNotEmpty &&
          _spine.last.x == point.x &&
          _spine.last.y == point.y) {
        return;
      }
      _spine.add(point);
      if (_prunePixelPerfectCorner()) {
        _rebuildFromSpine(details);
      } else {
        _addPoint(point, details);
      }
      if (notify) details.onPixelsUpdated(_currentPixels);
      return;
    }

    if (details.strokeWidth == 1) {
      _addPoint(point, details);
    } else {
      final stamped = stampPixels(
        center: point,
        strokeWidth: details.strokeWidth,
        shape: details.brushShape,
        width: details.width,
        height: details.height,
        color: details.color.toARGB32(),
      );
      for (final p in stamped) {
        _addPoint(p, details);
      }
    }

    if (notify) details.onPixelsUpdated(_currentPixels);
  }

  /// Removes the middle pixel `B` of an L-shaped corner `[..., A, B, C]`
  /// where `A`–`B` and `B`–`C` are 4-connected and `A`–`C` are diagonally
  /// adjacent, eliminating 1px "doubles" during freehand drawing.
  bool _prunePixelPerfectCorner() {
    if (_spine.length < 3) return false;
    final a = _spine[_spine.length - 3];
    final b = _spine[_spine.length - 2];
    final c = _spine[_spine.length - 1];

    final abOrthogonal = (a.x - b.x).abs() + (a.y - b.y).abs() == 1;
    final bcOrthogonal = (b.x - c.x).abs() + (b.y - c.y).abs() == 1;
    final acDiagonal = (a.x - c.x).abs() == 1 && (a.y - c.y).abs() == 1;

    if (abOrthogonal && bcOrthogonal && acDiagonal) {
      _spine.removeAt(_spine.length - 2);
      return true;
    }
    return false;
  }

  void _rebuildFromSpine(PixelDrawDetails details) {
    _currentPixels = [];
    _occupiedCells.clear();
    for (final p in _spine) {
      _addPoint(p, details);
    }
  }

  void _addPoint(PixelPoint<int> point, PixelDrawDetails details) {
    if (_occupiedCells.add(point.y * details.width + point.x)) {
      _currentPixels.add(point);

      // Handle modifier
      if (details.modifier != null) {
        final modifier = details.modifier!;
        final modPoints = modifier.apply(
          point,
          details.width,
          details.height,
        );

        for (final p in modPoints) {
          if (_isValidPoint(p, details.width, details.height) &&
              _occupiedCells.add(p.y * details.width + p.x)) {
            _currentPixels.add(p);
          }
        }
      }
    }
  }

  List<PixelPoint<int>> _getLinePoints(
    PixelPoint<int> start,
    PixelPoint<int> end,
  ) {
    final points = <PixelPoint<int>>[];

    int x0 = start.x;
    int y0 = start.y;
    int x1 = end.x;
    int y1 = end.y;

    final dx = (x1 - x0).abs();
    final dy = (y1 - y0).abs();
    final sx = x0 < x1 ? 1 : -1;
    final sy = y0 < y1 ? 1 : -1;
    var err = dx - dy;

    while (true) {
      points.add(PixelPoint(x0, y0, color: start.color));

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

    return points;
  }
}
