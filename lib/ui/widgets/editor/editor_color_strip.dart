import 'package:picell/app/theme/atelier.dart';
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../app/theme/theme.dart';
import '../../../core/colors.dart';
import '../../../l10n/strings.dart';
import '../../../providers/imported_palette_provider.dart';
import '../../screens/editor/editor_layout.dart';
import '../pv/pv.dart';
import 'editor_atoms.dart';

/// The phone and compact color strip, above the tool dock.
///
/// The active color (32, with the secondary peeking behind it) opens the full
/// palette; a long press swaps the pair. Then the eyedropper, then one row of
/// 28 px swatches, each in a 44 px target: the imported palette when there is
/// one, else the basic colors.
class ColorQuickStrip extends ConsumerWidget {
  const ColorQuickStrip({
    super.key,
    required this.editorClass,
    required this.currentColor,
    required this.secondaryColor,
    required this.onColorSelected,
    required this.onOpenPalette,
    required this.onSwapColors,
    required this.isEyedropperSelected,
    required this.onSelectEyedropper,
  });

  final EditorClass editorClass;
  final Color currentColor;
  final Color secondaryColor;
  final ValueChanged<Color> onColorSelected;
  final VoidCallback onOpenPalette;
  final VoidCallback onSwapColors;
  final bool isEyedropperSelected;
  final VoidCallback onSelectEyedropper;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pv = context.pv;
    final strings = Strings.of(context);
    final imported = ref.watch(importedPaletteProvider);
    final swatches = imported.isNotEmpty ? imported : kBasicColors;
    final padding = MediaQuery.paddingOf(context);
    final current = currentColor.toARGB32();

    return Container(
      key: const ValueKey('editor-color-strip'),
      height: editorClass.metrics.colorStrip,
      padding: EdgeInsets.only(left: padding.left + PvSpace.sm, right: padding.right),
      decoration: context.atelier
          ? Atelier.plate(radius: 0, vertical: false)
          : BoxDecoration(
              color: pv.surface,
              border: Border(top: BorderSide(color: pv.divider)),
            ),
      child: Row(
        children: [
          _ActiveColor(
            primary: currentColor,
            secondary: secondaryColor,
            label: strings.colorPalette,
            onTap: onOpenPalette,
            onLongPress: onSwapColors,
          ),
          EditorIconButton(
            key: const ValueKey('editor-strip-eyedropper'),
            icon: Icons.colorize_outlined,
            label: strings.eyedropper,
            shortcut: 'I',
            selected: isEyedropperSelected,
            onPressed: onSelectEyedropper,
            tileSize: 36,
            iconSize: 18,
          ),
          Container(width: 1, height: 24, margin: const EdgeInsets.only(right: 2), color: pv.divider),
          Expanded(
            child: ListView.builder(
              key: const ValueKey('editor-color-swatches'),
              scrollDirection: Axis.horizontal,
              itemCount: swatches.length,
              itemBuilder: (context, index) {
                final color = swatches[index];
                return _Swatch(
                  key: ValueKey('editor-swatch-$index'),
                  color: color,
                  selected: color.toARGB32() == current,
                  onTap: () => onColorSelected(color),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ActiveColor extends StatelessWidget {
  const _ActiveColor({
    required this.primary,
    required this.secondary,
    required this.label,
    required this.onTap,
    required this.onLongPress,
  });

  final Color primary;
  final Color secondary;
  final String label;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    final pv = context.pv;
    BoxDecoration swatch(Color color, double radius) => BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(color: pv.textPrimary.withValues(alpha: 0.7), width: 1.5),
        );

    return Tooltip(
      message: label,
      child: Semantics(
        button: true,
        label: label,
        child: GestureDetector(
          key: const ValueKey('editor-active-color'),
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          onLongPress: onLongPress,
          child: SizedBox(
            width: 48,
            height: EditorMetrics.minTarget,
            child: Stack(
              children: [
                Positioned(
                    left: 16, top: 12, child: Container(width: 24, height: 24, decoration: swatch(secondary, 6))),
                Positioned(left: 4, top: 6, child: Container(width: 32, height: 32, decoration: swatch(primary, 8))),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({super.key, required this.color, required this.selected, required this.onTap});

  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final pv = context.pv;
    final hex = '#${(color.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';
    return Semantics(
      button: true,
      selected: selected,
      label: hex,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          width: EditorMetrics.minTarget,
          child: Center(
            child: AnimatedContainer(
              duration: Duration(milliseconds: MediaQuery.disableAnimationsOf(context) ? 0 : 120),
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(context.atelier ? 14 : 7),
                border: Border.all(
                  color: selected ? pv.textPrimary : pv.divider,
                  width: selected ? 2 : 1,
                ),
                boxShadow: selected ? [BoxShadow(color: pv.primary.withValues(alpha: 0.5), spreadRadius: 1.5)] : null,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
