import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Folio paper unfold: the new screen opens along a left paper hinge from -52°
/// to flat with a fading spine-fold shadow, falling back to a clean fade under
/// reduced motion.
class OrigamiFoldTransition extends StatelessWidget {
  const OrigamiFoldTransition({
    super.key,
    required this.animation,
    required this.child,
  });

  final Animation<double> animation;
  final Widget child;

  static const double _maxFoldRadians = -0.29 * math.pi; // ~ -52°

  static Widget builder(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return OrigamiFoldTransition(animation: animation, child: child);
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

    return AnimatedBuilder(
      animation: curved,
      builder: (context, child) {
        final t = curved.value;
        final angle = (1.0 - t) * _maxFoldRadians;
        final opacity = (t * 1.45).clamp(0.0, 1.0);
        final spineShadowAlpha = ((1.0 - t) * 0.22).clamp(0.0, 0.22);

        final matrix = Matrix4.identity()
          ..setEntry(3, 2, 0.0012) // crisp architectural folio perspective
          ..rotateY(angle);

        Widget content = Opacity(
          opacity: opacity,
          child: child,
        );

        if (spineShadowAlpha > 0.005) {
          content = Stack(
            fit: StackFit.passthrough,
            children: [
              content,
              Positioned.fill(
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        colors: [
                          Color.fromRGBO(50, 46, 42, spineShadowAlpha),
                          Color.fromRGBO(50, 46, 42, spineShadowAlpha * 0.25),
                          Colors.transparent,
                        ],
                        stops: const [0.0, 0.14, 0.42],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        }

        return Transform(
          alignment: Alignment.centerLeft,
          transform: matrix,
          child: content,
        );
      },
      child: child,
    );
  }
}
