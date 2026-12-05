import '../pixel_point.dart';
import '../tools.dart';

class MirrorModifier extends Modifier {
  final MirrorAxis axis;

  /// Normalized mirror axis position (`0.0..1.0`, default `0.5` = center).
  final double axisOffset;

  const MirrorModifier(this.axis, {this.axisOffset = 0.5})
      : super(PixelModifier.mirror);

  @override
  List<PixelPoint<int>> apply(PixelPoint<int> point, int width, int height) {
    final mirrorX = (2.0 * axisOffset * width - 1.0 - point.x).round();
    final mirrorY = (2.0 * axisOffset * height - 1.0 - point.y).round();

    bool inBounds(int x, int y) => x >= 0 && x < width && y >= 0 && y < height;

    switch (axis) {
      case MirrorAxis.horizontal:
        return [
          if (inBounds(point.x, mirrorY)) PixelPoint(point.x, mirrorY, color: point.color),
        ];

      case MirrorAxis.vertical:
        return [
          if (inBounds(mirrorX, point.y)) PixelPoint(mirrorX, point.y, color: point.color),
        ];

      case MirrorAxis.both:
        return [
          if (inBounds(mirrorX, point.y)) PixelPoint(mirrorX, point.y, color: point.color),
          if (inBounds(point.x, mirrorY)) PixelPoint(point.x, mirrorY, color: point.color),
          if (inBounds(mirrorX, mirrorY)) PixelPoint(mirrorX, mirrorY, color: point.color),
        ];
    }
  }
}
