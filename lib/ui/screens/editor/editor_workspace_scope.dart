import 'package:flutter/widgets.dart';

import '../../../providers/editor_workspace_provider.dart';

/// Hands the open project tabs and the workspace's tab actions to the editor
/// below, so the editor's own top bar can show the tabs (wide) or the project
/// switcher (stacked) instead of the workspace drawing a separate tab strip.
class EditorWorkspaceScope extends InheritedWidget {
  const EditorWorkspaceScope({
    super.key,
    required this.state,
    required this.onActivate,
    required this.onClose,
    required this.onReorder,
    required this.onOpenProject,
    required this.onExit,
    this.loadingProjectId,
    required super.child,
  });

  final EditorWorkspaceState state;
  final int? loadingProjectId;
  final ValueChanged<int> onActivate;
  final ValueChanged<int> onClose;
  final void Function(int oldIndex, int newIndex) onReorder;

  /// Picks another project to open in a new tab.
  final VoidCallback onOpenProject;

  /// Saves and leaves for the home screen.
  final VoidCallback onExit;

  static EditorWorkspaceScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<EditorWorkspaceScope>();

  @override
  bool updateShouldNotify(EditorWorkspaceScope oldWidget) =>
      state != oldWidget.state ||
      loadingProjectId != oldWidget.loadingProjectId ||
      onActivate != oldWidget.onActivate ||
      onClose != oldWidget.onClose ||
      onReorder != oldWidget.onReorder ||
      onOpenProject != oldWidget.onOpenProject ||
      onExit != oldWidget.onExit;
}
