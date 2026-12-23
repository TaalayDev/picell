import 'package:flutter/material.dart';

/// Ice Crystal refraction reveal: crisp 0.95 → 1.0 scale + fade paired with a
/// fleeting frost-cyan to crystal-white sheen over the first 44% of the
/// transition, falling back cleanly to a [FadeTransition] under reduced motion.
class IceCrystalRefractTransition extends StatelessWidget {
  const IceCrystalRefractTransition({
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
    return IceCrystalRefractTransition(animation: animation, child: child);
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

    final refract = CurvedAnimation(
      parent: animation,
      curve: const Interval(0.0, 0.44, curve: Curves.easeOutCubic),
    );
    final scale = Tween<double>(begin: 0.95, end: 1.0).animate(curved);

    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        final r = refract.value;
        final alpha = (r > 0.0 && r < 1.0) ? (1.0 - r) * 0.24 : 0.0;

        return Stack(
          fit: StackFit.passthrough,
          children: [
            FadeTransition(
              opacity: curved,
              child: ScaleTransition(
                scale: scale,
                child: child,
              ),
            ),
            if (alpha > 0.005)
              Positioned.fill(
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          const Color(0xFF4EE8FF).withValues(alpha: alpha * 0.72),
                          const Color(0xFFB8D4FF).withValues(alpha: alpha * 0.44),
                          Colors.transparent,
                        ],
                        stops: const [0.0, 0.46, 1.0],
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
