import 'package:flutter/material.dart';

/// Cosmic warp reveal: crisp 0.95 → 1.0 scale + subtle upward drift + fade
/// paired with a fleeting cyan-to-supernova starlight horizon aura over the
/// first 45% of the transition, falling back cleanly to a [FadeTransition]
/// under reduced motion.
class CosmicWarpTransition extends StatelessWidget {
  const CosmicWarpTransition({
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
    return CosmicWarpTransition(animation: animation, child: child);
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

    final aura = CurvedAnimation(
      parent: animation,
      curve: const Interval(0.0, 0.45, curve: Curves.easeOutCubic),
    );
    final scale = Tween<double>(begin: 0.95, end: 1.0).animate(curved);
    final slide = Tween<Offset>(
      begin: const Offset(0, 0.018),
      end: Offset.zero,
    ).animate(curved);

    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        final a = aura.value;
        final alpha = (a > 0.0 && a < 1.0) ? (1.0 - a) * 0.22 : 0.0;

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
                      gradient: RadialGradient(
                        center: Alignment(0.0, -0.35 + a * 0.7),
                        radius: 1.15,
                        colors: [
                          const Color(0xFF00D9FF).withValues(alpha: alpha * 0.75),
                          const Color(0xFFFF7847).withValues(alpha: alpha * 0.45),
                          Colors.transparent,
                        ],
                        stops: const [0.0, 0.42, 1.0],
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
