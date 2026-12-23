import 'package:flutter/material.dart';

/// Monochrome darkroom shutter reveal: crisp 0.95 → 1.0 scale + fade paired
/// with a fleeting silver-white exposure sheen over the first 40% of the
/// transition, falling back cleanly to a [FadeTransition] under reduced motion.
class MonochromeShutterTransition extends StatelessWidget {
  const MonochromeShutterTransition({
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
    return MonochromeShutterTransition(animation: animation, child: child);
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

    final exposure = CurvedAnimation(
      parent: animation,
      curve: const Interval(0.0, 0.40, curve: Curves.easeOutCubic),
    );
    final scale = Tween<double>(begin: 0.95, end: 1.0).animate(curved);

    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        final e = exposure.value;
        final alpha = (e > 0.0 && e < 1.0) ? (1.0 - e) * 0.18 : 0.0;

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
                          const Color(0xFFFFFFFF).withValues(alpha: alpha * 0.85),
                          const Color(0xFFE2E2E6).withValues(alpha: alpha * 0.45),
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
