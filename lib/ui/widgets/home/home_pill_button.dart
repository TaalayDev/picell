import 'package:picell/app/theme/atelier.dart';
import 'package:flutter/material.dart';

import '../../../app/theme/theme.dart';
import '../pv/pv.dart';

/// The rounded action of the home navigation: tonal by default, [filled] when
/// it is the screen's single primary action.
class HomePillButton extends StatelessWidget {
  const HomePillButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onTap,
    this.filled = false,
    this.height = 48,
  });

  final String label;
  final IconData icon;
  final VoidCallback? onTap;
  final bool filled;
  final double height;

  @override
  Widget build(BuildContext context) {
    final pv = context.pv;
    final foreground = filled ? pv.ink : pv.accentText;
    return PvPressable(
      onTap: onTap,
      builder: (context, hovered) => Container(
        height: height,
        padding: const EdgeInsets.only(left: 12, right: 16),
        decoration: context.atelier
            ? Atelier.plate(gold: filled, lit: !filled && hovered)
            : BoxDecoration(
                color: filled ? pv.primary : pv.accentMuted,
                borderRadius: BorderRadius.circular(height / 2),
                border: Border.all(color: hovered ? pv.primary : pv.primary.withValues(alpha: 0), width: 2),
              ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            context.atelier ? Atelier.icon(icon, foreground) : Icon(icon, size: 20, color: foreground),
            const SizedBox(width: PvSpace.sm),
            Text(label, style: pv.body(size: 15, color: foreground, weight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}
