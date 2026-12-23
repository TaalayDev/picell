import 'package:flutter/material.dart';

/// Dark Mode OLED reveal: snappy 0.96 → 1.0 scale + fade paired with a
/// whisper-subtle emerald-to-periwinkle veil over the first 38% of the
/// transition, falling back cleanly to a [FadeTransition] under reduced motion.
class DarkModeVeilTransition extends StatelessWidget {
  const DarkModeVeilTransition({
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
    return DarkModeVeilTransition(animation: animation, child: child);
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

    final veil = CurvedAnimation(
      parent: animation,
      curve: const Interval(0.0, 0.38, curve: Curves.easeOutCubic),
    );
    final scale = Tween<double>(begin: 0.96, end: 1.0).animate(curved);

    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        final v = veil.value;
        final alpha = (v > 0.0 && v < 1.0) ? (1.0 - v) * 0.16 : 0.0;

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
                          const Color(0xFF22D978).withValues(alpha: alpha * 0.85),
                          const Color(0xFF7B9CFF).withValues(alpha: alpha * 0.55),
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
