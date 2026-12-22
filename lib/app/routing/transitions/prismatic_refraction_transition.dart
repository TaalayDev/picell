import 'package:flutter/material.dart';

/// Prismatic optical reveal: crisp 0.95 → 1.0 scale + fade paired with a
/// fleeting diagonal full-spectrum light-dispersion sheen over the first 42%
/// of the transition, falling back cleanly to a [FadeTransition] under reduced
/// motion.
class PrismaticRefractionTransition extends StatelessWidget {
  const PrismaticRefractionTransition({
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
    return PrismaticRefractionTransition(animation: animation, child: child);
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

    final dispersion = CurvedAnimation(
      parent: animation,
      curve: const Interval(0.0, 0.42, curve: Curves.easeOutCubic),
    );
    final scale = Tween<double>(begin: 0.95, end: 1.0).animate(curved);

    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        final d = dispersion.value;
        final alpha = (d > 0.0 && d < 1.0) ? (1.0 - d) * 0.22 : 0.0;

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
                          const Color(0xFFFF5B7F).withValues(alpha: alpha * 0.85),
                          const Color(0xFFFFE45E).withValues(alpha: alpha * 0.65),
                          const Color(0xFF38E4FF).withValues(alpha: alpha),
                          const Color(0xFFE864D4).withValues(alpha: alpha * 0.75),
                          Colors.transparent,
                        ],
                        stops: const [0.0, 0.24, 0.50, 0.76, 1.0],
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
