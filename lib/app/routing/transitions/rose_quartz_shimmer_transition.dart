import 'package:flutter/material.dart';

/// Rose Quartz Garden quartz-shimmer reveal: graceful 0.95 → 1.0 scale + fade
/// paired with a fleeting rose-blush to eucalyptus-sage sheen over the first
/// 44% of the transition, falling back cleanly to a [FadeTransition] under
/// reduced motion.
class RoseQuartzShimmerTransition extends StatelessWidget {
  const RoseQuartzShimmerTransition({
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
    return RoseQuartzShimmerTransition(animation: animation, child: child);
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

    final shimmer = CurvedAnimation(
      parent: animation,
      curve: const Interval(0.0, 0.44, curve: Curves.easeOutCubic),
    );
    final scale = Tween<double>(begin: 0.95, end: 1.0).animate(curved);

    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        final s = shimmer.value;
        final alpha = (s > 0.0 && s < 1.0) ? (1.0 - s) * 0.22 : 0.0;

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
                          const Color(0xFFE58AA6).withValues(alpha: alpha * 0.72),
                          const Color(0xFF5FA08B).withValues(alpha: alpha * 0.42),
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
