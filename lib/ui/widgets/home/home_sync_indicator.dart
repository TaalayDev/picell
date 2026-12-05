import 'package:flutter/material.dart';

import '../../../app/theme/theme.dart';

/// Whether a project is synced to the cloud or lives only on this device.
/// The icon's shape carries the state, so it does not rely on color.
class HomeSyncIndicator extends StatelessWidget {
  const HomeSyncIndicator({super.key, required this.synced, required this.label, this.size = 14});

  final bool synced;

  /// Read by screen readers and shown as a tooltip.
  final String label;
  final double size;

  @override
  Widget build(BuildContext context) {
    final pv = context.pv;
    return Tooltip(
      message: label,
      child: Icon(
        synced ? Icons.cloud_done_outlined : Icons.smartphone,
        size: size,
        color: synced ? pv.ok : pv.textSecondary,
        semanticLabel: label,
      ),
    );
  }
}
