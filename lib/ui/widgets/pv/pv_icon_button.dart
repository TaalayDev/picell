import 'package:flutter/material.dart';

import '../../../app/theme/mix/pv_styles.dart';
import 'pv_box.dart';

/// A round icon button for toolbars: washes with the theme on hover, dips when
/// pressed, and keeps a tooltip and a 44 px touch target.
class PvIconButton extends StatelessWidget {
  const PvIconButton({
    super.key,
    required this.tooltip,
    required this.onPressed,
    required this.icon,
    this.size = 44,
  });

  final String tooltip;
  final VoidCallback onPressed;

  /// Usually an [Icon]; pass a [Badge] around one to show a count.
  final Widget icon;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: SizedBox.square(
        dimension: size,
        child: PvBox(
          style: PvStyles.iconButton(),
          onPress: onPressed,
          semanticsLabel: tooltip,
          alignment: Alignment.center,
          child: icon,
        ),
      ),
    );
  }
}
