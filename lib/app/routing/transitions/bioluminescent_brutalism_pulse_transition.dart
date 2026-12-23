import 'package:flutter/material.dart';

/// Bioluminescent Brutalism monolithic pulse reveal: crisp 0.95 → 1.0 scale +
/// fade paired with a fleeting spore-lime to bio-cyan glow wash over the first
/// 44% of the transition, falling back cleanly to a [FadeTransition] under
/// reduced motion.
class BioluminescentBrutalismPulseTransition extends StatelessWidget {
  const BioluminescentBrutalismPulseTransition({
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
    return BioluminescentBrutalismPulseTransition(animation: animation, child: child);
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

    final pulse = CurvedAnimation(
      parent: animation,
      curve: const Interval(0.0, 0.44, curve: Curves.easeOutCubic),
    );
    final scale = Tween<double>(begin: 0.95, end: 1.0).animate(curved);

    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        final p = pulse.value;
        final alpha = (p > 0.0 && p < 1.0) ? (1.0 - p) * 0.24 : 0.0;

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
                          const Color(0xFF6BFF3B).withValues(alpha: alpha * 0.68),
                          const Color(0xFF2CF2FF).withValues(alpha: alpha * 0.44),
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
