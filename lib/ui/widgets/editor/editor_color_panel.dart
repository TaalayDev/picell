import 'package:picell/app/theme/atelier.dart';
import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../app/theme/theme.dart';
import '../../../core/colors.dart';
import '../../../l10n/strings.dart';
import '../../../pixel/services/palette_service.dart';
import '../../../providers/imported_palette_provider.dart';
import '../../../providers/palettes_provider.dart';
import '../notifications/app_notification.dart';
import '../panel/color_palette_panel.dart';
import '../pv/pv.dart';

const _kPaletteBasic = 'basic';
const _kPaletteShades = 'shades';
const _kPaletteComplementary = 'complementary';
const _kPaletteAnalogous = 'analogous';
const _kPaletteTriadic = 'triadic';
const _kPaletteMonochromatic = 'monochromatic';
const _kPaletteImported = 'imported';

const _kActionImport = '__action_import__';
const _kActionExtract = '__action_extract__';
const _kActionReplace = '__action_replace__';

/// Compact docked color panel for the desktop inspector:
/// active swatch + monospace hex + palette selector pill over a 7-column
/// rounded-square swatch grid. Supports curated presets, persistent custom
/// palettes, `.gpl`/`.hex`/`.pal`/PNG import, sprite extraction, and color
/// replacement.
class DesktopColorPanel extends HookConsumerWidget {
  const DesktopColorPanel({
    super.key,
    required this.currentColor,
    required this.onColorSelected,
    this.getCurrentLayerPixels,
    this.onReplaceColor,
  });

  final Color currentColor;
  final ValueChanged<Color> onColorSelected;
  final Uint32List Function()? getCurrentLayerPixels;
  final int Function(Color from, Color to, {int tolerance})? onReplaceColor;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pv = context.pv;
    final strings = Strings.of(context);
    final selectedId = useState<String>(_kPaletteBasic);
    final savedPalettes = ref.watch(savedPalettesProvider);
    final palettesNotifier = ref.read(savedPalettesProvider.notifier);
    final importedPalette = ref.watch(importedPaletteProvider);

    useEffect(() {
      if (importedPalette.isNotEmpty) {
        selectedId.value = _kPaletteImported;
      } else if (selectedId.value == _kPaletteImported) {
        selectedId.value = _kPaletteBasic;
      }
      return null;
    }, [importedPalette]);

    NamedPalette? activeSaved;
    for (final p in savedPalettes) {
      if (p.id == selectedId.value) {
        activeSaved = p;
        break;
      }
    }

    NamedPalette? activePreset;
    for (final p in PaletteService.builtInPresets) {
      if (p.id == selectedId.value) {
        activePreset = p;
        break;
      }
    }

    final List<Color> swatches;
    final String activeLabel;
    if (activeSaved != null) {
      swatches = activeSaved.colors;
      activeLabel = activeSaved.name;
    } else if (activePreset != null) {
      swatches = activePreset.colors;
      activeLabel = activePreset.name;
    } else {
      switch (selectedId.value) {
        case _kPaletteShades:
          swatches = ColorPaletteGenerator.generateShades(currentColor, 14);
          activeLabel = strings.paletteShades;
          break;
        case _kPaletteComplementary:
          swatches = ColorPaletteGenerator.generateComplementary(currentColor);
          activeLabel = strings.paletteComplementary;
          break;
        case _kPaletteAnalogous:
          swatches = ColorPaletteGenerator.generateAnalogous(currentColor, 7);
          activeLabel = strings.paletteAnalogous;
          break;
        case _kPaletteTriadic:
          swatches = ColorPaletteGenerator.generateTriadic(currentColor);
          activeLabel = strings.paletteTriadic;
          break;
        case _kPaletteMonochromatic:
          swatches = ColorPaletteGenerator.generateMonochromatic(currentColor, 14);
          activeLabel = strings.paletteMonochromatic;
          break;
        case _kPaletteImported when importedPalette.isNotEmpty:
          swatches = importedPalette;
          activeLabel = strings.paletteImported;
          break;
        default:
          swatches = kBasicColors;
          activeLabel = strings.paletteBasic;
      }
    }

    final isEditableUserPalette = activeSaved != null;
    final hex = '#${currentColor.toARGB32().toRadixString(16).padLeft(8, '0').toUpperCase().substring(2)}';

    Future<void> importPaletteFile() async {
      final picked = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['gpl', 'hex', 'pal', 'png'],
        withData: true,
      );
      if (picked == null || picked.files.isEmpty || !context.mounted) return;
      final file = picked.files.first;
      final bytes = file.bytes;
      if (bytes == null) return;

      final ext = (file.extension ?? '').toLowerCase();
      final name = file.name.replaceAll(RegExp(r'\.[^.]+$'), '');
      final parsed = ext == 'png'
          ? PaletteService.parsePngBytes(bytes)
          : PaletteService.parsePaletteText(utf8.decode(bytes, allowMalformed: true));

      if (parsed.isEmpty) {
        AppNotification.warning(context, 'No colors found in ${file.name}');
        return;
      }
      final created = palettesNotifier.createPalette(name, parsed);
      selectedId.value = created.id;
      AppNotification.success(context, 'Imported ${parsed.length} colors into ${created.name}');
    }

    void extractFromLayer() {
      final pixels = getCurrentLayerPixels?.call();
      if (pixels == null) return;
      final extracted = PaletteService.extractFromPixels(pixels);
      if (extracted.isEmpty) {
        AppNotification.info(context, 'Current layer has no opaque pixels');
        return;
      }
      final created = palettesNotifier.createPalette('Sprite Palette', extracted);
      selectedId.value = created.id;
      AppNotification.success(context, 'Extracted ${extracted.length} colors');
    }

    void openReplaceDialog() {
      if (onReplaceColor == null) return;
      _showReplaceColorDialog(context, currentColor, onReplaceColor!);
    }

    void handleMenuSelection(String value) {
      if (value == _kActionImport) {
        importPaletteFile();
      } else if (value == _kActionExtract) {
        extractFromLayer();
      } else if (value == _kActionReplace) {
        openReplaceDialog();
      } else {
        selectedId.value = value;
      }
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(PvSpace.md, PvSpace.md, PvSpace.md, PvSpace.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              PvPressable(
                onTap: () => _showColorPicker(context, palettesNotifier, activeSaved?.id ?? kDefaultCustomPaletteId),
                semanticLabel: strings.pickAColor,
                builder: (context, hovered) => Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      key: const ValueKey('desktop-color-active-swatch'),
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: currentColor,
                        borderRadius: BorderRadius.circular(9),
                        border: Border.all(
                          color: hovered ? pv.primary : pv.divider,
                          width: hovered ? 1.5 : 1,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      hex,
                      key: const ValueKey('desktop-color-hex'),
                      style: pv.mono(size: 13, weight: FontWeight.w500, color: pv.textPrimary),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: PvSpace.sm),
              Expanded(
                child: Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: _PaletteDropdown(
                    selectedId: selectedId.value,
                    activeLabel: activeLabel,
                    savedPalettes: savedPalettes,
                    hasImported: importedPalette.isNotEmpty,
                    canExtract: getCurrentLayerPixels != null,
                    canReplace: onReplaceColor != null,
                    onSelected: handleMenuSelection,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: PvSpace.md),
          Expanded(
            child: GridView.builder(
              key: const ValueKey('desktop-color-grid'),
              padding: EdgeInsets.zero,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
              ),
              itemCount: swatches.length + (isEditableUserPalette ? 1 : 0),
              itemBuilder: (context, index) {
                if (isEditableUserPalette && index == swatches.length) {
                  return _AddCustomSwatch(
                    onTap: () => palettesNotifier.addColor(activeSaved!.id, currentColor),
                  );
                }
                final color = swatches[index];
                final selected = color.toARGB32() == currentColor.toARGB32();
                return _SwatchTile(
                  color: color,
                  selected: selected,
                  onTap: () => onColorSelected(color),
                  onLongPress:
                      isEditableUserPalette ? () => palettesNotifier.removeColorAt(activeSaved!.id, index) : null,
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _showColorPicker(
    BuildContext context,
    SavedPalettesNotifier palettesNotifier,
    String targetPaletteId,
  ) {
    final strings = Strings.of(context);
    var pickerColor = currentColor;

    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(strings.pickAColor),
        content: SingleChildScrollView(
          child: ColorPicker(
            pickerColor: pickerColor,
            onColorChanged: (color) => pickerColor = color,
            pickerAreaHeightPercent: 0.7,
            enableAlpha: true,
            displayThumbColor: true,
            paletteType: PaletteType.hsvWithHue,
            pickerAreaBorderRadius: const BorderRadius.all(Radius.circular(8)),
            hexInputBar: true,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              palettesNotifier.addColor(targetPaletteId, pickerColor);
              onColorSelected(pickerColor);
              Navigator.of(context).pop();
            },
            child: Text(strings.addToCustomPalette),
          ),
          FilledButton(
            onPressed: () {
              onColorSelected(pickerColor);
              Navigator.of(context).pop();
            },
            child: Text(strings.select),
          ),
        ],
      ),
    );
  }

  void _showReplaceColorDialog(
    BuildContext context,
    Color fromColor,
    int Function(Color from, Color to, {int tolerance}) onReplace,
  ) {
    var targetColor = fromColor;
    var tolerance = 0;

    showDialog<void>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Replace Color on Layer'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ColorPicker(
                  pickerColor: targetColor,
                  onColorChanged: (c) => setState(() => targetColor = c),
                  pickerAreaHeightPercent: 0.6,
                  enableAlpha: true,
                  paletteType: PaletteType.hsvWithHue,
                  hexInputBar: true,
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text('Tolerance: $tolerance'),
                    Expanded(
                      child: Slider(
                        value: tolerance.toDouble(),
                        min: 0,
                        max: 64,
                        divisions: 16,
                        onChanged: (v) => setState(() => tolerance = v.round()),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(Strings.of(context).cancel),
            ),
            FilledButton(
              onPressed: () {
                final replaced = onReplace(fromColor, targetColor, tolerance: tolerance);
                Navigator.of(context).pop();
                if (replaced > 0) {
                  onColorSelected(targetColor);
                  AppNotification.success(context, 'Replaced $replaced pixels');
                } else {
                  AppNotification.info(context, 'No matching pixels on active layer');
                }
              },
              child: const Text('Replace'),
            ),
          ],
        ),
      ),
    );
  }
}

class _PaletteDropdown extends StatelessWidget {
  const _PaletteDropdown({
    required this.selectedId,
    required this.activeLabel,
    required this.savedPalettes,
    required this.hasImported,
    required this.canExtract,
    required this.canReplace,
    required this.onSelected,
  });

  final String selectedId;
  final String activeLabel;
  final List<NamedPalette> savedPalettes;
  final bool hasImported;
  final bool canExtract;
  final bool canReplace;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final pv = context.pv;
    final strings = Strings.of(context);

    PopupMenuItem<String> entry(String id, String label, {IconData? icon}) => PopupMenuItem<String>(
          value: id,
          height: 34,
          child: Row(
            children: [
              if (icon != null) ...[
                Icon(icon, size: 15, color: pv.textMuted),
                const SizedBox(width: 8),
              ],
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: pv.body(
                    size: 13,
                    weight: id == selectedId ? FontWeight.w600 : FontWeight.w400,
                    color: id == selectedId ? pv.accentText : pv.textPrimary,
                  ),
                ),
              ),
              if (id == selectedId) Icon(Icons.check_rounded, size: 15, color: pv.accentText),
            ],
          ),
        );

    return PopupMenuButton<String>(
      key: const ValueKey('desktop-color-palette-menu'),
      initialValue: selectedId,
      tooltip: activeLabel,
      position: PopupMenuPosition.under,
      color: pv.surfaceHigh,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(PvRadius.control),
        side: BorderSide(color: pv.divider),
      ),
      onSelected: onSelected,
      itemBuilder: (context) => [
        entry(_kPaletteBasic, strings.paletteBasic),
        entry(_kPaletteShades, strings.paletteShades),
        entry(_kPaletteComplementary, strings.paletteComplementary),
        entry(_kPaletteAnalogous, strings.paletteAnalogous),
        entry(_kPaletteTriadic, strings.paletteTriadic),
        entry(_kPaletteMonochromatic, strings.paletteMonochromatic),
        if (hasImported) entry(_kPaletteImported, strings.paletteImported),
        const PopupMenuDivider(height: 8),
        for (final preset in PaletteService.builtInPresets) entry(preset.id, preset.name),
        const PopupMenuDivider(height: 8),
        for (final saved in savedPalettes) entry(saved.id, saved.name, icon: Icons.bookmark_outline_rounded),
        const PopupMenuDivider(height: 8),
        entry(_kActionImport, 'Import (.gpl / .hex / .pal / .png)', icon: Icons.file_open_outlined),
        if (canExtract) entry(_kActionExtract, 'Extract from Layer', icon: Icons.colorize_rounded),
        if (canReplace) entry(_kActionReplace, 'Replace Color…', icon: Icons.find_replace_rounded),
      ],
      child: Container(
        height: 30,
        padding: const EdgeInsets.only(left: 10, right: 6),
        decoration: BoxDecoration(
          color: pv.surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: pv.divider),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                activeLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: pv.body(size: 12, weight: FontWeight.w500, color: pv.textPrimary),
              ),
            ),
            const SizedBox(width: 4),
            Icon(Icons.keyboard_arrow_down_rounded, size: 16, color: pv.textMuted),
          ],
        ),
      ),
    );
  }
}

class _SwatchTile extends StatelessWidget {
  const _SwatchTile({
    required this.color,
    required this.selected,
    required this.onTap,
    this.onLongPress,
  });

  final Color color;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final pv = context.pv;
    final label = '#${color.toARGB32().toRadixString(16).padLeft(8, '0').toUpperCase().substring(2)}';
    return GestureDetector(
      onLongPress: onLongPress,
      child: PvPressable(
        onTap: onTap,
        semanticLabel: label,
        builder: (context, hovered) {
          if (context.atelier) {
            return DecoratedBox(
                decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: color,
                    border: Border.all(
                        color: selected
                            ? Atelier.teal
                            : hovered
                                ? Atelier.paper
                                : Atelier.brass,
                        width: selected ? 3 : 1),
                    boxShadow: const [BoxShadow(offset: Offset(0, 2), color: Colors.black54)]));
          }
          if (selected) {
            return Container(
              padding: const EdgeInsets.all(1.5),
              decoration: BoxDecoration(
                color: pv.surface,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: pv.textPrimary, width: 2),
              ),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(5.5),
                ),
              ),
            );
          }
          return DecoratedBox(
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: hovered ? pv.primary : pv.divider,
                width: hovered ? 1.5 : 1,
              ),
            ),
          );
        },
      ),
    );
  }
}

class _AddCustomSwatch extends StatelessWidget {
  const _AddCustomSwatch({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final pv = context.pv;
    return PvPressable(
      onTap: onTap,
      semanticLabel: Strings.of(context).addToCustomPalette,
      builder: (context, hovered) => DecoratedBox(
        decoration: BoxDecoration(
          color: hovered ? pv.hover : pv.surfaceHigh,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: hovered ? pv.primary : pv.divider),
        ),
        child: Icon(Icons.add_rounded, size: 16, color: pv.textMuted),
      ),
    );
  }
}
