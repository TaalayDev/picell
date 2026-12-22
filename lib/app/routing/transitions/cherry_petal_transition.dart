import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/cherry_blossom.dart' show createSakuraPetalUnitPath;

/// Soft spring crossfade with gentle scale and notched sakura petals drifting
/// across the opening of the transition. Respects system reduced-motion settings.
class CherryPetalTransition extends StatelessWidget {
  const CherryPetalTransition({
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
    return CherryPetalTransition(animation: animation, child: child);
  }

  static final List<_PetalData> _petals = List.unmodifiable(_generatePetals());

  static List<_PetalData> _generatePetals() {
    final rng = math.Random(198904);
    return List.generate(
      14,
      (_) => _PetalData(
        x: rng.nextDouble(),
        startY: rng.nextDouble() * 0.38,
        size: 9.0 + rng.nextDouble() * 9.0,
        speed: 0.45 + rng.nextDouble() * 0.35,
        angle: rng.nextDouble() * 2 * math.pi,
        tint: rng.nextDouble(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final curved = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );

    if (MediaQuery.disableAnimationsOf(context)) {
      return FadeTransition(opacity: curved, child: child);
    }

    final scale = Tween<double>(begin: 0.975, end: 1.0).animate(curved);

    return AnimatedBuilder(
      animation: curved,
      builder: (context, child) {
        return Stack(
          fit: StackFit.expand,
          children: [
            FadeTransition(
              opacity: curved,
              child: ScaleTransition(scale: scale, child: child),
            ),
            if (curved.value > 0.01 && curved.value < 0.68)
              IgnorePointer(
                child: CustomPaint(
                  painter: _PetalPainter(
                    petals: _petals,
                    progress: curved.value / 0.68,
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

class _PetalData {
  final double x;
  final double startY;
  final double size;
  final double speed;
  final double angle;
  final double tint;

  const _PetalData({
    required this.x,
    required this.startY,
    required this.size,
    required this.speed,
    required this.angle,
    required this.tint,
  });
}

class _PetalPainter extends CustomPainter {
  final List<_PetalData> petals;
  final double progress; // 0..1

  const _PetalPainter({required this.petals, required this.progress});

  static final Path _unitPetal = createSakuraPetalUnitPath();
  static const _blush = Color(0xFFFFB7C8);
  static const _rose = Color(0xFFE3789B);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    final fade = math.sin(progress * math.pi).clamp(0.0, 1.0);

    for (var i = 0; i < petals.length; i++) {
      final p = petals[i];
      final x = p.x * size.width + math.sin(progress * math.pi * 2 + i) * 22;
      final y = (p.startY + progress * p.speed) * size.height;
      final flutter = 0.45 + 0.55 * math.cos(progress * math.pi * 2 + i * 0.7).abs();
      paint.color = Color.lerp(_blush, _rose, p.tint * 0.5)!.withValues(alpha: fade * 0.75);

      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(p.angle + progress * math.pi * 0.9);
      canvas.scale(p.size * 0.75 * flutter, p.size);
      canvas.drawPath(_unitPetal, paint);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_PetalPainter old) => old.progress != progress;
}
