import 'package:flutter/material.dart';

/// Ocean tidal sheen reveal: smooth 0.95 → 1.0 scale + fade paired with a
/// fleeting cerulean-to-seafoam surf wash over the first 44% of the transition,
/// falling back cleanly to a [FadeTransition] under reduced motion.
class OceanTideTransition extends StatelessWidget {
  const OceanTideTransition({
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
    return OceanTideTransition(animation: animation, child: child);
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

    final tide = CurvedAnimation(
      parent: animation,
      curve: const Interval(0.0, 0.44, curve: Curves.easeOutCubic),
    );
    final scale = Tween<double>(begin: 0.95, end: 1.0).animate(curved);

    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        final t = tide.value;
        final alpha = (t > 0.0 && t < 1.0) ? (1.0 - t) * 0.22 : 0.0;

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
                        begin: Alignment.bottomLeft,
                        end: Alignment.topRight,
                        colors: [
                          const Color(0xFF03649E).withValues(alpha: alpha * 0.65),
                          const Color(0xFF38BDF8).withValues(alpha: alpha * 0.45),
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
