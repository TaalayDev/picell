import 'package:picell/app/theme/atelier.dart';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../app/theme/theme.dart';
import '../../../core/utils/ios_duo_layout.dart';
import '../../../l10n/strings.dart';
import '../../../providers/editor_workspace_provider.dart';
import '../../screens/editor/editor_layout.dart';
import '../../screens/editor/editor_workspace_scope.dart';
import '../home/home_pill_button.dart';
import '../pv/pv.dart';
import 'editor_atoms.dart';

/// A canvas view option shown as a top-bar toggle on wide windows.
typedef EditorViewToggle = ({
  Key key,
  IconData icon,
  String label,
  String? shortcut,
  bool active,
  VoidCallback? onToggle,
});

/// The editor's single top bar.
///
/// Wide: home, project tabs, undo / redo / history, view toggles, More and
/// Export. Phone and compact: back, the project pill (which switches tabs),
/// More and Export. Export is the one filled accent, and turns tonal while an
/// edit session owns Apply.
class EditorTopBar extends StatelessWidget {
  const EditorTopBar({
    super.key,
    required this.editorClass,
    required this.projectId,
    this.zoom = 1,
    required this.title,
    required this.sizeLabel,
    required this.moreMenu,
    required this.onExport,
    this.hasUnsavedChanges = false,
    this.onUndo,
    this.onRedo,
    this.onShowHistory,
    this.viewToggles = const [],
    this.sessionOpen = false,
  });

  final EditorClass editorClass;
  final double zoom;
  final int projectId;
  final String title;

  /// Canvas size, e.g. `32×32`.
  final String sizeLabel;
  final bool hasUnsavedChanges;
  final VoidCallback? onUndo;
  final VoidCallback? onRedo;
  final VoidCallback? onShowHistory;

  /// Wide only; stacked layouts keep these in [moreMenu].
  final List<EditorViewToggle> viewToggles;

  /// The overflow button with its menu, usually an `EditorMoreMenu`.
  final Widget moreMenu;
  final VoidCallback onExport;

  /// An edit session is open, so Apply is the filled accent instead.
  final bool sessionOpen;

  @override
  Widget build(BuildContext context) {
    final pv = context.pv;
    final strings = Strings.of(context);
    final scope = EditorWorkspaceScope.maybeOf(context);
    final duo = DuoLayoutScope.topBarMetricsOf(context);
    final padding = MediaQuery.paddingOf(context);
    final height = editorClass.metrics.topBar;

    void exit() {
      if (scope != null) {
        scope.onExit();
      } else {
        Navigator.of(context).maybePop();
      }
    }

    // Very narrow phones keep Export as a round icon button.
    final narrow = !editorClass.isWide && MediaQuery.sizeOf(context).width < 360;
    final export = narrow
        ? _ExportIconButton(filled: !sessionOpen, label: strings.export, onTap: onExport)
        : HomePillButton(
            key: const ValueKey('editor-top-export'),
            label: strings.export,
            icon: Icons.file_upload_outlined,
            filled: !sessionOpen,
            // Desktop pointers get the compact pill; touch gets a 44 target.
            height: editorClass.isWide ? 36 : EditorMetrics.minTarget,
            onTap: onExport,
          );

    final Widget row;
    if (editorClass.isWide) {
      row = Row(
        children: [
          const SizedBox(width: PvSpace.sm),
          EditorIconButton(
            key: const ValueKey('editor-top-home'),
            icon: Icons.home_outlined,
            label: strings.projects,
            onPressed: exit,
            tileSize: 36,
          ),
          const _Hairline(),
          Expanded(
            child: scope == null
                ? Padding(
                    padding: const EdgeInsets.symmetric(horizontal: PvSpace.md),
                    child: _ProjectLabel(title: title, sizeLabel: sizeLabel, unsaved: hasUnsavedChanges),
                  )
                : _TabStrip(scope: scope),
          ),
          if (context.atelier && MediaQuery.sizeOf(context).width >= 1080)
            Row(children: [
              CustomPaint(size: const Size.square(26), painter: PressureDial((zoom - .5) / 4.5)),
              const SizedBox(width: 4),
              Text('${(zoom * 100).round()}%', style: pv.mono(size: 11, color: Atelier.paper)),
              const SizedBox(width: 8)
            ]),
          const _Hairline(),
          EditorIconButton(
            key: const ValueKey('editor-top-undo'),
            icon: Icons.undo_rounded,
            label: strings.undo,
            shortcut: _cmd('Z'),
            onPressed: onUndo,
            tileSize: 36,
          ),
          EditorIconButton(
            key: const ValueKey('editor-top-redo'),
            icon: Icons.redo_rounded,
            label: strings.redo,
            shortcut: _cmd('Shift + Z'),
            onPressed: onRedo,
            tileSize: 36,
          ),
          EditorIconButton(
            key: const ValueKey('editor-top-history'),
            icon: Icons.history_rounded,
            label: strings.undoHistoryTitle,
            shortcut: _cmd('H'),
            onPressed: onShowHistory,
            tileSize: 36,
          ),
          if (viewToggles.isNotEmpty) ...[
            const _Hairline(),
            for (final toggle in viewToggles)
              EditorIconButton(
                key: toggle.key,
                icon: toggle.icon,
                label: toggle.label,
                shortcut: toggle.shortcut,
                selected: toggle.active,
                onPressed: toggle.onToggle,
                tileSize: 36,
              ),
          ],
          const _Hairline(),
          moreMenu,
          const SizedBox(width: PvSpace.sm),
          export,
          const SizedBox(width: PvSpace.md),
        ],
      );
    } else {
      row = Row(
        children: [
          const SizedBox(width: PvSpace.xs),
          EditorIconButton(
            key: const ValueKey('editor-top-back'),
            icon: Icons.chevron_left_rounded,
            label: strings.editorBackToProjects,
            onPressed: exit,
            tileSize: 40,
            iconSize: 24,
          ),
          Expanded(
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: _ProjectPill(
                title: title,
                sizeLabel: context.atelier && zoom != 1 ? '${(zoom * 100).round()}%' : sizeLabel,
                unsaved: hasUnsavedChanges,
                onTap: scope == null ? null : () => _showProjectSwitcher(context, scope),
              ),
            ),
          ),
          moreMenu,
          const SizedBox(width: PvSpace.xs),
          export,
          const SizedBox(width: PvSpace.sm),
        ],
      );
    }

    final bar = SizedBox(key: const ValueKey('editor-top-bar'), height: height, child: row);

    return Material(
      color: pv.surface,
      child: DecoratedBox(
        decoration: context.atelier
            ? Atelier.plate(radius: 0, vertical: false)
            : BoxDecoration(border: Border(bottom: BorderSide(color: pv.divider))),
        child: CustomPaint(
            foregroundPainter: context.atelier ? const WorkshopFinish() : null,
            child: duo != null
                ? Padding(
                    padding: EdgeInsets.fromLTRB(
                      padding.left,
                      duo.topOffset,
                      math.max(padding.right, duo.trailingClearance),
                      duo.bottomPadding,
                    ),
                    child: bar,
                  )
                : SafeArea(bottom: false, child: bar)),
      ),
    );
  }
}

String _cmd(String key) => defaultTargetPlatform == TargetPlatform.macOS ? 'Cmd + $key' : 'Ctrl + $key';

class _ExportIconButton extends StatelessWidget {
  const _ExportIconButton({required this.filled, required this.label, required this.onTap});

  final bool filled;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final pv = context.pv;
    return Tooltip(
      message: label,
      child: PvPressable(
        onTap: onTap,
        semanticLabel: label,
        builder: (context, hovered) => SizedBox.square(
          key: const ValueKey('editor-top-export'),
          dimension: EditorMetrics.minTarget,
          child: Center(
            child: Container(
              width: 36,
              height: 36,
              decoration: context.atelier
                  ? Atelier.plate(gold: filled)
                  : BoxDecoration(
                      color: filled ? pv.primary : pv.accentMuted,
                      shape: BoxShape.circle,
                      border: Border.all(color: hovered ? pv.primary : pv.primary.withValues(alpha: 0), width: 2),
                    ),
              child: context.atelier
                  ? Atelier.icon(Icons.file_upload_outlined, filled ? pv.ink : pv.accentText)
                  : Icon(Icons.file_upload_outlined, size: 20, color: filled ? pv.ink : pv.accentText),
            ),
          ),
        ),
      ),
    );
  }
}

class _Hairline extends StatelessWidget {
  const _Hairline();

  @override
  Widget build(BuildContext context) => Container(
        width: 1,
        height: 24,
        margin: const EdgeInsets.symmetric(horizontal: PvSpace.xs),
        color: context.pv.divider,
      );
}

class _SavedDot extends StatelessWidget {
  const _SavedDot({required this.unsaved});

  final bool unsaved;

  @override
  Widget build(BuildContext context) {
    final pv = context.pv;
    final strings = Strings.of(context);
    return Semantics(
      label: unsaved ? strings.editorUnsavedChanges : strings.editorSaved,
      child: Container(
        key: ValueKey(unsaved ? 'editor-unsaved-dot' : 'editor-saved-dot'),
        width: 7,
        height: 7,
        decoration: BoxDecoration(color: unsaved ? pv.warn : pv.ok, shape: BoxShape.circle),
      ),
    );
  }
}

class _ProjectLabel extends StatelessWidget {
  const _ProjectLabel({required this.title, required this.sizeLabel, required this.unsaved});

  final String title;
  final String sizeLabel;
  final bool unsaved;

  @override
  Widget build(BuildContext context) {
    final pv = context.pv;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _SavedDot(unsaved: unsaved),
        const SizedBox(width: PvSpace.sm),
        Flexible(
          flex: 3,
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: pv.body(size: 14, weight: FontWeight.w600, color: pv.textPrimary),
          ),
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            sizeLabel,
            maxLines: 1,
            softWrap: false,
            overflow: TextOverflow.clip,
            style: pv.pixelAccent(size: 12, color: pv.textMuted),
          ),
        ),
      ],
    );
  }
}

/// Name, size and saved state of the open project. Opens the switcher.
class _ProjectPill extends StatelessWidget {
  const _ProjectPill({required this.title, required this.sizeLabel, required this.unsaved, this.onTap});

  final String title;
  final String sizeLabel;
  final bool unsaved;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final pv = context.pv;
    final strings = Strings.of(context);
    return PvPressable(
      onTap: onTap,
      semanticLabel: onTap == null ? null : strings.editorSwitchProject,
      // A 36 pill in a 44 tap area.
      builder: (context, hovered) => SizedBox(
        height: EditorMetrics.minTarget,
        child: Center(
          widthFactor: 1,
          child: Container(
            key: const ValueKey('editor-project-pill'),
            height: 36,
            padding: const EdgeInsets.only(left: 12, right: 8),
            decoration: BoxDecoration(
              color: pv.surfaceHigh,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: hovered ? pv.primary : pv.divider),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(child: _ProjectLabel(title: title, sizeLabel: sizeLabel, unsaved: unsaved)),
                if (onTap != null) ...[
                  const SizedBox(width: 2),
                  Icon(Icons.expand_more_rounded, size: 18, color: pv.textMuted),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TabStrip extends StatelessWidget {
  const _TabStrip({required this.scope});

  final EditorWorkspaceScope scope;

  @override
  Widget build(BuildContext context) {
    final strings = Strings.of(context);
    final tabs = scope.state.tabs;
    return Row(
      children: [
        Flexible(
          child: ReorderableListView.builder(
            scrollDirection: Axis.horizontal,
            shrinkWrap: true,
            buildDefaultDragHandles: false,
            padding: const EdgeInsets.symmetric(horizontal: PvSpace.xs),
            onReorder: scope.onReorder,
            itemCount: tabs.length,
            itemBuilder: (context, index) {
              final tab = tabs[index];
              return ReorderableDragStartListener(
                key: ValueKey('editor-tab-${tab.projectId}'),
                index: index,
                child: _EditorTab(
                  tab: tab,
                  selected: tab.projectId == scope.state.activeProjectId,
                  loading: scope.loadingProjectId == tab.projectId,
                  onTap: () => scope.onActivate(tab.projectId),
                  onClose: () => scope.onClose(tab.projectId),
                ),
              );
            },
          ),
        ),
        EditorIconButton(
          key: const ValueKey('editor-top-add-tab'),
          icon: Icons.add_rounded,
          label: strings.openProject,
          onPressed: scope.onOpenProject,
          tileSize: 32,
        ),
      ],
    );
  }
}

class _EditorTab extends StatelessWidget {
  const _EditorTab({
    required this.tab,
    required this.selected,
    required this.loading,
    required this.onTap,
    required this.onClose,
  });

  final ProjectEditorTab tab;
  final bool selected;
  final bool loading;
  final VoidCallback onTap;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final pv = context.pv;
    final strings = Strings.of(context);
    final foreground = selected ? pv.accentText : pv.textMuted;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 6),
      child: PvPressable(
        onTap: onTap,
        semanticLabel: tab.project.name,
        builder: (context, hovered) => Container(
          constraints: const BoxConstraints(minWidth: 96, maxWidth: 220),
          padding: const EdgeInsets.only(left: 12, right: 2),
          decoration: BoxDecoration(
            color: selected ? pv.accentMuted : (hovered ? pv.hover : null),
            borderRadius: BorderRadius.circular(PvRadius.tile),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (loading)
                SizedBox(
                  key: const ValueKey('editor-tab-loading'),
                  width: 12,
                  height: 12,
                  child: CircularProgressIndicator(strokeWidth: 2, color: foreground),
                )
              else if (tab.hasUnsavedChanges)
                const _SavedDot(unsaved: true),
              if (loading || tab.hasUnsavedChanges) const SizedBox(width: 6),
              Flexible(
                child: Text(
                  tab.project.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: pv.body(
                    size: 13,
                    color: foreground,
                    weight: selected ? FontWeight.w600 : FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Text(
                '${tab.project.width}×${tab.project.height}',
                style: pv.pixelAccent(size: 11, color: pv.textMuted),
              ),
              IconButton(
                tooltip: strings.close,
                visualDensity: VisualDensity.compact,
                iconSize: 14,
                color: pv.textMuted,
                onPressed: onClose,
                icon: const Icon(Icons.close_rounded),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Future<void> _showProjectSwitcher(BuildContext context, EditorWorkspaceScope scope) {
  final strings = Strings.of(context);
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (sheetContext) {
      final pv = sheetContext.pv;
      return SafeArea(
        child: ListView(
          key: const ValueKey('editor-project-switcher'),
          shrinkWrap: true,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(PvSpace.lg, 0, PvSpace.lg, PvSpace.sm),
              child: Text(strings.editorSwitchProject, style: pv.body(size: 16, weight: FontWeight.w600)),
            ),
            for (final tab in scope.state.tabs)
              ListTile(
                key: ValueKey('editor-switcher-${tab.projectId}'),
                selected: tab.projectId == scope.state.activeProjectId,
                selectedTileColor: pv.accentMuted,
                leading: _SavedDot(unsaved: tab.hasUnsavedChanges),
                minLeadingWidth: 8,
                title: Text(tab.project.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                subtitle: Text('${tab.project.width}×${tab.project.height}'),
                trailing: IconButton(
                  tooltip: strings.close,
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () {
                    Navigator.of(sheetContext).pop();
                    scope.onClose(tab.projectId);
                  },
                ),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  scope.onActivate(tab.projectId);
                },
              ),
            ListTile(
              key: const ValueKey('editor-switcher-open'),
              leading: const Icon(Icons.add_rounded),
              title: Text(strings.openProject),
              onTap: () {
                Navigator.of(sheetContext).pop();
                scope.onOpenProject();
              },
            ),
          ],
        ),
      );
    },
  );
}
