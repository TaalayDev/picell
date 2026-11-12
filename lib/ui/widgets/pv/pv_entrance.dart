import 'package:flutter/material.dart';

/// Fades and slides [child] in the first time it is built.
///
/// Give list items their [index] so they arrive one after another. Everything
/// runs on a single animation (the delay is part of the curve), so there are no
/// timers. Does nothing when the platform asks to reduce motion.
class PvEntrance extends StatelessWidget {
  const PvEntrance({
    super.key,
    required this.child,
    this.index = 0,
    this.step = const Duration(milliseconds: 60),
    this.duration = const Duration(milliseconds: 420),
    this.offset = const Offset(0, 16),
    this.maxStagger = 8,
  });

  final Widget child;

  /// Position in a sequence; later items start later.
  final int index;

  /// Delay added per [index].
  final Duration step;
  final Duration duration;

  /// Distance the child travels while arriving.
  final Offset offset;

  /// Indexes past this arrive together, so long lists don't crawl in.
  final int maxStagger;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) return child;
    final delay = step * index.clamp(0, maxStagger);
    final total = delay + duration;
    final curve = Interval(delay.inMicroseconds / total.inMicroseconds, 1, curve: Curves.easeOutCubic);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: total,
      curve: curve,
      child: child,
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(offset: offset * (1 - t), child: child),
      ),
    );
  }
}

/// Pops [child] in with a small overshoot, for floating actions.
/// Does nothing when the platform asks to reduce motion.
class PvPopIn extends StatelessWidget {
  const PvPopIn({super.key, required this.child, this.duration = const Duration(milliseconds: 450)});

  final Widget child;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: duration,
      curve: Curves.easeOutBack,
      child: child,
      builder: (context, t, child) => Transform.scale(
        scale: t,
        child: Opacity(opacity: t.clamp(0.0, 1.0), child: child),
      ),
    );
  }
}
