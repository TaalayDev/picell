import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../app/theme/theme.dart';
import '../../../l10n/strings.dart';
import '../../widgets/editor/editor_atoms.dart';
import '../../widgets/pv/pv.dart';

import 'editor_layout.dart';

/// The pieces of editor chrome, handed to [EditorScaffold]. Each layout uses
/// only the slots it has room for and leaves the rest unbuilt.
@immutable
class EditorSlots {
  const EditorSlots({
    required this.topBar,
    required this.stage,
    this.timeline,
    this.optionsBar,
    this.toolRail,
    this.inspector,
    this.colorStrip,
    this.toolDock,
    this.inspectorSheet,
  });

  /// Takes the top safe-area inset; the slots below don't get it.
  final Widget topBar;

  /// Canvas plus whatever floats over it. Always gets the leftover space.
  final Widget stage;

  /// Wide: always there, collapsing to its bar. Stacked: only while the
  /// timeline sheet is open, in the color strip's place.
  final Widget? timeline;

  /// The active tool's options, right under the top bar.
  final Widget? optionsBar;

  /// Wide only, left of the stage.
  final Widget? toolRail;

  /// Wide only, right of the stage.
  final Widget? inspector;

  /// Stacked only, above the dock.
  final Widget? colorStrip;

  /// Stacked only, at the bottom.
  final Widget? toolDock;

  /// Stacked only: when set, takes the place of the timeline and color strip
  /// above the dock, so there are never more than two tiers under the stage.
  /// It sits in the layout rather than over it, so the canvas shrinks and
  /// stays whole. Capped at [inspectorSheetHeight] and 57% of the height.
  final Widget? inspectorSheet;

  static const double inspectorSheetHeight = 432;
}

/// Lays the editor out for its [EditorClass]: a stack of bars on phones and
/// compact folds, a rail · stage · inspector row on wide windows. In
/// [focusMode] only the stage shows, with a small restore pill.
///
/// The class comes from the width this widget is given, not the window, so an
/// editor in a split view picks the layout that fits its own pane.
class EditorScaffold extends StatefulWidget {
  const EditorScaffold({
    super.key,
    required this.builder,
    this.focusMode = false,
    this.leftHanded = false,
    this.onExitFocus,
  });

  /// Builds the slots for the chosen class, so callers can vary what goes in
  /// them (e.g. floating stage controls only when stacked).
  final EditorSlots Function(BuildContext context, EditorClass editorClass) builder;

  /// Hides every slot but the stage.
  final bool focusMode;

  /// Mirrors the wide tool rail and inspector sides for left-handed ergonomics.
  final bool leftHanded;

  /// The restore pill's action; required for it to show.
  final VoidCallback? onExitFocus;

  @override
  State<EditorScaffold> createState() => _EditorScaffoldState();
}

class _EditorScaffoldState extends State<EditorScaffold> {
  // Keeps the canvas mounted when the layout around it changes (size class,
  // focus mode), so its scene and viewport survive.
  final _stageKey = GlobalKey(debugLabel: 'editor-stage');

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final editorClass = EditorClass.forWidth(constraints.maxWidth);
      final slots = widget.builder(context, editorClass);
      final stage = KeyedSubtree(key: _stageKey, child: slots.stage);

      if (widget.focusMode) {
        final padding = MediaQuery.paddingOf(context);
        return Stack(
          children: [
            Positioned.fill(child: stage),
            if (widget.onExitFocus != null)
              Positioned(
                top: padding.top + PvSpace.sm,
                right: padding.right + PvSpace.sm,
                child: _RestorePill(onPressed: widget.onExitFocus!),
              ),
          ],
        );
      }

      final below = switch (editorClass) {
        EditorClass.wide => <Widget>[
            if (slots.optionsBar != null) slots.optionsBar!,
            Expanded(
              child: Row(
                children: widget.leftHanded
                    ? [
                        if (slots.inspector != null) slots.inspector!,
                        Expanded(child: stage),
                        if (slots.toolRail != null) slots.toolRail!,
                      ]
                    : [
                        if (slots.toolRail != null) slots.toolRail!,
                        Expanded(child: stage),
                        if (slots.inspector != null) slots.inspector!,
                      ],
              ),
            ),
            if (slots.timeline != null) slots.timeline!,
          ],
        EditorClass.phone || EditorClass.compact => <Widget>[
            if (slots.optionsBar != null) slots.optionsBar!,
            Expanded(child: stage),
            if (slots.inspectorSheet case final sheet?)
              SizedBox(
                height: math.min(EditorSlots.inspectorSheetHeight, constraints.maxHeight * 0.57),
                child: sheet,
              )
            else ...[
              if (slots.timeline != null) slots.timeline!,
              if (slots.colorStrip != null) slots.colorStrip!,
            ],
            if (slots.toolDock != null) slots.toolDock!,
          ],
      };
      return Column(
        children: [
          slots.topBar,
          // The top bar takes the top inset; nothing under it should again.
          Expanded(
            child: MediaQuery.removePadding(
              context: context,
              removeTop: true,
              child: Column(children: below),
            ),
          ),
        ],
      );
    });
  }
}

/// The only chrome in focus mode: 44 round, 80% opaque, top right.
class _RestorePill extends StatelessWidget {
  const _RestorePill({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final pv = context.pv;
    return Opacity(
      opacity: 0.8,
      child: Material(
        color: pv.surfaceHigh,
        shape: CircleBorder(side: BorderSide(color: pv.divider)),
        elevation: 2,
        child: EditorIconButton(
          key: const ValueKey('editor-focus-restore'),
          icon: Icons.fullscreen_exit_rounded,
          label: Strings.of(context).editorExitFocus,
          shortcut: 'Tab',
          onPressed: onPressed,
          tileSize: 44,
          radius: 22,
        ),
      ),
    );
  }
}
