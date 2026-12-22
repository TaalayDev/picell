import 'package:flutter/material.dart';

/// Art Nouveau botanical reveal: graceful 0.95 → 1.0 scale + fade paired with
/// a fleeting warm leaf-gold to peacock-teal parchment veil over the first 42%
/// of the transition, falling back cleanly to a [FadeTransition] under reduced
/// motion.
class ArtNouveauBloomTransition extends StatelessWidget {
  const ArtNouveauBloomTransition({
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
    return ArtNouveauBloomTransition(animation: animation, child: child);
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
      curve: const Interval(0.0, 0.42, curve: Curves.easeOutCubic),
    );
    final scale = Tween<double>(begin: 0.95, end: 1.0).animate(curved);

    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        final v = veil.value;
        final alpha = (v > 0.0 && v < 1.0) ? (1.0 - v) * 0.22 : 0.0;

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
                          const Color(0xFFC9A24B).withValues(alpha: alpha * 0.78),
                          const Color(0xFF1F5B63).withValues(alpha: alpha * 0.65),
                          const Color(0xFFA65261).withValues(alpha: alpha * 0.45),
                          Colors.transparent,
                        ],
                        stops: const [0.0, 0.38, 0.72, 1.0],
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
