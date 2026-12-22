import 'package:flutter/material.dart';

/// Crystal prism reveal: crisp 0.95 → 1.0 scale + fade paired with a sweeping
/// diagonal prismatic refraction band over the first 45% of the transition,
/// falling back cleanly to a FadeTransition under reduced motion.
class CrystalineShardTransition extends StatelessWidget {
  const CrystalineShardTransition({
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
    return CrystalineShardTransition(animation: animation, child: child);
  }

  @override
  Widget build(BuildContext context) {
    final curved = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutQuint,
      reverseCurve: Curves.easeInCubic,
    );
    if (MediaQuery.disableAnimationsOf(context)) {
      return FadeTransition(opacity: curved, child: child);
    }

    // Diagonal prismatic refraction sweep during the opening 45% of the reveal.
    final sweep = CurvedAnimation(
      parent: animation,
      curve: const Interval(0.0, 0.45, curve: Curves.easeOutCubic),
    );
    final scale = Tween<double>(begin: 0.95, end: 1.0).animate(curved);

    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        final s = sweep.value;
        final showSweep = s > 0.0 && s < 1.0;
        final alpha = showSweep ? (1.0 - s) * 0.24 : 0.0;
        final alignShift = -1.6 + s * 3.2;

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
                        begin: Alignment(alignShift - 0.6, -1.0),
                        end: Alignment(alignShift + 0.6, 1.0),
                        colors: [
                          Colors.transparent,
                          const Color(0xFF7BE0D6).withValues(alpha: alpha * 0.65),
                          const Color(0xFFEDE6F7).withValues(alpha: alpha),
                          const Color(0xFFAF7CE8).withValues(alpha: alpha * 0.7),
                          Colors.transparent,
                        ],
                        stops: const [0.0, 0.34, 0.5, 0.66, 1.0],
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
