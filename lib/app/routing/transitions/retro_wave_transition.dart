import 'package:flutter/material.dart';

/// Horizontal Outrun slide with calibrated magenta/cyan chromatic aberration
/// edge gleam. Respects system reduced-motion preferences with a clean fade.
class RetroWaveTransition extends StatelessWidget {
  const RetroWaveTransition({
    super.key,
    required this.animation,
    required this.child,
  });

  final Animation<double> animation;
  final Widget child;

  static const _magenta = Color(0xFFFF2A85);
  static const _cyan = Color(0xFF2CF6FF);

  static Widget builder(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return RetroWaveTransition(animation: animation, child: child);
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

    final slide = Tween<Offset>(
      begin: const Offset(1.0, 0),
      end: Offset.zero,
    ).animate(curved);

    return AnimatedBuilder(
      animation: curved,
      builder: (context, child) {
        final strength = (1.0 - curved.value).clamp(0.0, 1.0);
        return Stack(
          fit: StackFit.expand,
          children: [
            SlideTransition(position: slide, child: child),
            if (strength > 0.01)
              IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: [
                        _magenta.withValues(alpha: 0.10 * strength),
                        Colors.transparent,
                        _cyan.withValues(alpha: 0.10 * strength),
                      ],
                      stops: const [0.0, 0.5, 1.0],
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
