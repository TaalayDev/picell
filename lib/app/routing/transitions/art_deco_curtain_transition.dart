import 'package:flutter/material.dart';

/// Theatrical Art Deco gilded curtain reveal: crisp 0.95 → 1.0 scale + fade
/// paired with a symmetrical champagne-gold curtain sheen parting smoothly from
/// center over the first 42% of the transition, falling back cleanly to a
/// [FadeTransition] under reduced motion.
class ArtDecoCurtainTransition extends StatelessWidget {
  const ArtDecoCurtainTransition({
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
    return ArtDecoCurtainTransition(animation: animation, child: child);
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

    final curtain = CurvedAnimation(
      parent: animation,
      curve: const Interval(0.0, 0.42, curve: Curves.easeOutCubic),
    );
    final scale = Tween<double>(begin: 0.95, end: 1.0).animate(curved);

    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        final c = curtain.value;
        final alpha = (c > 0.0 && c < 1.0) ? (1.0 - c) * 0.24 : 0.0;
        final spread = 0.12 + c * 0.88;

        return Stack(
          fit: StackFit.passthrough,
          children: [
            FadeTransition(
              opacity: curved,
              child: ScaleTransition(scale: scale, child: child),
            ),
            if (alpha > 0.005)
              Positioned.fill(
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        colors: [
                          const Color(0xFFD9B44A).withValues(alpha: alpha),
                          const Color(0xFF2AB3A6).withValues(alpha: alpha * 0.35),
                          Colors.transparent,
                          const Color(0xFF2AB3A6).withValues(alpha: alpha * 0.35),
                          const Color(0xFFD9B44A).withValues(alpha: alpha),
                        ],
                        stops: [
                          0.0,
                          (0.5 - spread * 0.48).clamp(0.02, 0.48),
                          0.5,
                          (0.5 + spread * 0.48).clamp(0.52, 0.98),
                          1.0,
                        ],
                      ),
                    ),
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
