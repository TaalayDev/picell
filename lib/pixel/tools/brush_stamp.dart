import '../pixel_point.dart';
import '../tools.dart';

/// Generates the integer pixel offsets for a brush stamp of [strokeWidth]
/// and [shape], centered around `(0, 0)`.
///
/// Shared by [PencilTool], [EraserTool], and the canvas hover footprint
/// preview so what you see while hovering matches what gets painted.
List<(int dx, int dy)> brushStampOffsets(int strokeWidth, BrushShape shape) {
  if (strokeWidth <= 1) {
    return const [(0, 0)];
  }

  final start = -(strokeWidth ~/ 2);
  final end = start + strokeWidth - 1;
  final center = (start + end) / 2.0;
  final radius = strokeWidth / 2.0;
  final circleRadius = radius - 0.15;
  final circleRadiusSq = circleRadius * circleRadius;

  final offsets = <(int, int)>[];
  for (var dy = start; dy <= end; dy++) {
    for (var dx = start; dx <= end; dx++) {
      final include = switch (shape) {
        BrushShape.square => true,
        BrushShape.circle =>
          (dx - center) * (dx - center) + (dy - center) * (dy - center) <=
              circleRadiusSq,
        BrushShape.diamond =>
          (dx - center).abs() + (dy - center).abs() <= radius,
      };
      if (include) {
        offsets.add((dx, dy));
      }
    }
  }
  return offsets.isEmpty ? const [(0, 0)] : offsets;
}

/// Applies [brushStampOffsets] around [center], clamping to `[0..width-1] × [0..height-1]`.
List<PixelPoint<int>> stampPixels({
  required PixelPoint<int> center,
  required int strokeWidth,
  required BrushShape shape,
  required int width,
  required int height,
  required int color,
}) {
  final result = <PixelPoint<int>>[];
  for (final (dx, dy) in brushStampOffsets(strokeWidth, shape)) {
    final x = center.x + dx;
    final y = center.y + dy;
    if (x >= 0 && x < width && y >= 0 && y < height) {
      result.add(PixelPoint(x, y, color: color));
    }
  }
  return result;
}
