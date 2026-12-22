import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Buoyant confectionery spring reveal (`0.92 → 1.0` with `easeOutBack`) paired
/// with a brief pastel corner sprinkle pop. Falls back to a clean crossfade
/// when system reduced motion is enabled.
class CandyBounceTransition extends StatelessWidget {
  const CandyBounceTransition({
    super.key,
    required this.animation,
    required this.child,
  });

  final Animation<double> animation;
  final Widget child;

  static Widget builder(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return CandyBounceTransition(animation: animation, child: child);
  }

  static final List<_PopSprinkle> _sprinkles = List.unmodifiable(_buildSprinkles());

  static List<_PopSprinkle> _buildSprinkles() {
    final rng = math.Random(195507);
    const palette = [
      Color(0xFFFF6EB4),
      Color(0xFF3CD5C8),
      Color(0xFFFFCA58),
      Color(0xFFAE8CFF),
    ];
    return List.generate(12, (i) {
      final fromRight = i.isOdd;
      return _PopSprinkle(
        originX: fromRight ? 0.94 : 0.06,
        originY: 0.08 + rng.nextDouble() * 0.14,
        dx: (fromRight ? -1 : 1) * (40.0 + rng.nextDouble() * 90.0),
        dy: 30.0 + rng.nextDouble() * 95.0,
        size: 5.0 + rng.nextDouble() * 4.5,
        angle: rng.nextDouble() * math.pi,
        color: palette[i % palette.length],
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final fadeCurved = CurvedAnimation(
      parent: animation,
      curve: const Interval(0.0, 0.45, curve: Curves.easeOut),
      reverseCurve: Curves.easeIn,
    );
    if (MediaQuery.disableAnimationsOf(context)) {
      return FadeTransition(opacity: fadeCurved, child: child);
    }

    final scaleCurved = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutBack,
      reverseCurve: Curves.easeInCubic,
    );
    final scale = Tween<double>(begin: 0.92, end: 1.0).animate(scaleCurved);

    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        final t = animation.value;
        return Stack(
          fit: StackFit.expand,
          children: [
            FadeTransition(
              opacity: fadeCurved,
              child: ScaleTransition(scale: scale, child: child),
            ),
            if (t > 0.01 && t < 0.58)
              IgnorePointer(
                child: CustomPaint(
                  painter: _SprinklePopPainter(
                    sprinkles: _sprinkles,
                    progress: t / 0.58,
                  ),
                ),
              ),
          ],
        );
      },
      child: child,
    );
  }
}

class _PopSprinkle {
  final double originX;
  final double originY;
  final double dx;
  final double dy;
  final double size;
  final double angle;
  final Color color;

  const _PopSprinkle({
    required this.originX,
    required this.originY,
    required this.dx,
    required this.dy,
    required this.size,
    required this.angle,
    required this.color,
  });
}

class _SprinklePopPainter extends CustomPainter {
  final List<_PopSprinkle> sprinkles;
  final double progress;

  const _SprinklePopPainter({required this.sprinkles, required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final ease = Curves.easeOutCubic.transform(progress.clamp(0.0, 1.0));
    final alpha = math.sin(progress * math.pi).clamp(0.0, 1.0) * 0.72;
    final paint = Paint()..style = PaintingStyle.fill;

    for (final s in sprinkles) {
      paint.color = s.color.withValues(alpha: alpha);
      final x = s.originX * size.width + s.dx * ease;
      final y = s.originY * size.height + s.dy * ease + 24.0 * progress * progress;
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(s.angle + ease * math.pi);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset.zero, width: s.size * 1.5, height: s.size * 0.55),
          Radius.circular(s.size * 0.3),
        ),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_SprinklePopPainter old) => old.progress != progress;
}
