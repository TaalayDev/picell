import 'package:flutter/material.dart';

/// Organic canopy breeze reveal: gentle 0.96 → 1.0 scale + soft upward drift
/// + fade paired with a fleeting warm dappled-sunlight veil over the first 40%,
/// falling back cleanly to a [FadeTransition] under reduced motion.
class ForestCanopyTransition extends StatelessWidget {
  const ForestCanopyTransition({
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
    return ForestCanopyTransition(animation: animation, child: child);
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

    final dapple = CurvedAnimation(
      parent: animation,
      curve: const Interval(0.0, 0.40, curve: Curves.easeOut),
    );
    final scale = Tween<double>(begin: 0.96, end: 1.0).animate(curved);
    final slide = Tween<Offset>(
      begin: const Offset(0, 0.015),
      end: Offset.zero,
    ).animate(curved);

    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        final d = dapple.value;
        final alpha = (d > 0.0 && d < 1.0) ? (1.0 - d) * 0.22 : 0.0;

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
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          const Color(0xFFFFF3C4).withValues(alpha: alpha),
                          const Color(0xFF93B396).withValues(alpha: alpha * 0.45),
                          Colors.transparent,
                        ],
                        stops: const [0.0, 0.48, 1.0],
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
