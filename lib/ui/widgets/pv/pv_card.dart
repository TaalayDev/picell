import 'package:flutter/material.dart';
import 'package:mix/mix.dart';

import '../../../app/theme/mix/pv_mix_tokens.dart';
import '../../../app/theme/mix/pv_styles.dart';
import 'pv_layout.dart';

/// A themed surface card. With [onTap] it lifts on hover, shrinks on press
/// and takes keyboard focus; [selected] outlines it in the accent.
///
/// Styled with [PvStyles.card], so the fill, radius, outline and shadow all
/// come from the active theme's [PvMix] tokens.
class PvCard extends StatelessWidget {
  const PvCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(PvSpace.lg),
    this.selected = false,
    this.color,
    this.clip = false,
    this.semanticLabel,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final bool selected;
  final Color? color;

  /// Clips the child to the card's corners (for edge-to-edge artwork).
  final bool clip;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return PvMixBoundary(
      child: Builder(builder: (context) {
        final tappable = onTap != null;
        var style = tappable
            ? PvStyles.cardInteractive(selected: selected)
            : (selected ? PvStyles.cardSelected() : PvStyles.card());
        if (color != null) style = style.color(color!);
        style = style
            .padding(EdgeInsetsGeometryMix.value(padding))
            .clipBehavior(clip ? Clip.antiAlias : Clip.none)
            .animate(AnimationConfig.curve(duration: PvMix.hoverDuration.resolve(context), curve: Curves.easeOut));

        if (!tappable) return Box(style: style, child: child);
        return PressableBox(style: style, onPress: onTap, semanticsLabel: semanticLabel, child: child);
      }),
    );
  }
}
