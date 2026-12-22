import 'package:flutter/material.dart';

/// Copper Steampunk mechanical reveal: crisp 0.95 → 1.0 scale + subtle upward
/// piston settle + fade paired with a fleeting warm copper-ember & verdigris
/// steam light sweep over the first 40% of the transition, falling back cleanly
/// to a [FadeTransition] under reduced motion.
class CopperPistonTransition extends StatelessWidget {
  const CopperPistonTransition({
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
    return CopperPistonTransition(animation: animation, child: child);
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

    final steamSweep = CurvedAnimation(
      parent: animation,
      curve: const Interval(0.0, 0.40, curve: Curves.easeOutCubic),
    );
    final scale = Tween<double>(begin: 0.95, end: 1.0).animate(curved);
    final slide = Tween<Offset>(
      begin: const Offset(0, 0.014),
      end: Offset.zero,
    ).animate(curved);

    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        final s = steamSweep.value;
        final alpha = (s > 0.0 && s < 1.0) ? (1.0 - s) * 0.22 : 0.0;

        return Stack(
          fit: StackFit.passthrough,
          children: [
            FadeTransition(
              opacity: curved,
              child: SlideTransition(
                position: slide,
                child: ScaleTransition(
                  scale: scale,
                  child: child,
                ),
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
                          const Color(0xFFE28E4F).withValues(alpha: alpha),
                          const Color(0xFF49B89E).withValues(alpha: alpha * 0.45),
                          Colors.transparent,
                        ],
                        stops: const [0.0, 0.45, 1.0],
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
