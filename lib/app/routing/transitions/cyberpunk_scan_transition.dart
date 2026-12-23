import 'package:flutter/material.dart';

/// Cyberpunk HUD lock-on reveal: crisp 0.95 → 1.0 scale + fade paired with
/// a fleeting cyan-to-crimson HUD sweep over the first 40% of the transition,
/// falling back cleanly to a [FadeTransition] under reduced motion.
class CyberpunkScanTransition extends StatelessWidget {
  const CyberpunkScanTransition({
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
    return CyberpunkScanTransition(animation: animation, child: child);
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

    final sweep = CurvedAnimation(
      parent: animation,
      curve: const Interval(0.0, 0.40, curve: Curves.easeOutCubic),
    );
    final scale = Tween<double>(begin: 0.95, end: 1.0).animate(curved);

    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        final s = sweep.value;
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
                          const Color(0xFF2CE8F5).withValues(alpha: alpha * 0.72),
                          const Color(0xFFFF4D79).withValues(alpha: alpha * 0.62),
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
