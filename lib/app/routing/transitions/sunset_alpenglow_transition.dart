import 'package:flutter/material.dart';

/// Sunset alpenglow dusk reveal: warm 0.95 → 1.0 scale + fade paired with a
/// fleeting coral-gold to twilight-plum dusk wash over the first 44% of the
/// transition, falling back cleanly to a [FadeTransition] under reduced motion.
class SunsetAlpenglowTransition extends StatelessWidget {
  const SunsetAlpenglowTransition({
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
    return SunsetAlpenglowTransition(animation: animation, child: child);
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

    final dusk = CurvedAnimation(
      parent: animation,
      curve: const Interval(0.0, 0.44, curve: Curves.easeOutCubic),
    );
    final scale = Tween<double>(begin: 0.95, end: 1.0).animate(curved);

    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        final d = dusk.value;
        final alpha = (d > 0.0 && d < 1.0) ? (1.0 - d) * 0.22 : 0.0;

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
                        begin: Alignment.topRight,
                        end: Alignment.bottomLeft,
                        colors: [
                          const Color(0xFFF28B5B).withValues(alpha: alpha * 0.72),
                          const Color(0xFF6F2873).withValues(alpha: alpha * 0.44),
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
