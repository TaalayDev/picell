import 'package:picell/app/theme/atelier.dart';
import 'package:flutter/material.dart';

import '../../../app/theme/theme.dart';
import '../../../l10n/strings.dart';
import '../../../pixel/tools.dart';
import '../../../pixel/tools/texture_brush_tool.dart';
import '../../screens/editor/editor_layout.dart';
import '../pv/pv.dart';
import 'editor_atoms.dart';
import 'editor_tools.dart';

/// The wide layout's tool rail: grouped 40 px tiles with flyouts, then the
/// primary and secondary colors with a swap button at the bottom.
class EditorToolRail extends StatelessWidget {
  const EditorToolRail({
    super.key,
    required this.currentTool,
    required this.onSelectTool,
    required this.onTextureSelected,
    required this.primaryColor,
    required this.secondaryColor,
    required this.onPickColor,
    required this.onSwapColors,
    this.proUnlocked = true,
  });

  final ValueNotifier<PixelTool> currentTool;
  final ValueChanged<PixelTool> onSelectTool;
  final void Function(TexturePattern texture, BlendMode blendMode, bool isFill) onTextureSelected;
  final Color primaryColor;
  final Color secondaryColor;
  final VoidCallback onPickColor;
  final VoidCallback onSwapColors;
  final bool proUnlocked;

  @override
  Widget build(BuildContext context) {
    final pv = context.pv;
    return Container(
      key: const ValueKey('editor-tool-rail'),
      width: EditorClass.wide.metrics.toolRail,
      decoration: context.atelier
          ? Atelier.plate(radius: 0, vertical: true)
          : BoxDecoration(
              color: pv.surface,
              border: Border(right: BorderSide(color: pv.divider)),
            ),
      child: ValueListenableBuilder<PixelTool>(
        valueListenable: currentTool,
        builder: (context, tool, _) => Column(
          children: [
            Expanded(
              // Short windows scroll the tools instead of overflowing.
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(vertical: PvSpace.sm),
                child: Column(
                  children: [
                    for (final group in EditorTools.rail) ...[
                      EditorToolGroupButton(
                        group: group,
                        currentTool: tool,
                        onSelectTool: onSelectTool,
                        onTextureSelected: onTextureSelected,
                        proUnlocked: proUnlocked,
                        menuOffset: const Offset(48, 0),
                      ),
                      if (group.dividerAfter)
                        Container(
                          width: 24,
                          height: 1,
                          margin: const EdgeInsets.symmetric(vertical: PvSpace.xs),
                          color: pv.divider,
                        ),
                    ],
                  ],
                ),
              ),
            ),
            _ColorPair(
              primary: primaryColor,
              secondary: secondaryColor,
              onPickColor: onPickColor,
              onSwap: onSwapColors,
            ),
            const SizedBox(height: PvSpace.sm),
          ],
        ),
      ),
    );
  }
}

/// Primary over secondary, offset 8, with a swap button underneath.
class _ColorPair extends StatelessWidget {
  const _ColorPair({required this.primary, required this.secondary, required this.onPickColor, required this.onSwap});

  final Color primary;
  final Color secondary;
  final VoidCallback onPickColor;
  final VoidCallback onSwap;

  @override
  Widget build(BuildContext context) {
    final pv = context.pv;
    final strings = Strings.of(context);
    Widget swatch(Color color) => Container(
          width: 22,
          height: 22,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: pv.textPrimary.withValues(alpha: 0.6), width: 1.5),
          ),
        );

    return Column(
      children: [
        Semantics(
          button: true,
          label: strings.colorPicker,
          child: Tooltip(
            message: '${strings.colorPicker}  C',
            child: GestureDetector(
              key: const ValueKey('editor-rail-color'),
              onTap: onPickColor,
              child: SizedBox(
                width: 44,
                height: 38,
                child: Stack(
                  children: [
                    Positioned(left: 15, top: 12, child: swatch(secondary)),
                    Positioned(left: 7, top: 4, child: swatch(primary)),
                  ],
                ),
              ),
            ),
          ),
        ),
        EditorIconButton(
          key: const ValueKey('editor-rail-swap'),
          icon: Icons.swap_vert_rounded,
          label: strings.editorSwapColors,
          shortcut: 'X',
          onPressed: onSwap,
          tileSize: 32,
          iconSize: 16,
        ),
      ],
    );
  }
}
