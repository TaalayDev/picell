import 'package:flutter/material.dart';

/// Studio Dark precision transition: crisp 0.975 → 1.0 scale + subtle 6px
/// vertical settle + smooth fade (`Curves.easeOutCubic`), falling back cleanly
/// to a pure [FadeTransition] under reduced motion.
class StudioPrecisionTransition extends StatelessWidget {
  const StudioPrecisionTransition({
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
    return StudioPrecisionTransition(animation: animation, child: child);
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

    final scale = Tween<double>(begin: 0.975, end: 1.0).animate(curved);
    final slide = Tween<Offset>(
      begin: const Offset(0, 0.01),
      end: Offset.zero,
    ).animate(curved);

    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: slide,
        child: ScaleTransition(
          scale: scale,
          child: child,
        ),
      ),
    );
  }
}
