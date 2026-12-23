import 'package:flutter/material.dart';

/// Pastel breeze reveal: airy 0.95 → 1.0 scale + fade paired with a fleeting
/// soft-lilac to macaron-peach-mint sheen over the first 44% of the transition,
/// falling back cleanly to a [FadeTransition] under reduced motion.
class PastelBreezeTransition extends StatelessWidget {
  const PastelBreezeTransition({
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
    return PastelBreezeTransition(animation: animation, child: child);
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

    final breeze = CurvedAnimation(
      parent: animation,
      curve: const Interval(0.0, 0.44, curve: Curves.easeOutCubic),
    );
    final scale = Tween<double>(begin: 0.95, end: 1.0).animate(curved);

    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        final b = breeze.value;
        final alpha = (b > 0.0 && b < 1.0) ? (1.0 - b) * 0.22 : 0.0;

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
                          const Color(0xFFBFA8E8).withValues(alpha: alpha * 0.72),
                          const Color(0xFFF6B7C7).withValues(alpha: alpha * 0.48),
                          const Color(0xFFAADEC0).withValues(alpha: alpha * 0.36),
                          Colors.transparent,
                        ],
                        stops: const [0.0, 0.36, 0.68, 1.0],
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
