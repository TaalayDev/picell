import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../theme/atelier.dart';

class SteampunkIrisTransition extends StatelessWidget {
  const SteampunkIrisTransition({super.key, required this.animation, required this.child});
  final Animation<double> animation;
  final Widget child;

  static Widget builder(
          BuildContext context, Animation<double> animation, Animation<double> secondaryAnimation, Widget child) =>
      SteampunkIrisTransition(animation: animation, child: child);

  @override
  Widget build(BuildContext context) {
    if (!context.workshopMoves) return child;
    return AnimatedBuilder(
        animation: animation,
        child: child,
        builder: (_, page) {
          final t = Curves.easeInOut.transform(animation.value);
          if (t >= 1) return page!;
          return CustomPaint(foregroundPainter: _Blades(t), child: ClipPath(clipper: _Aperture(t), child: page));
        });
  }
}

// A regular octagon must have an apothem at least half the diagonal.
Offset _vertex(Size size, double t, int i, double extra) {
  final radius = size.center(Offset.zero).distance / math.cos(math.pi / 8);
  return size.center(Offset.zero) + Offset.fromDirection((i + t) * math.pi / 4, radius * t + extra);
}

class _Aperture extends CustomClipper<Path> {
  final double t;
  _Aperture(this.t);
  @override
  Path getClip(Size size) => Path()..addPolygon([for (int i = 0; i < 8; i++) _vertex(size, t, i, 0)], true);
  @override
  bool shouldReclip(_Aperture old) => old.t != t;
}

class _Blades extends CustomPainter {
  final double t;
  _Blades(this.t);
  @override
  void paint(Canvas canvas, Size size) {
    if (t == 0) return;
    canvas.clipRect(Offset.zero & size);
    final depth = math.min(48.0, size.shortestSide * t);
    for (int i = 0; i < 8; i++) {
      final a = _vertex(size, t, i, 0), b = _vertex(size, t, i + 1, 0);
      final path = Path()..addPolygon([a, b, _vertex(size, t, i + 1, depth), _vertex(size, t, i, depth)], true);
      canvas.drawPath(
          path,
          Paint()
            ..shader =
                const LinearGradient(colors: [Atelier.iron, Atelier.rim, Atelier.wood]).createShader(path.getBounds()));
      canvas.drawLine(
          a,
          b,
          Paint()
            ..color = Atelier.brass
            ..strokeWidth = 2);
    }
  }

  @override
  bool shouldRepaint(_Blades old) => old.t != t;
}
