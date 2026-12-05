import 'package:flutter/material.dart';

import '../../../app/theme/theme.dart';
import '../../screens/editor/editor_layout.dart';
import '../pv/pv.dart';
import 'editor_atoms.dart';

/// One quick action in the Action Pill, e.g. Flip or Copy to new layer.
typedef EditorQuickAction = ({Key key, IconData icon, String label, VoidCallback? onPressed});

/// The single place to finish or drop an edit session (selection, transform,
/// pen path, gradient): Cancel at the left, quick actions in the middle, and
/// Apply, the screen's only filled accent while it shows, at the right.
/// A small status chip above names the session, e.g. `Selection 20×26`.
class EditorActionPill extends StatelessWidget {
  const EditorActionPill({
    super.key,
    required this.status,
    required this.cancelLabel,
    required this.onCancel,
    required this.applyLabel,
    required this.onApply,
    this.quickActions = const [],
    this.trailing,
  });

  final String status;
  final String cancelLabel;
  final VoidCallback onCancel;
  final String applyLabel;
  final VoidCallback onApply;
  final List<EditorQuickAction> quickActions;

  /// Extra control before Apply, e.g. the full selection menu.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final pv = context.pv;
    final hasMiddle = quickActions.isNotEmpty || trailing != null;
    return Column(
      key: const ValueKey('editor-action-pill'),
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          key: const ValueKey('editor-action-status'),
          height: 24,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: pv.surfaceHigh,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: pv.divider),
          ),
          child: Text(status, style: pv.mono(size: 12, color: pv.textMuted)),
        ),
        const SizedBox(height: 6),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: EditorFloatingPill(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                EditorIconButton(
                  key: const ValueKey('editor-pill-cancel'),
                  icon: Icons.close_rounded,
                  label: cancelLabel,
                  shortcut: 'Esc',
                  onPressed: onCancel,
                  tileSize: 40,
                ),
                if (hasMiddle) ...[
                  const _Divider(),
                  Flexible(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          for (final action in quickActions)
                            EditorIconButton(
                              key: action.key,
                              icon: action.icon,
                              label: action.label,
                              onPressed: action.onPressed,
                              tileSize: 40,
                            ),
                          if (trailing != null) trailing!,
                        ],
                      ),
                    ),
                  ),
                ],
                const SizedBox(width: PvSpace.xs),
                _ApplyButton(label: applyLabel, onPressed: onApply),
                const SizedBox(width: 2),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Divider extends StatelessWidget {
  const _Divider();

  @override
  Widget build(BuildContext context) => Container(
        width: 1,
        height: 24,
        margin: const EdgeInsets.symmetric(horizontal: PvSpace.xs),
        color: context.pv.divider,
      );
}

class _ApplyButton extends StatelessWidget {
  const _ApplyButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final pv = context.pv;
    return Tooltip(
      message: '$label  Enter',
      child: PvPressable(
        onTap: onPressed,
        semanticLabel: label,
        builder: (context, hovered) => SizedBox.square(
          key: const ValueKey('editor-pill-apply'),
          dimension: EditorMetrics.minTarget,
          child: Center(
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: pv.primary,
                shape: BoxShape.circle,
                border: Border.all(color: hovered ? pv.textPrimary : pv.primary, width: 2),
              ),
              child: Icon(Icons.check_rounded, size: 22, color: pv.ink),
            ),
          ),
        ),
      ),
    );
  }
}
