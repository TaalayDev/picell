import 'package:flutter/material.dart';
import 'package:mix/mix.dart';

import '../../../app/theme/mix/pv_mix_tokens.dart';

/// A mix-styled box, optionally pressable, with the theme's tokens in scope
/// and its hover/press changes eased over the theme's hover duration.
///
/// With [onPress] it is focusable and activates on Enter or Space, and
/// [style] variants such as `onHovered` respond. Boxes inside a pressable
/// `PvBox` or `PvCard` see the same hover state, so an inner thumbnail can
/// zoom while its card is hovered.
class PvBox extends StatelessWidget {
  const PvBox({
    super.key,
    required this.style,
    required this.child,
    this.onPress,
    this.semanticsLabel,
    this.padding,
    this.alignment,
    this.clip = false,
    this.animate = true,
  });

  final BoxStyler style;
  final Widget child;
  final VoidCallback? onPress;
  final String? semanticsLabel;
  final EdgeInsetsGeometry? padding;
  final AlignmentGeometry? alignment;
  final bool clip;
  final bool animate;

  @override
  Widget build(BuildContext context) {
    return PvMixBoundary(
      child: Builder(builder: (context) {
        var s = style;
        if (padding != null) s = s.padding(EdgeInsetsGeometryMix.value(padding!));
        if (alignment != null) s = s.alignment(alignment!);
        if (clip) s = s.clipBehavior(Clip.antiAlias);
        if (animate) {
          s = s.animate(AnimationConfig.curve(duration: PvMix.hoverDuration.resolve(context), curve: Curves.easeOut));
        }
        if (onPress == null) return Box(style: s, child: child);
        return PressableBox(style: s, onPress: onPress, semanticsLabel: semanticsLabel, child: child);
      }),
    );
  }
}
