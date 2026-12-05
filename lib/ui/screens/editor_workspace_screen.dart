import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../../providers/providers.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../data/models/project_model.dart';
import '../../l10n/strings.dart';
import '../../pixel/providers/pixel_canvas_provider.dart';
import '../../providers/editor_workspace_provider.dart';
import '../../providers/projects_provider.dart';
import '../widgets/project_tabs_bar.dart';
import 'editor/editor_workspace_scope.dart';
import '../widgets/project_tab_launcher.dart';
import '../widgets/project_workspace_shortcuts.dart';
import 'pixel_canvas_screen.dart';
import 'tileset_generator/tileset_collection_screen.dart';
import '../../pixel/tileset/tileset_project.dart';
import '../../pixel/tileset/tileset_collection.dart';

class EditorWorkspaceScreen extends ConsumerStatefulWidget {
  const EditorWorkspaceScreen({
    super.key,
    required this.initialProject,
    this.openBoneRigExample = false,
  });

  final Project initialProject;

  /// Opens the bone rig editor on [initialProject] with an example rig set up.
  final bool openBoneRigExample;

  @override
  ConsumerState<EditorWorkspaceScreen> createState() => _EditorWorkspaceScreenState();
}

class _EditorWorkspaceScreenState extends ConsumerState<EditorWorkspaceScreen> {
  static const _maxResidentEditors = 4;

  final Set<int> _residentProjectIds = {};
  final List<int> _recentProjectIds = [];
  bool _isChangingResidency = false;
  int? _loadingProjectId;
  final _tilesetKeys = <int, GlobalKey<TilesetCollectionScreenState>>{};
  bool _allowExit = false;
  bool _exiting = false;

  /// Lets an evicted editor unmount before the next one mounts. A window that
  /// is hidden or occluded produces no frames, so the wait must be bounded.
  Future<void> _settleFrame() =>
      WidgetsBinding.instance.endOfFrame.timeout(const Duration(milliseconds: 500), onTimeout: () {});

  Future<bool> _flushEditor(ProjectEditorTab tab) async {
    if (tab.project.type == ProjectType.proceduralTileset) {
      return await _tilesetKeys[tab.projectId]?.currentState?.flushPendingSave() ?? false;
    }
    return ref.read(pixelCanvasNotifierProvider(tab.project).notifier).flushPendingProjectSave();
  }

  Future<void> _saveTileset(int projectId, TilesetCollection collection) async {
    final project = ref.read(editorWorkspaceProvider).tabs.firstWhere((t) => t.projectId == projectId).project;
    final updated = await compute(projectWithTilesetCollection, (project: project, collection: collection));
    final repo = ref.read(projectRepo);
    await repo.updateProject(updated);
    // The legacy write queue logs failures rather than propagating them.
    // Read back before allowing a dirty session to be discarded.
    final stored = await repo.fetchProject(projectId);
    if (stored?.tilesetData != updated.tilesetData || stored?.name != updated.name) {
      throw StateError('Tileset changes were not persisted');
    }
    if (mounted) ref.read(editorWorkspaceProvider.notifier).updateProject(updated);
  }

  Future<void> _exitWorkspace() async {
    if (_exiting) return;
    _exiting = true;
    try {
      for (final tab in List<ProjectEditorTab>.of(ref.read(editorWorkspaceProvider).tabs)) {
        if (_residentProjectIds.contains(tab.projectId) && !await _flushEditor(tab)) {
          if (mounted) _showPersistenceError();
          return;
        }
      }
      if (!mounted) return;
      setState(() => _allowExit = true);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) Navigator.of(context).pop();
      });
    } finally {
      _exiting = false;
    }
  }

  @override
  void initState() {
    super.initState();
    EditorWorkspacePresence.openProject = _openProject;
    _residentProjectIds.add(widget.initialProject.id);
    _recentProjectIds.add(widget.initialProject.id);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(editorWorkspaceProvider.notifier).startWorkspace(widget.initialProject);
    });
  }

  @override
  void dispose() {
    EditorWorkspacePresence.openProject = null;
    super.dispose();
  }

  Future<void> _showProjectPicker() async {
    final selected = await ProjectTabLauncher.show(context);
    if (selected == null || !mounted) return;

    var project = selected;
    if (project.frames.isEmpty || project.frames.first.layers.isEmpty) {
      final loaded = await ref.read(projectsProvider.notifier).getProject(project.id);
      if (loaded == null || !mounted) return;
      project = loaded;
    }

    await _openProject(project);
  }

  void _markRecentlyUsed(int projectId) {
    _recentProjectIds
      ..remove(projectId)
      ..add(projectId);
  }

  void _showPersistenceError() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(Strings.of(context).anErrorOccurred)),
    );
  }

  Future<bool> _ensureResident(ProjectEditorTab tab) async {
    if (_residentProjectIds.contains(tab.projectId)) {
      _markRecentlyUsed(tab.projectId);
      return true;
    }

    if (_residentProjectIds.length >= _maxResidentEditors) {
      final workspace = ref.read(editorWorkspaceProvider);
      final victimId = _recentProjectIds.firstWhere(
        (projectId) => projectId != workspace.activeProjectId,
        orElse: () => _recentProjectIds.first,
      );
      final victim = workspace.tabs.firstWhere(
        (candidate) => candidate.projectId == victimId,
      );
      final saved = await _flushEditor(victim);
      if (!mounted) return false;
      if (!saved) {
        _showPersistenceError();
        return false;
      }

      setState(() {
        _residentProjectIds.remove(victimId);
        _recentProjectIds.remove(victimId);
      });
      await _settleFrame();
      if (!mounted) return false;
    }

    final latest = await ref.read(projectsProvider.notifier).getProject(tab.projectId);
    if (!mounted) return false;
    if (latest == null) {
      _showPersistenceError();
      return false;
    }

    ref.read(editorWorkspaceProvider.notifier).updateProject(latest);
    setState(() {
      _residentProjectIds.add(tab.projectId);
      _markRecentlyUsed(tab.projectId);
    });
    return true;
  }

  Future<void> _activateProject(int projectId) async {
    final workspace = ref.read(editorWorkspaceProvider);
    final tab = workspace.tabs.where((tab) => tab.projectId == projectId).firstOrNull;
    if (tab == null) return;

    if (_residentProjectIds.contains(projectId)) {
      _markRecentlyUsed(projectId);
      ref.read(editorWorkspaceProvider.notifier).activateProject(projectId);
      return;
    }
    if (_isChangingResidency) return;

    _isChangingResidency = true;
    setState(() => _loadingProjectId = projectId);
    try {
      if (await _ensureResident(tab) && mounted) {
        ref.read(editorWorkspaceProvider.notifier).activateProject(projectId);
      }
    } finally {
      _isChangingResidency = false;
      if (mounted) setState(() => _loadingProjectId = null);
    }
  }

  Future<void> _activateRelative(int offset) async {
    final workspace = ref.read(editorWorkspaceProvider);
    if (workspace.tabs.length < 2 || offset == 0) return;
    final currentIndex = workspace.activeIndex < 0 ? 0 : workspace.activeIndex;
    final targetIndex = (currentIndex + offset) % workspace.tabs.length;
    await _activateProject(workspace.tabs[targetIndex].projectId);
  }

  Future<void> _openProject(Project project) async {
    ref.read(analyticsProvider).logEvent(
      name: 'project_opened',
      parameters: {'width': project.width, 'height': project.height},
    );
    var projectToOpen = project;
    if (projectToOpen.id <= 0) {
      projectToOpen = await ref.read(projectsProvider.notifier).addProject(projectToOpen);
      if (!mounted) return;
    }

    final workspace = ref.read(editorWorkspaceProvider);
    final existing = workspace.tabs.where((tab) => tab.projectId == projectToOpen.id).firstOrNull;
    if (existing != null) {
      await _activateProject(projectToOpen.id);
      return;
    }
    if (_isChangingResidency) return;

    _isChangingResidency = true;
    try {
      if (_residentProjectIds.length >= _maxResidentEditors) {
        final victimId = _recentProjectIds.firstWhere(
          (projectId) => projectId != workspace.activeProjectId,
          orElse: () => _recentProjectIds.first,
        );
        final victim = workspace.tabs.firstWhere(
          (tab) => tab.projectId == victimId,
        );
        final saved = await _flushEditor(victim);
        if (!mounted) return;
        if (!saved) {
          _showPersistenceError();
          return;
        }
        setState(() {
          _residentProjectIds.remove(victimId);
          _recentProjectIds.remove(victimId);
        });
        await _settleFrame();
        if (!mounted) return;
      }

      ref.read(editorWorkspaceProvider.notifier).openProject(projectToOpen);
      setState(() {
        _residentProjectIds.add(projectToOpen.id);
        _markRecentlyUsed(projectToOpen.id);
      });
    } finally {
      _isChangingResidency = false;
    }
  }

  Future<void> _closeProject(int projectId) async {
    final workspace = ref.read(editorWorkspaceProvider);
    final tab = workspace.tabs.where((candidate) => candidate.projectId == projectId).firstOrNull;
    if (tab != null && _residentProjectIds.contains(projectId)) {
      final saved = await _flushEditor(tab);
      if (!mounted) return;
      if (!saved) {
        _showPersistenceError();
        return;
      }
    }

    final closesLastTab = workspace.tabs.length == 1;
    ref.read(editorWorkspaceProvider.notifier).closeProject(projectId);
    _residentProjectIds.remove(projectId);
    _recentProjectIds.remove(projectId);
    _tilesetKeys.remove(projectId);

    final nextProjectId = ref.read(editorWorkspaceProvider).activeProjectId;
    if (nextProjectId != null && !_residentProjectIds.contains(nextProjectId)) {
      await _activateProject(nextProjectId);
    }

    if (closesLastTab) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _exitWorkspace();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final workspace = ref.watch(editorWorkspaceProvider);
    final workspaceNotifier = ref.read(editorWorkspaceProvider.notifier);
    final activeIndex = workspace.activeIndex;
    final showTabsBar = activeIndex < 0 || workspace.tabs[activeIndex].project.type == ProjectType.proceduralTileset;

    return PopScope(
        canPop: _allowExit,
        onPopInvokedWithResult: (didPop, result) {
          if (!didPop) _exitWorkspace();
        },
        child: ProjectWorkspaceShortcuts(
          onNextTab: () => _activateRelative(1),
          onPreviousTab: () => _activateRelative(-1),
          onActivateTab: (index) {
            if (index < workspace.tabs.length) {
              _activateProject(workspace.tabs[index].projectId);
            }
          },
          onCloseCurrentTab: () {
            final projectId = workspace.activeProjectId;
            if (projectId != null) _closeProject(projectId);
          },
          child: Scaffold(
            backgroundColor: Theme.of(context).colorScheme.surface,
            body: EditorWorkspaceScope(
              state: workspace,
              loadingProjectId: _loadingProjectId,
              onActivate: _activateProject,
              onClose: _closeProjectTab,
              onReorder: workspaceNotifier.reorderTabs,
              onOpenProject: _showProjectPicker,
              onExit: _exitWorkspace,
              child: Column(
              children: [
                // Pixel editors draw the tabs in their own top bar; the
                // tileset studio still uses this strip.
                if (showTabsBar)
                  ProjectTabsBar(
                    state: workspace,
                    onProjectSelected: _activateProject,
                    onProjectClosed: _closeProjectTab,
                    onProjectReordered: workspaceNotifier.reorderTabs,
                    onOpenProject: _showProjectPicker,
                    onShowProjects: _exitWorkspace,
                    loadingProjectId: _loadingProjectId,
                  ),
                Expanded(
                  child: MediaQuery.removePadding(
                    context: context,
                    removeTop: showTabsBar,
                    child: activeIndex < 0
                        ? const SizedBox.shrink()
                        : IndexedStack(
                            index: activeIndex,
                            children: [
                              for (final tab in workspace.tabs)
                                if (_residentProjectIds.contains(tab.projectId))
                                  if (tab.project.type == ProjectType.proceduralTileset)
                                    TilesetCollectionScreen(
                                      key: _tilesetKeys.putIfAbsent(
                                          tab.projectId, () => GlobalKey<TilesetCollectionScreenState>()),
                                      embedded: true,
                                      projectName: tab.project.name,
                                      initialDocument: tab.project.tilesetData,
                                      onSaveCollection: (doc) => _saveTileset(tab.projectId, doc),
                                      onDirtyChanged: (dirty) => ref
                                          .read(editorWorkspaceProvider.notifier)
                                          .setUnsavedChanges(tab.projectId, dirty),
                                    )
                                  else
                                    PixelCanvasScreen(
                                      // The canvas size is fixed for an open
                                      // editor; a crop reopens it.
                                      key: ValueKey(
                                        'project-editor-${tab.projectId}-${tab.project.width}x${tab.project.height}',
                                      ),
                                      project: tab.project,
                                      isActive: tab.projectId == workspace.activeProjectId,
                                      onOpenProject: _openProject,
                                      openBoneRigExample:
                                          widget.openBoneRigExample && tab.projectId == widget.initialProject.id,
                                    )
                                else
                                  SizedBox.shrink(
                                    key: ValueKey(
                                      'unloaded-project-${tab.projectId}',
                                    ),
                                  ),
                            ],
                          ),
                  ),
                ),
              ],
            ),
            ),
          ),
        ));
  }

  void _closeProjectTab(int projectId) => _closeProject(projectId);
}
