import 'dart:math' as math;
import 'package:picell/app/theme/atelier.dart';
import 'package:flutter/material.dart';

import '../../../app/theme/theme.dart';
import '../../../data/models/selection_region.dart';
import '../../../l10n/strings.dart';
import '../../../pixel/tools.dart';
import '../../../providers/editor_tool_memory_provider.dart';
import '../../screens/editor/editor_layout.dart';
import '../gradient_options_bar.dart';
import '../pv/pv.dart';
import '../selection_mode_toggle.dart';
import '../tool_bar.dart';
import '../wand_options_bar.dart';
import 'editor_atoms.dart';

/// What the strip shows for a tool. Changing kind swaps the strip's content.
enum _StripKind { brush, spray, shape, select, wand, gradient, plain }

_StripKind _kindFor(PixelTool tool) => switch (tool) {
      PixelTool.pencil || PixelTool.brush || PixelTool.eraser || PixelTool.textureBrush => _StripKind.brush,
      PixelTool.sprayPaint => _StripKind.spray,
      PixelTool.smartSelect => _StripKind.wand,
      PixelTool.gradient => _StripKind.gradient,
      _ when selectionTools.contains(tool) => _StripKind.select,
      _ when shapeTools.contains(tool) || tool == PixelTool.pen || tool == PixelTool.curve => _StripKind.shape,
      _ => _StripKind.plain,
    };

/// The phone's one contextual strip, floating at the bottom of the stage.
///
/// Undo and redo sit at the thumb end. The rest follows the active tool:
/// brush size (and spray intensity), symmetry, selection mode and wand
/// tolerance, or gradient options. Swaps with a 180 ms cross-fade.
class EditorContextStrip extends StatelessWidget {
  const EditorContextStrip({
    super.key,
    required this.currentTool,
    required this.brushSize,
    required this.sprayIntensity,
    required this.selectionMode,
    required this.currentModifier,
    required this.onSelectModifier,
    required this.primaryColor,
    this.onUndo,
    this.onRedo,
  });

  final ValueNotifier<PixelTool> currentTool;
  final ValueNotifier<int> brushSize;
  final ValueNotifier<int> sprayIntensity;
  final ValueNotifier<SelectionMode> selectionMode;
  final ValueNotifier<PixelModifier> currentModifier;
  final ValueChanged<PixelModifier> onSelectModifier;
  final Color primaryColor;
  final VoidCallback? onUndo;
  final VoidCallback? onRedo;

  @override
  Widget build(BuildContext context) {
    final strings = Strings.of(context);

    return ValueListenableBuilder<PixelTool>(
      valueListenable: currentTool,
      builder: (context, tool, _) {
        final kind = _kindFor(tool);
        return ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: EditorFloatingPill(
            key: const ValueKey('editor-context-strip'),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                EditorIconButton(
                  key: const ValueKey('editor-strip-undo'),
                  icon: Icons.undo_rounded,
                  label: strings.undo,
                  onPressed: onUndo,
                  tileSize: 40,
                ),
                EditorIconButton(
                  key: const ValueKey('editor-strip-redo'),
                  icon: Icons.redo_rounded,
                  label: strings.redo,
                  onPressed: onRedo,
                  tileSize: 40,
                ),
                if (kind != _StripKind.plain) ...[
                  const _Divider(),
                  Flexible(
                    child: AnimatedSwitcher(
                      // A plain cross-fade, kept under reduced motion.
                      duration: const Duration(milliseconds: 180),
                      switchInCurve: Curves.easeOut,
                      switchOutCurve: Curves.easeOut,
                      layoutBuilder: (current, previous) => Stack(
                        alignment: AlignmentDirectional.centerStart,
                        children: [...previous, if (current != null) current],
                      ),
                      child: KeyedSubtree(key: ValueKey(kind), child: _content(context, kind)),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _content(BuildContext context, _StripKind kind) {
    final strings = Strings.of(context);
    Widget symmetry() => EditorModifierMenu(
          currentModifier: currentModifier,
          onSelectModifier: onSelectModifier,
          child: (context, modifier, open) => _SymmetryButton(modifier: modifier, onPressed: open),
        );
    Widget scrolling(Widget child) => SingleChildScrollView(scrollDirection: Axis.horizontal, child: child);

    return switch (kind) {
      _StripKind.brush => Row(
          children: [
            Expanded(child: _StripSlider(label: strings.size, value: brushSize, min: 1, max: 10, unit: 'px')),
            symmetry(),
          ],
        ),
      _StripKind.spray => Row(
          children: [
            Expanded(child: _StripSlider(label: strings.size, value: brushSize, min: 1, max: 10, unit: 'px')),
            Expanded(child: _StripSlider(label: strings.editorIntensity, value: sprayIntensity, min: 1, max: 10)),
            symmetry(),
          ],
        ),
      _StripKind.shape => Row(mainAxisSize: MainAxisSize.min, children: [symmetry()]),
      _StripKind.select => scrolling(SelectionModeToggle(mode: selectionMode)),
      _StripKind.wand => scrolling(Row(
          children: [
            SelectionModeToggle(mode: selectionMode),
            const SizedBox(width: PvSpace.sm),
            const WandOptionsBar(),
          ],
        )),
      _StripKind.gradient => scrolling(GradientOptionsBar(primaryColor: primaryColor)),
      _StripKind.plain => const SizedBox.shrink(),
    };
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

class _SymmetryButton extends StatelessWidget {
  const _SymmetryButton({required this.modifier, required this.onPressed});

  final PixelModifier modifier;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final pv = context.pv;
    final active = modifier != PixelModifier.none;
    final label = Strings.of(context).editorSymmetry;
    return Tooltip(
      message: label,
      child: Semantics(
        button: true,
        selected: active,
        label: label,
        child: InkResponse(
          key: const ValueKey('editor-strip-symmetry'),
          onTap: onPressed,
          radius: 22,
          child: SizedBox.square(
            dimension: EditorMetrics.minTarget,
            child: Center(
              child: Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: active ? pv.accentMuted : null,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: EditorModifierMenu.iconFor(modifier, active ? pv.accentText : pv.textMuted, size: 20),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A labelled slider: track 4, thumb 20, value in mono on the right.
class _StripSlider extends StatelessWidget {
  const _StripSlider({required this.label, required this.value, required this.min, required this.max, this.unit = ''});

  final String label;
  final ValueNotifier<int> value;
  final int min;
  final int max;
  final String unit;

  @override
  Widget build(BuildContext context) {
    final pv = context.pv;
    return ValueListenableBuilder<int>(
      valueListenable: value,
      builder: (context, current, _) => Row(
        children: [
          if (context.atelier && unit == 'px')
            Semantics(
                label: label,
                child: GestureDetector(
                    onPanUpdate: (d) {
                      final relative = d.localPosition - const Offset(16, 16);
                      if (relative.distance < 4) return;
                      final turn = (relative.direction - math.pi * .75) % (2 * math.pi);
                      if (turn <= 1.5 * math.pi) value.value = min + ((max - min) * turn / (math.pi * 1.5)).round();
                    },
                    child:
                        CustomPaint(size: const Size.square(32), painter: PressureDial((current - min) / (max - min)))))
          else
            Text(label, style: pv.body(size: 12, color: pv.textMuted)),
          Expanded(
            child: SliderTheme(
              data: SliderTheme.of(context).copyWith(
                trackHeight: 4,
                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10),
                overlayShape: const RoundSliderOverlayShape(overlayRadius: 18),
                activeTrackColor: pv.primary,
                inactiveTrackColor: pv.divider,
                thumbColor: pv.textPrimary,
                overlayColor: pv.primary.withValues(alpha: 0.12),
              ),
              child: Slider(
                value: current.clamp(min, max).toDouble(),
                min: min.toDouble(),
                max: max.toDouble(),
                divisions: max - min,
                label: '$current$unit',
                semanticFormatterCallback: (v) => '$label ${v.round()}$unit',
                onChanged: (v) => value.value = v.round(),
              ),
            ),
          ),
          SizedBox(
            width: 32,
            child: Text('$current$unit', style: pv.mono(size: 12, color: pv.textPrimary)),
          ),
        ],
      ),
    );
  }
}
