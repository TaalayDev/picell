import 'package:flutter/material.dart';

/// Stained Glass cathedral reveal: reverent 0.95 → 1.0 scale + fade paired with
/// a fleeting backlit ruby-gold-sapphire cathedral light sweep over the first
/// 42% of the transition, falling back cleanly to a [FadeTransition] under
/// reduced motion.
class StainedGlassLightTransition extends StatelessWidget {
  const StainedGlassLightTransition({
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
    return StainedGlassLightTransition(animation: animation, child: child);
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

    final light = CurvedAnimation(
      parent: animation,
      curve: const Interval(0.0, 0.42, curve: Curves.easeOutCubic),
    );
    final scale = Tween<double>(begin: 0.95, end: 1.0).animate(curved);

    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        final l = light.value;
        final alpha = (l > 0.0 && l < 1.0) ? (1.0 - l) * 0.24 : 0.0;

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
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          const Color(0xFFF2C14E).withValues(alpha: alpha * 0.85),
                          const Color(0xFFF0526E).withValues(alpha: alpha * 0.70),
                          const Color(0xFF3E7BD6).withValues(alpha: alpha * 0.55),
                          Colors.transparent,
                        ],
                        stops: const [0.0, 0.34, 0.68, 1.0],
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
