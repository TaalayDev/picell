import 'package:flutter/material.dart';

/// Coral Reef lagoon reveal: buoyant 0.95 → 1.0 scale + fade paired with a
/// fleeting sunlit turquoise-to-coral caustic water wash over the first 42%
/// of the transition, falling back cleanly to a [FadeTransition] under reduced
/// motion.
class CoralTideTransition extends StatelessWidget {
  const CoralTideTransition({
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
    return CoralTideTransition(animation: animation, child: child);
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

    final wash = CurvedAnimation(
      parent: animation,
      curve: const Interval(0.0, 0.42, curve: Curves.easeOutCubic),
    );
    final scale = Tween<double>(begin: 0.95, end: 1.0).animate(curved);

    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        final w = wash.value;
        final alpha = (w > 0.0 && w < 1.0) ? (1.0 - w) * 0.22 : 0.0;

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
                          const Color(0xFF2EC4B6).withValues(alpha: alpha * 0.85),
                          const Color(0xFF7DE8DF).withValues(alpha: alpha * 0.65),
                          const Color(0xFFFF7F50).withValues(alpha: alpha * 0.55),
                          Colors.transparent,
                        ],
                        stops: const [0.0, 0.36, 0.72, 1.0],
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
