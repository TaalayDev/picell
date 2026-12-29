import 'package:picell/app/theme/atelier.dart';
import '../../providers/providers.dart';
import '../../core/services/analytics_features.dart';
import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../config/constants.dart';
import '../../core.dart';
import '../../data/models/selection_region.dart';
import '../../l10n/strings.dart';
import '../../pixel/pixel_canvas_state.dart';
import '../../pixel/services/pixel_transform_service.dart';
import '../../pixel/providers/editor_selection_provider.dart';
import '../../pixel/providers/pixel_canvas_provider.dart';
import '../../pixel/animation_frame_controller.dart' hide AnimationController;
import '../../pixel/canvas/pixel_viewport_controller.dart';
import '../../pixel/tools.dart';
import '../../data.dart';
import '../../data/models/subscription_model.dart';
import '../../providers/editor_settings_provider.dart';
import '../../providers/editor_workspace_provider.dart';
import '../widgets/dialogs/selection_transform_dialog.dart';
import '../../providers/projects_provider.dart';
import '../../providers/editor_tool_memory_provider.dart';
import '../../providers/pixel_clipboard_provider.dart';
import '../../providers/subscription_provider.dart';
import '../widgets/animated_background.dart';
import '../widgets/dialogs/import_dialog.dart';
import '../widgets/drop_target_overlay.dart';
import '../widgets/painter/pixel_canvas_scene_host.dart';
import '../widgets/painter/tiled_canvas_wrap.dart';
import '../widgets/painter/pixel_viewport_gesture_layer.dart';
import '../widgets/painter/pixel_viewport_transform.dart';
import '../widgets/painter/pixel_rotation_controls.dart';
import '../widgets/pixel_canvas_shortcuts.dart';
import '../widgets/animation_timeline.dart';
import '../../pixel/rig/rig_bake.dart';
import '../../pixel/rig/rig_example.dart';
import 'rig_editor/rig_editor_screen.dart';
import 'subscription_screen.dart';
import '../widgets/effects/effects_panel.dart';
import '../widgets/effects/effect_animation_generator_dialog.dart';
import '../widgets/dialogs/save_image_window.dart';
import '../widgets/dialogs/templates_dialog.dart';
import '../widgets/dialogs/undo_history_dialog.dart';
import '../widgets/selection_options_button.dart';
import '../widgets/tool_bar.dart';
import '../widgets/editor/editor_atoms.dart';
import '../widgets/editor/editor_color_strip.dart';
import '../widgets/editor/editor_inspector.dart';
import '../widgets/editor/editor_mini_preview.dart';
import '../widgets/editor/editor_top_bar.dart';
import '../widgets/editor/editor_action_pill.dart';
import '../widgets/editor/editor_context_strip.dart';
import '../widgets/editor/editor_tool_dock.dart';
import '../widgets/editor/editor_tool_rail.dart';
import '../widgets/pv/pv_layout.dart';
import '../utils/color_swap.dart';
import 'editor/editor_layout.dart';
import '../../pixel/tools/texture_brush_tool.dart';
import 'editor/edit_session.dart';
import '../../pixel/tileset/tileset_project.dart';
import 'tileset_generator/tileset_geometry_picker.dart';
import '../../providers/app_settings_provider.dart';
import '../../providers/trial_provider.dart';
import '../widgets/dialogs/trial_flow.dart';
import 'editor/editor_scaffold.dart';

enum _DroppedImageAction { newLayer, thisLayer, newProject }

class PixelCanvasScreen extends StatefulHookConsumerWidget {
  const PixelCanvasScreen({
    super.key,
    required this.project,
    this.tilemapPixels,
    this.isActive = true,
    this.onOpenProject,
    this.openBoneRigExample = false,
    this.openTimeline = false,
  });

  final Project project;

  /// Opens the rig editor once, with the example skeleton and animations in
  /// place, when the screen first appears.
  final bool openBoneRigExample;
  final bool openTimeline;

  /// Optional pre-rendered pixels from a tilemap editor
  final Uint32List? tilemapPixels;
  final bool isActive;
  final ValueChanged<Project>? onOpenProject;

  @override
  ConsumerState<PixelCanvasScreen> createState() => _PixelCanvasScreenState();
}

class _PixelCanvasScreenState extends ConsumerState<PixelCanvasScreen> with TickerProviderStateMixin {
  late Project project = widget.project;
  late PixelCanvasNotifierProvider provider = pixelCanvasNotifierProvider(project);
  late PixelCanvasNotifier notifier = ref.read(provider.notifier);

  final _shortcutsFocusNode = FocusNode();
  final _toolbarOnboardingNode = FocusNode(debugLabel: 'editor_toolbar');
  final _toolsOnboardingNode = FocusNode(debugLabel: 'editor_tools');
  final _canvasOnboardingNode = FocusNode(debugLabel: 'editor_canvas');
  final _timelineOnboardingNode = FocusNode(debugLabel: 'editor_timeline');
  bool _showUI = true;
  bool _tilemapPixelsApplied = false;
  List<int> _selectedLayerIndices = const [];

  @override
  void initState() {
    super.initState();
    _shortcutsFocusNode.canRequestFocus = widget.isActive;
    _container = ProviderScope.containerOf(context, listen: false);
    if (widget.isActive) WidgetsBinding.instance.addPostFrameCallback((_) => _publishProjectKey());
    if (widget.openBoneRigExample && kEnableRigEditor) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _openRigEditor(
          context,
          notifier,
          ref.read(provider),
          ref.read(subscriptionStateProvider),
          example: true,
        );
      });
    }
    // Apply tilemap pixels after the first frame if provided
    if (widget.tilemapPixels != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!_tilemapPixelsApplied && widget.tilemapPixels != null) {
          notifier.setLayerPixels(widget.tilemapPixels!);
          _tilemapPixelsApplied = true;
        }
      });
    }
  }

  @override
  void didUpdateWidget(covariant PixelCanvasScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isActive == widget.isActive) return;

    _shortcutsFocusNode.canRequestFocus = widget.isActive;
    if (!widget.isActive) {
      _shortcutsFocusNode.unfocus();
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _publishProjectKey());

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _shortcutsFocusNode.canRequestFocus) {
        _shortcutsFocusNode.requestFocus();
      }
    });
  }

  void handleExport(BuildContext context, PixelCanvasNotifier notifier, PixelCanvasState state) async {
    _shortcutsFocusNode.canRequestFocus = false;
    _shortcutsFocusNode.unfocus();

    try {
      await showSaveImageWindow(
        context,
        state: state,
        subscription: ref.read(subscriptionStateProvider),
        onSpriteSheetSaved: _requestReviewAfterExport,
        onSave: (options) async {
          final format = options['format'] as String;
          final transparent = options['transparent'] as bool;
          final width = options['exportWidth'] as double;
          final height = options['exportHeight'] as double;

          final gauge = context.atelier
              ? OverlayEntry(builder: (_) => const IgnorePointer(child: Center(child: WorkshopLoader())))
              : null;
          if (gauge != null) Overlay.of(context).insert(gauge);
          var saved = false;
          try {
            switch (format) {
              case 'png':
                saved = await notifier.exportImage(context,
                    background: !transparent, exportWidth: width, exportHeight: height);
                break;

              case 'gif':
                saved = await notifier.exportAnimation(context,
                    background: !transparent, exportWidth: width, exportHeight: height);
                break;

              case 'sprite-sheet':
                final spriteOptions = options['spriteSheetOptions'] as Map<String, dynamic>;
                saved = await notifier.exportSpriteSheet(
                  context,
                  columns: spriteOptions['columns'] as int,
                  spacing: spriteOptions['spacing'] as int,
                  includeAllFrames: spriteOptions['includeAllFrames'] as bool,
                  withBackground: !transparent,
                  exportWidth: width,
                  exportHeight: height,
                );
                break;
            }
          } finally {
            gauge?.remove();
            gauge?.dispose();
          }
          if (saved) await _requestReviewAfterExport();
        },
      );
    } finally {
      if (mounted) {
        _shortcutsFocusNode.canRequestFocus = true;
        _shortcutsFocusNode.requestFocus();
      }
    }
  }

  /// A finished export is the moment the app has proven useful, so it is the
  /// only place that asks for a store rating.
  Future<void> _requestReviewAfterExport() async {
    if (!mounted) return; // the editor may close while an export runs
    final reviewService = ref.read(inAppReviewProvider);
    if (!await reviewService.shouldRequestReview()) return;
    // Let the "saved" notification show first.
    await Future<void>.delayed(const Duration(seconds: 1));
    if (mounted) await reviewService.requestReview();
  }

  void _toggleUI() {
    setState(() {
      _showUI = !_showUI;
    });
  }

  void _setZoomFit(PixelViewportController viewport) => viewport.fit();

  void _setZoom100(PixelViewportController viewport) => viewport.actualSize();

  Future<ImportDialogResult?> showImportDialog(BuildContext context) {
    return ImportDialog.show(context);
  }

  Future<void> _handleDroppedImage(DroppedFileResult result, PixelCanvasNotifier notifier) async {
    final image = result.image;
    if (image == null) return;

    final strings = Strings.of(context);
    final action = await showDialog<_DroppedImageAction>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(strings.dropImageTitle),
        content: Text(strings.dropImageMessage(result.fileName)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(strings.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, _DroppedImageAction.thisLayer),
            child: Text(strings.dropImageThisLayer),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, _DroppedImageAction.newLayer),
            child: Text(strings.dropImageNewLayer),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, _DroppedImageAction.newProject),
            child: Text(strings.dropImageNewProject),
          ),
        ],
      ),
    );
    if (action == null || !mounted) return;

    final dropHandler = DropHandlerService();
    final layerName = result.fileName.replaceAll(RegExp(r'\.[^.]+$'), '');

    switch (action) {
      case _DroppedImageAction.newProject:
        widget.onOpenProject?.call(dropHandler.imageToProject(image, result.fileName));
        return;
      case _DroppedImageAction.newLayer:
        final layer = dropHandler.imageToLayer(image, project.width, project.height, layerName: layerName);
        notifier.addLayerWithPixels(layer);
      case _DroppedImageAction.thisLayer:
        final layer = dropHandler.imageToLayer(image, project.width, project.height, layerName: layerName);
        notifier.importPixelsToCurrentLayer(layer.pixels);
    }

    AppNotification.info(
      context,
      strings.importedFileAsNewLayer(result.fileName),
      duration: const Duration(seconds: 2),
    );
  }

  void _handleDroppedAseprite(BuildContext context, DroppedFileResult result) {
    if (result.project == null) return;

    // Show dialog asking what to do with the Aseprite file
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(Strings.of(context).importAsepriteFile),
        content: Text(Strings.of(context).howImportAsepriteFile(result.fileName)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(Strings.of(context).cancel),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              // Import first frame as layer
              if (result.project!.frames.isNotEmpty && result.project!.frames.first.layers.isNotEmpty) {
                final importedLayer = result.project!.frames.first.layers.first;
                notifier.addLayerWithPixels(importedLayer);
                AppNotification.info(
                  context,
                  Strings.of(context).importedFirstLayerFromFile(result.fileName),
                );
              }
            },
            child: Text(Strings.of(context).importAsLayer),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              widget.onOpenProject?.call(result.project!);
            },
            child: Text(Strings.of(context).openAsProject),
          ),
        ],
      ),
    );
  }

  late final ProviderContainer _container;

  /// Tells project-bound trials which project is being edited.
  void _publishProjectKey() {
    if (!mounted) return;
    _container.read(currentProjectKeyProvider.notifier).state = widget.project.projectKey;
  }

  void _clearProjectKey() {
    // Providers must not change while the tree is being torn down.
    Future.microtask(() {
      try {
        final current = _container.read(currentProjectKeyProvider.notifier);
        if (current.state == widget.project.projectKey) current.state = null;
      } on StateError {
        // The whole ProviderScope went away with the editor; nothing to clear.
      }
    });
  }

  @override
  void dispose() {
    _clearProjectKey();
    _shortcutsFocusNode.dispose();
    _toolbarOnboardingNode.dispose();
    _toolsOnboardingNode.dispose();
    _canvasOnboardingNode.dispose();
    _timelineOnboardingNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentTool = useState(PixelTool.pencil);
    useEffect(() {
      void rememberTool() => ref.read(editorToolMemoryProvider.notifier).rememberTool(currentTool.value);
      currentTool.addListener(rememberTool);
      return () => currentTool.removeListener(rememberTool);
    }, [currentTool]);
    final currentModifier = useState(PixelModifier.none);
    final width = project.width;
    final height = project.height;

    final state = ref.watch(provider);
    final editorSelection = ref.watch(editorSelectionProvider(project.id));

    useEffect(() {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        notifier.currentTool = currentTool.value;
      });
      return null;
    }, [currentTool.value]);

    final viewportController = useMemoized(PixelViewportController.new);
    useEffect(() {
      return viewportController.dispose;
    }, [viewportController]);
    final brushSize = useState(1);
    final sprayIntensity = useState(5);
    final selectionMode = useState(SelectionMode.replace);

    final isPlaying = useState(false);
    final showPrevFrames = useState(false);
    final timelineExpanded = useState(LocalStorage.instance.getBool(StorageKey.editorTimelineExpanded.name) ?? true);
    final timelineSheetOpen = useState(widget.openTimeline);
    // Phone and compact: the inspector sheet's tab, or null while it is closed.
    final inspectorTab = useState<EditorInspectorTab?>(null);
    final tileModeEnabled = useState(false);
    final onionSkinOpacity = useState(0.5);

    final subscription = ref.watch(subscriptionStateProvider);
    final editorSettings = ref.watch(editorSettingsNotifierProvider);
    final pingPongForward = useRef(true);

    // In-place canvas animation playback respecting frame durations and loop mode.
    useEffect(() {
      final frames = state.currentFrames;
      if (!isPlaying.value || frames.length <= 1) return null;
      final durationMs = state.currentFrame.duration.clamp(30, 2000);
      final timer = Timer(Duration(milliseconds: durationMs), () {
        if (!mounted || !isPlaying.value) return;
        final current = state.currentFrameIndex;
        final count = frames.length;
        int nextIndex;
        switch (editorSettings.playbackLoopMode) {
          case PlaybackLoopMode.forward:
            nextIndex = (current + 1) % count;
            break;
          case PlaybackLoopMode.reverse:
            nextIndex = (current - 1 + count) % count;
            break;
          case PlaybackLoopMode.pingPong:
            if (pingPongForward.value) {
              if (current + 1 >= count) {
                pingPongForward.value = false;
                nextIndex = math.max(0, current - 1);
              } else {
                nextIndex = current + 1;
              }
            } else {
              if (current - 1 < 0) {
                pingPongForward.value = true;
                nextIndex = math.min(count - 1, current + 1);
              } else {
                nextIndex = current - 1;
              }
            }
            break;
        }
        notifier.selectFrame(frames[nextIndex].id);
      });
      return timer.cancel;
    }, [isPlaying.value, state.currentFrameIndex, state.currentFrames.length, editorSettings.playbackLoopMode]);
    final hasSelection = state.selectionState != null;
    final clipboard = ref.watch(pixelClipboardProvider);
    final clipboardNotifier = ref.read(pixelClipboardProvider.notifier);

    final safePadding = MediaQuery.paddingOf(context);

    // Shared clipboard handlers — used by both the toolbar buttons and the
    // keyboard shortcuts (Ctrl+C/X/V).
    void copySelectionToClipboard() {
      final region = state.selectionState?.region;
      final pixels = notifier.copySelectionPixels();
      if (region != null && pixels != null) {
        clipboardNotifier.store(PixelClipboardData(
          pixels: pixels,
          width: width,
          height: height,
          region: region,
        ));
        return;
      }

      final indices = _selectedLayerIndices.isEmpty ? [state.currentLayerIndex] : _selectedLayerIndices;
      final layers = notifier.copyLayers(indices);
      if (layers.isEmpty) return;
      clipboardNotifier.store(LayerClipboardData(
        layers: layers,
        width: width,
        height: height,
      ));
    }

    void cutSelectionToClipboard() {
      final region = state.selectionState?.region;
      final pixels = notifier.cutSelectionPixels();
      if (region != null && pixels != null) {
        clipboardNotifier.store(PixelClipboardData(
          pixels: pixels,
          width: width,
          height: height,
          region: region,
        ));
        return;
      }

      final indices = _selectedLayerIndices.isEmpty ? [state.currentLayerIndex] : _selectedLayerIndices;
      final layers = notifier.copyLayers(indices);
      if (layers.isEmpty) return;
      clipboardNotifier.store(LayerClipboardData(
        layers: layers,
        width: width,
        height: height,
      ));
      notifier.removeLayers(indices);
    }

    // The selected area as the frame shows it, every visible layer merged.
    void copyMergedToClipboard() {
      final region = state.selectionState?.region;
      final pixels = notifier.copyMergedSelectionPixels();
      if (region == null || pixels == null) return;
      clipboardNotifier.store(PixelClipboardData(
        pixels: pixels,
        width: width,
        height: height,
        region: region,
      ));
    }

    // [inPlace] keeps the copied coordinates when the clipboard came from a
    // canvas of another size (a plain paste centers it).
    Future<void> pasteFromClipboard({bool inPlace = false}) async {
      final clip = clipboardNotifier.take();
      if (clip == null) return;
      final pasteErrorMessage = Strings.of(context).anErrorOccurred;

      try {
        switch (clip) {
          case PixelClipboardData():
            await notifier.pastePixels(
              clip.pixels,
              clip.region,
              sourceWidth: clip.width,
              sourceHeight: clip.height,
              inPlace: inPlace,
            );
          case LayerClipboardData():
            await notifier.pasteLayers(
              clip.layers,
              sourceWidth: clip.width,
              sourceHeight: clip.height,
            );
        }
      } catch (_) {
        clipboardNotifier.restoreIfEmpty(clip);
        if (mounted) {
          AppNotification.error(
            this.context,
            pasteErrorMessage,
          );
        }
      }
    }

    // Typed position, size, rotation and flips. Flips go first: they end the
    // transform session, which the move/resize and rotation then share.
    Future<void> openTransformDialog() async {
      final selection = state.selectionState;
      if (selection == null) return;
      final request = await showSelectionTransformDialog(context, bounds: selection.region.bounds);
      if (request == null || !mounted) return;
      if (request.flipHorizontal) notifier.flipSelection(horizontal: true);
      if (request.flipVertical) notifier.flipSelection(horizontal: false);
      final bounds = request.bounds;
      if (bounds != null) notifier.setSelectionBounds(bounds);
      if (request.angleDegrees != 0) notifier.rotateSelectionBy(request.angleDegrees * math.pi / 180);
    }

    void fillSelection() {
      if (state.selectionState != null) notifier.fillSelection(state.currentColor);
    }

    void outlineSelection() {
      if (state.selectionState != null) notifier.strokeSelection(state.currentColor);
    }

    // Cropping resizes the canvas, which an open editor can't do: the cropped
    // project is saved and the workspace reopens the editor with it.
    Future<void> cropToSelection() async {
      if (!notifier.canCropToSelection) return;
      final bounds = state.selectionState!.region.bounds;
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Crop canvas to selection?'),
          content: Text(
            'Every frame and layer is cropped to '
            '${bounds.width.ceil()}×${bounds.height.ceil()} px. '
            'This clears the undo history and can\'t be undone.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(Strings.of(context).cancel),
            ),
            TextButton(
              key: const ValueKey('confirm-crop-canvas'),
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Crop'),
            ),
          ],
        ),
      );
      if (confirmed != true || !mounted) return;
      final cropped = await notifier.cropCanvasToSelection();
      if (cropped != null && mounted) {
        ref.read(editorWorkspaceProvider.notifier).updateProject(cropped);
      }
    }

    Future<void> importImage() async {
      final result = await showImportDialog(context);
      if (!context.mounted || result == null) return;
      notifier.importImage(context, isBackground: result.isBackground, options: result.conversionOptions);
    }

    void showHistory() {
      UndoHistorySheet.show(context, notifier: notifier, onUndo: notifier.undo, onRedo: notifier.redo);
    }

    void toggleGrid() {
      ref.read(editorSettingsNotifierProvider.notifier).setShowPixelGrid(!editorSettings.showPixelGrid);
    }

    final hasUnsavedChanges = ref.watch(editorWorkspaceProvider.select((workspace) {
      for (final tab in workspace.tabs) {
        if (tab.projectId == project.id) return tab.hasUnsavedChanges;
      }
      return false;
    }));
    void onLayerSelectionChanged(List<int> indices) {
      _selectedLayerIndices = indices;
      notifier.selectedLayerIndices = indices;
    }

    final inspectorData = EditorInspectorData(
      width: width,
      height: height,
      state: state,
      notifier: notifier,
      isEyedropperSelected: currentTool.value == PixelTool.eyedropper,
      onSelectEyedropper: () => currentTool.value = PixelTool.eyedropper,
      onLayerSelectionChanged: onLayerSelectionChanged,
    );

    // Wide: 36 bar, 136 expanded, remembered across launches. Stacked: a 164
    // sheet opened from the dock, in place of the color strip.
    final rigBadge = subscription.isPro
        ? null
        : ref.watch(appSettingsProvider.select((s) => s.trialsEnabled)) && !ref.watch(trialsProvider).rigTrialUsed
            ? Strings.of(context).editorTrialBadge
            : Strings.of(context).editorProBadge;
    Widget buildTimeline({required bool sheet}) {
      return AnimationTimeline(
      width: width,
      height: height,
      respectBottomSafeArea: !sheet,
      headerHeight: sheet ? 40 : 36,
      bodyHeight: sheet ? 124 : 100,
      onionSkinEnabled: showPrevFrames.value,
      onToggleOnionSkin: () => showPrevFrames.value = !showPrevFrames.value,
      rigBadge: rigBadge,
      // itemsHeight: 80,
      onSelectFrame: notifier.selectFrame,
      selectedFrameIds: editorSelection.resolveFrames(state),
      onSelectFrames: notifier.selectFrames,
      onSelectAllFrames: notifier.selectAllFrames,
      onInteract: () => notifier.setSelectionTarget(EditorSelectionTarget.frames),
      onRenameFrame: notifier.renameFrame,
      onReverseFrames: notifier.reverseFrames,
      onMoveFramesToState: (ids, stateId, copy) => notifier.moveFramesToState(ids, stateId, copy: copy),
      onAddFrame: () {
        notifier.addFrame('Frame ${state.currentFrames.length + 1}');
      },
      copyFrame: notifier.duplicateFramesByIds,
      onDeleteFrame: notifier.removeFramesByIds,
      onDurationChanged: notifier.updateFramesDurationByIds,
      onFrameReordered: notifier.reorderFramesByIds,
      onPlayPause: () {
        if (state.currentFrames.length <= 1) {
          isPlaying.value = false;
          return;
        }
        isPlaying.value = !isPlaying.value;
      },
      onStop: () {
        isPlaying.value = false;
        if (state.currentFrames.isNotEmpty) {
          notifier.selectFrame(state.currentFrames.first.id);
        }
      },
      onNextFrame: () {
        notifier.nextFrame();
      },
      onPreviousFrame: () {
        notifier.prevFrame();
      },
      frames: state.frames,
      states: state.animationStates,
      selectedStateId: state.currentAnimationState.id,
      selectedFrameId: state.currentFrame.id,
      isPlaying: isPlaying.value,
      settings: const AnimationSettings(),
      onSettingsChanged: (settings) {},
      onOpenRig: kEnableRigEditor ? () => _openRigEditor(context, notifier, state, subscription) : null,
      rigLocked: !subscription.isPro,
      // The phone sheet is always expanded; its chevron closes the sheet.
      isExpanded: sheet || timelineExpanded.value,
      onExpandChanged: () {
        if (sheet) {
          timelineSheetOpen.value = false;
        } else {
          timelineExpanded.value = !timelineExpanded.value;
          LocalStorage.instance.setBool(StorageKey.editorTimelineExpanded.name, timelineExpanded.value);
        }
      },
      onAddState: (name) {
        notifier.addAnimationState(name, 24);
      },
      onDeleteState: notifier.removeAnimationState,
      onRenameState: (id, name) {},
      onSelectedStateChanged: notifier.selectAnimationState,
      onDuplicateState: (id) {},
      onCopyState: (id) {
        notifier.copyAnimationState(id);
      },
    );
    }

    final session = EditSession.resolve(
      tool: currentTool.value,
      hasSelection: hasSelection,
      hasTransformSession: notifier.hasTransformSession,
    );
    final sessionOpen = session != null;

    /// The full selection menu: in the Action Pill, or on its own as a paste
    /// button when nothing is selected but the clipboard has pixels.
    Widget selectionMenu({required bool floating}) => SelectionOptionsButton(
          key: ValueKey(floating ? 'editor-paste-floating' : 'editor-pill-selection-menu'),
          hasSelection: hasSelection,
          isFloating: floating,
          onClearSelection: () => notifier.clearSelection(),
          onDelete: () => notifier.clearSelectionArea(),
          onCutToNewLayer: () => notifier.cutToNewLayer(),
          onCopyToNewLayer: () => notifier.copyToNewLayer(),
          onCopy: copySelectionToClipboard,
          onCut: cutSelectionToClipboard,
          onPaste: clipboard != null ? pasteFromClipboard : null,
          onInvert: () => notifier.invertSelection(),
          onGrow: () => notifier.growSelection(),
          onShrink: () => notifier.shrinkSelection(),
          onRotate90: () => notifier.transformSelection(PixelTransform.rotate90Clockwise),
          onRotate180: () => notifier.transformSelection(PixelTransform.rotate180),
          onFlipHorizontal: () => notifier.flipSelection(horizontal: true),
          onFlipVertical: () => notifier.flipSelection(horizontal: false),
          onFill: fillSelection,
          onOpenTransform: openTransformDialog,
          onOutline: outlineSelection,
          onCropToSelection: notifier.canCropToSelection ? cropToSelection : null,
          onCopyMerged: copyMergedToClipboard,
          onPasteInPlace: clipboard != null ? () => pasteFromClipboard(inPlace: true) : null,
        );

    Widget? buildActionPill() {
      final strings = Strings.of(context);
      final bounds = state.selectionState?.region.bounds;
      final selectionStatus =
          bounds == null ? strings.selection : '${strings.selection} ${bounds.width.round()}×${bounds.height.round()}';
      EditorQuickAction quick(String key, IconData icon, String label, VoidCallback? onPressed) =>
          (key: ValueKey('editor-pill-$key'), icon: icon, label: label, onPressed: onPressed);
      final flipH = quick('flip-h', Icons.flip_rounded, strings.flipHorizontal, () => notifier.flipSelection(horizontal: true));
      final rotate = quick('rotate', Icons.rotate_90_degrees_cw_outlined, strings.rotate90,
          () => notifier.transformSelection(PixelTransform.rotate90Clockwise));

      return switch (session) {
        null => null,
        SelectionSession() => EditorActionPill(
            status: selectionStatus,
            cancelLabel: strings.deselect,
            onCancel: notifier.clearSelection,
            applyLabel: strings.done,
            onApply: notifier.clearSelection,
            quickActions: [
              flipH,
              rotate,
              quick('fill', Icons.format_color_fill_rounded, strings.fill, fillSelection),
              quick('outline', Icons.border_outer_rounded, strings.editorOutline, outlineSelection),
              quick('copy-layer', Icons.library_add_outlined, strings.copyToNewLayer, notifier.copyToNewLayer),
            ],
            trailing: selectionMenu(floating: false),
          ),
        TransformSession() => EditorActionPill(
            status: selectionStatus,
            cancelLabel: strings.cancel,
            onCancel: notifier.cancelTransformSession,
            applyLabel: strings.apply,
            onApply: notifier.commitTransformSession,
            quickActions: [
              flipH,
              quick('flip-v', Icons.flip_rounded, strings.flipVertical, () => notifier.flipSelection(horizontal: false)),
              rotate,
            ],
          ),
        PenPathSession() => EditorActionPill(
            status: strings.editorPenPath,
            cancelLabel: strings.cancel,
            onCancel: () => notifier.pushEvent(const CancelPenPathEvent()),
            applyLabel: strings.done,
            onApply: () => notifier.pushEvent(const ClosePenPathEvent()),
          ),
        GradientSession() => EditorActionPill(
            status: strings.gradient,
            cancelLabel: strings.cancel,
            onCancel: () => notifier.pushEvent(const CancelGradientEvent()),
            applyLabel: strings.apply,
            onApply: () => notifier.pushEvent(const CommitGradientEvent()),
          ),
      };
    }

    Future<void> createTileset() async {

      final geometry = await showTilesetGeometryDialog(context);
      if (geometry == null || !context.mounted) return;
      try {
        final tileset = await ref.read(projectsProvider.notifier).addProject(
          newTilesetProject(name: 'New Tileset', geometry: geometry, now: DateTime.now()),
          source: 'tileset',
        );
        if (mounted) widget.onOpenProject?.call(tileset);
      } catch (error) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Could not create tileset: $error')),
          );
        }
      }
    }

    void openTemplates() {
      TemplatesDialog.show(context, (template) {
        notifier.addTemplate(template);
      });
    }

    void applyTexture(TexturePattern texture, BlendMode blendMode, bool isFill) {
      currentTool.value = isFill ? PixelTool.textureFill : PixelTool.textureBrush;
      notifier.pushEvent(TextureBrushPatternEvent(texture, blendMode: blendMode, isFill: isFill));
    }

    void selectModifier(PixelModifier modifier) {
      currentModifier.value = modifier;
      notifier.setCurrentModifier(modifier);
    }

    return PixelCanvasShortcutsWrapper(
      enabled: widget.isActive,
      shortcutsFocusNode: _shortcutsFocusNode,
      currentTool: currentTool,
      brushSize: brushSize,
      viewportController: viewportController,
      state: state,
      notifier: notifier,
      handleExport: handleExport,
      setZoomFit: _setZoomFit,
      setZoom100: _setZoom100,
      showImportDialog: showImportDialog,
      showColorPicker: showColorPicker,
      toggleUI: _toggleUI,
      onCopySelection: copySelectionToClipboard,
      onCutSelection: cutSelectionToClipboard,
      onPasteSelection: pasteFromClipboard,
      onCopyMerged: copyMergedToClipboard,
      onPasteInPlace: () => pasteFromClipboard(inPlace: true),
      onFillSelection: fillSelection,
      onOpenTransform: openTransformDialog,
      onToggleTileMode: () => tileModeEnabled.value = !tileModeEnabled.value,
      onToggleGrid: () {
        ref.read(editorSettingsNotifierProvider.notifier).setShowPixelGrid(!editorSettings.showPixelGrid);
      },
      onToggleOnionSkin: () => showPrevFrames.value = !showPrevFrames.value,
      child: Scaffold(
        backgroundColor: Theme.of(context).colorScheme.surface,
        body: AnimatedBackground(
          enableAnimation: false,
          child: EditorScaffold(
            focusMode: !_showUI,
            leftHanded: editorSettings.leftHandedMode,
            onExitFocus: _toggleUI,
            builder: (context, editorClass) => EditorSlots(
                topBar: ValueListenableBuilder<double>(
                  valueListenable: viewportController.zoomReadout,
                  builder: (context, zoom, _) => EditorTopBar(
                    editorClass: editorClass,
                    zoom: zoom,
                    projectId: project.id,
                    title: project.name,
                    sizeLabel: '${project.width}×${project.height}',
                    hasUnsavedChanges: hasUnsavedChanges,
                    sessionOpen: sessionOpen,
                    onUndo: state.canUndo ? notifier.undo : null,
                    onRedo: state.canRedo ? notifier.redo : null,
                    onShowHistory: showHistory,
                    onExport: () => handleExport(context, notifier, state),
                    viewToggles: [
                      (
                        key: const ValueKey('editor-top-grid'),
                        icon: Icons.grid_on_rounded,
                        label: Strings.of(context).showGrid,
                        shortcut: null,
                        active: editorSettings.showPixelGrid,
                        onToggle: toggleGrid,
                      ),
                      (
                        key: const ValueKey('editor-top-tile-mode'),
                        icon: Icons.grid_view_rounded,
                        label: Strings.of(context).tileModeTooltip,
                        shortcut: 'Shift + T',
                        active: tileModeEnabled.value,
                        onToggle: () => tileModeEnabled.value = !tileModeEnabled.value,
                      ),
                      (
                        key: const ValueKey('editor-top-onion-skin'),
                        icon: Icons.animation_rounded,
                        label: Strings.of(context).onionSkinTooltip,
                        shortcut: 'Shift + O',
                        active: showPrevFrames.value,
                        onToggle: () => showPrevFrames.value = !showPrevFrames.value,
                      ),
                      (
                        key: const ValueKey('editor-top-focus'),
                        icon: Icons.fullscreen_rounded,
                        label: Strings.of(context).editorFocusMode,
                        shortcut: 'Tab',
                        active: false,
                        onToggle: _toggleUI,
                      ),
                    ],
                    moreMenu: EditorMoreMenu(
                      includeHistory: editorClass.isStacked,
                      includeViewToggles: editorClass.isStacked,
                      // Wide windows have a top-bar button for it.
                      onFocusMode: editorClass.isStacked ? _toggleUI : null,
                      onImport: importImage,
                      onSaveProject: () => notifier.exportJson(context),
                      onExportAsImage: () => handleExport(context, notifier, state),
                      onShare: () => notifier.share(context),
                      onShowHistory: showHistory,
                      tileModeEnabled: tileModeEnabled.value,
                      onToggleTileMode: () => tileModeEnabled.value = !tileModeEnabled.value,
                      showPrevFrames: showPrevFrames.value,
                      onToggleOnionSkin: () => showPrevFrames.value = !showPrevFrames.value,
                      onionSkinOpacity: onionSkinOpacity.value,
                      onionSkinOpacityChanged: (v) => onionSkinOpacity.value = v,
                      onZoomIn: viewportController.zoomIn,
                      onZoomOut: viewportController.zoomOut,
                      onZoomFit: () => _setZoomFit(viewportController),
                      onZoom100: () => _setZoom100(viewportController),
                      child: (context, open) => EditorIconButton(
                        key: const ValueKey('editor-top-more'),
                        icon: Icons.more_horiz_rounded,
                        label: Strings.of(context).editorMore,
                        onPressed: open,
                        tileSize: 36,
                      ),
                    ),
                  ),
                ),
                optionsBar: !editorClass.isWide ? null : ToolBar(
                  project: project,
                  currentTool: currentTool,
                  brushSize: brushSize,
                  sprayIntensity: sprayIntensity,
                  selectionMode: selectionMode,
                  subscription: subscription,
                  onSelectTool: (tool) => currentTool.value = tool,
                  // Wide windows have undo and redo in the top bar.
                  showUndoRedo: editorClass.isStacked,
                  showViewIndicators: editorClass.isStacked,
                  onUndo: state.canUndo ? notifier.undo : null,
                  onRedo: state.canRedo ? notifier.redo : null,
                  currentColor: state.currentColor,
                  showPrevFrames: showPrevFrames.value,
                  onColorPicker: () {
                    showColorPicker(context, notifier);
                  },
                  currentModifier: currentModifier,
                  onSelectModifier: selectModifier,
                  onEffects: () => handleEffects(context, notifier, state.selectionState?.region),
                  tileModeEnabled: tileModeEnabled.value,
                  canPaste: clipboard != null,
                  onCopySelection: copySelectionToClipboard,
                  onCutSelection: cutSelectionToClipboard,
                  onPasteSelection: pasteFromClipboard,
                  onCopyMerged: copyMergedToClipboard,
                  onPasteInPlace: clipboard != null ? () => pasteFromClipboard(inPlace: true) : null,
                  onFillSelection: fillSelection,
                  onOutlineSelection: outlineSelection,
                  onCropToSelection: notifier.canCropToSelection ? cropToSelection : null,
                  onOpenTransform: openTransformDialog,
                  onTilesetGenerator: widget.onOpenProject == null ? null : createTileset,
                  onTemplates: openTemplates,
                  currentLayerHasEffects: notifier.getCurrentLayer().effects.isNotEmpty,
                ),
                toolRail: EditorToolRail(
                  currentTool: currentTool,
                  onSelectTool: (tool) => currentTool.value = tool,
                  onTextureSelected: applyTexture,
                  proUnlocked: subscription.isPro,
                  primaryColor: state.currentColor,
                  secondaryColor: editorSettings.secondaryColor,
                  onPickColor: () => showColorPicker(context, notifier),
                  onSwapColors: () => swapPrimarySecondaryColors(ref, notifier),
                ),
                stage: Listener(
                          onPointerDown: (_) {
                            if (!viewportController.handActive && widget.isActive) {
                              _shortcutsFocusNode.requestFocus();
                              notifier.setSelectionTarget(EditorSelectionTarget.canvas);
                            }
                          },
                          child: ClipRect(
                            child: CanvasDropTarget(
                              enabled: widget.isActive,
                              onImageDropped: (result) => _handleDroppedImage(result, notifier),
                              onAsepriteDropped: (result) => _handleDroppedAseprite(context, result),
                              child: Stack(
                                clipBehavior: Clip.hardEdge,
                                children: [
                                  Positioned.fill(
                                    child: ValueListenableBuilder<MouseCursor?>(
                                      valueListenable: viewportController.handCursor,
                                      builder: (_, cursor, child) => MouseRegion(
                                        cursor: cursor ?? MouseCursor.defer,
                                        child: child,
                                      ),
                                      child: PixelViewportGestureLayer(
                                        controller: viewportController,
                                        onTwoFingerTap: editorSettings.twoFingerUndoEnabled ? notifier.undo : null,
                                        scrollWheelMode: editorSettings.scrollWheelMode,
                                        invertScrollZoom: editorSettings.invertScrollZoom,
                                        zoomSensitivity: editorSettings.zoomSensitivity,
                                        minScale: editorSettings.minZoom,
                                        maxScale: editorSettings.maxZoom,
                                        child: LayoutBuilder(
                                          builder: (context, constraints) {
                                            final viewportWidth = constraints.maxWidth;
                                            final viewportHeight = constraints.maxHeight;

                                            final aspect = (width * editorSettings.pixelAspectRatio.factor) / height;
                                            double canvasWidth = viewportWidth;
                                            double canvasHeight = canvasWidth / aspect;

                                            if (canvasHeight > viewportHeight) {
                                              canvasHeight = viewportHeight;
                                              canvasWidth = canvasHeight * aspect;
                                            }

                                            viewportController.layout(
                                              stage: constraints.biggest,
                                              canvas: Size(canvasWidth, canvasHeight),
                                              rows: height,
                                              devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
                                              padding: 8,
                                            );

                                            return Center(
                                              child: OverflowBox(
                                                minWidth: 0,
                                                minHeight: 0,
                                                maxWidth: double.infinity,
                                                maxHeight: double.infinity,
                                                alignment: Alignment.center,
                                                child: PixelViewportTransform(
                                                  controller: viewportController,
                                                  child: TiledCanvasWrap(
                                                    enabled: tileModeEnabled.value,
                                                    layers: state.currentFrame.layers,
                                                    width: width,
                                                    height: height,
                                                    canvasWidth: canvasWidth,
                                                    canvasHeight: canvasHeight,
                                                    child: SizedBox(
                                                      width: canvasWidth,
                                                      height: canvasHeight,
                                                      child: Padding(
                                                        padding: const EdgeInsets.all(8.0),
                                                        child: PixelCanvasSceneHost(
                                                          project: project,
                                                          state: state,
                                                          notifier: notifier,
                                                          viewportController: viewportController,
                                                          currentTool: currentTool.value,
                                                          modifier: currentModifier.value,
                                                          currentColor: state.currentColor,
                                                          brushSize: brushSize.value,
                                                          sprayIntensity: sprayIntensity.value,
                                                          mirrorAxis: editorSettings.mirrorAxis,
                                                          eventStream: notifier.eventStream,
                                                          editorSettings: editorSettings,
                                                          enableMultiTouchViewportNavigation: false,
                                                          showPrevFrames: showPrevFrames.value,
                                                          selectionMode: selectionMode.value,
                                                          onionSkinOpacity: onionSkinOpacity.value,
                                                          onToolAutoSwitch: (tool) {
                                                            currentTool.value = tool;
                                                          },
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            );
                                          },
                                        ),
                                      ),
                                    ),
                                  ),
                                  if (_showUI)
                                    Positioned(
                                      top: PvSpace.sm,
                                      left: PvSpace.sm,
                                      child: PixelRotationControls(controller: viewportController),
                                    ),
                                  if (editorSettings.showMiniPreview)
                                    Positioned(
                                      top: PvSpace.sm,
                                      right: PvSpace.sm,
                                      child: EditorMiniPreview(
                                        frames: state.currentFrames,
                                        activeFrameIndex: state.currentFrameIndex,
                                        width: width,
                                        height: height,
                                        onClose: () => ref
                                            .read(editorSettingsNotifierProvider.notifier)
                                            .setShowMiniPreview(false),
                                      ),
                                    ),
                                  // Bottom of the stage: the Action Pill while a session is
                                  // open, else (stacked only) the contextual strip. A gradient
                                  // keeps the strip under the pill for its options.
                                  Positioned(
                                    left: PvSpace.md + safePadding.left,
                                    right: PvSpace.md + safePadding.right,
                                    bottom: editorClass.isWide ? PvSpace.lg : EditorMetrics.floatingPillGap,
                                    child: Center(
                                      child: AnimatedSwitcher(
                                        // A plain cross-fade, kept under reduced motion.
                                        duration: const Duration(milliseconds: 180),
                                        switchInCurve: Curves.easeOut,
                                        switchOutCurve: Curves.easeOut,
                                        child: KeyedSubtree(
                                          key: ValueKey('stage-bottom-${session.runtimeType}'),
                                          child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              if (buildActionPill() case final pill?) pill,
                                              if (_showUI &&
                                                  editorClass.isStacked &&
                                                  (session == null || session is GradientSession)) ...[
                                                if (session != null) const SizedBox(height: PvSpace.sm),
                                                EditorContextStrip(
                                                  currentTool: currentTool,
                                                  brushSize: brushSize,
                                                  sprayIntensity: sprayIntensity,
                                                  selectionMode: selectionMode,
                                                  currentModifier: currentModifier,
                                                  onSelectModifier: selectModifier,
                                                  primaryColor: state.currentColor,
                                                  onUndo: state.canUndo ? notifier.undo : null,
                                                  onRedo: state.canRedo ? notifier.redo : null,
                                                ),
                                              ],
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  // Touch has no Ctrl+V: keep a paste button when the clipboard
                                  // has pixels and nothing is selected.
                                  if (_showUI && editorClass.isStacked && session == null && clipboard != null)
                                    Positioned(
                                      right: PvSpace.md + safePadding.right,
                                      bottom: EditorMetrics.floatingPillHeight + EditorMetrics.floatingPillGap * 2,
                                      child: selectionMenu(floating: true),
                                    ),
                                  ],
                              ),
                            ),
                          ),
                        ),
                inspector: EditorInspectorPanel(data: inspectorData),
                inspectorSheet: editorClass.isStacked && inspectorTab.value != null
                    ? EditorInspectorSheet(
                        data: inspectorData,
                        tab: inspectorTab.value!,
                        onTabChanged: (tab) => inspectorTab.value = tab,
                        onClose: () => inspectorTab.value = null,
                      )
                    : null,
                timeline: editorClass.isWide
                    ? buildTimeline(sheet: false)
                    : timelineSheetOpen.value
                        // Flick down to close, like the inspector sheet.
                        ? GestureDetector(
                            onVerticalDragEnd: (details) {
                              if ((details.primaryVelocity ?? 0) > 200) timelineSheetOpen.value = false;
                            },
                            child: buildTimeline(sheet: true),
                          )
                        : null,
                colorStrip: !editorClass.isWide && timelineSheetOpen.value ? null : ColorQuickStrip(
                  editorClass: editorClass,
                  currentColor: state.currentColor,
                  secondaryColor: editorSettings.secondaryColor,
                  onColorSelected: (color) => notifier.currentColor = color,
                  onOpenPalette: () => inspectorTab.value = EditorInspectorTab.color,
                  onSwapColors: () => swapPrimarySecondaryColors(ref, notifier),
                  isEyedropperSelected: currentTool.value == PixelTool.eyedropper,
                  onSelectEyedropper: () => currentTool.value = PixelTool.eyedropper,
                ),
                toolDock: EditorToolDock(
                  editorClass: editorClass,
                  project: project,
                  currentTool: currentTool,
                  onSelectTool: (tool) => currentTool.value = tool,
                  onTextureSelected: applyTexture,
                  proUnlocked: subscription.isPro,
                  layerCount: state.layers.length,
                  inspectorOpen: inspectorTab.value != null,
                  onToggleInspector: () =>
                      inspectorTab.value = inspectorTab.value == null ? EditorInspectorTab.layers : null,
                  timelineOpen: timelineSheetOpen.value && inspectorTab.value == null,
                  onToggleTimeline: () {
                    // The timeline and the sheet share the space above the dock:
                    // with the sheet open, the button brings the timeline back.
                    if (inspectorTab.value != null) {
                      inspectorTab.value = null;
                      timelineSheetOpen.value = true;
                    } else {
                      timelineSheetOpen.value = !timelineSheetOpen.value;
                    }
                  },
                  onTemplates: openTemplates,
                  onTilesetGenerator: widget.onOpenProject == null ? null : createTileset,
                ),
            ),
          ),
        ),
      ),
    );
  }

  /// The rig editor is free to open and to preview in; keeping the result
  /// (saving the rig, baking it into frames, saving a GIF) needs Pro, a trial
  /// on this very project, or the bundled example, which is always free.
  /// Offers the trial or the plans when there is no access.
  Future<bool> _ensureRigCommitAccess(BuildContext context, {bool example = false}) async {
    if (example || widget.project.isExample) return true;
    if (ref.read(subscriptionStateProvider).hasFeatureAccess(SubscriptionFeature.advancedTools)) return true;

    final projectKey = widget.project.projectKey;
    if (ref.read(trialsProvider).hasRigTrialFor(projectKey)) return true;

    final canOffer =
        projectKey != null && ref.read(appSettingsProvider).trialsEnabled && !ref.read(trialsProvider).rigTrialUsed;
    if (canOffer && await offerRigTrial(context, ref, projectKey: projectKey)) return true;

    if (context.mounted) await SubscriptionOfferScreen.show(context);
    // A purchase made in the offer screen counts straight away.
    return mounted && ref.read(subscriptionStateProvider).hasFeatureAccess(SubscriptionFeature.advancedTools);
  }

  /// Opens the bone rig editor for the selected animation, then bakes the
  /// result into its rig animation. Works from either side of a rig: the
  /// animation holding the rest pose, or the one the baked frames live in.
  /// Free to open; see [_ensureRigCommitAccess] for what needs Pro.
  Future<void> _openRigEditor(
    BuildContext context,
    PixelCanvasNotifier notifier,
    PixelCanvasState state,
    UserSubscription subscription, {
    bool example = false,
  }) async {
    trackFeature(context, AnalyticsFeature.rigEditor);
    final session = notifier.prepareRigSession();
    if (session.frames.isEmpty) return;
    final source = session.source;
    final restFrame = session.frames[session.restFrameIndex];

    var startRig = (session.rig ?? Rig(id: const Uuid().v4(), stateId: source.id, name: source.name))
        .copyWith(restFrameIndex: session.restFrameIndex);
    if (example && startRig.bones.isEmpty) {
      startRig = buildBoneRigExample(
        base: startRig,
        restLayers: restFrame.layers,
        width: project.width,
        height: project.height,
        fps: source.frameRate,
      );
    }

    final rig = await RigEditorScreen.show(
      context,
      rig: startRig,
      restLayers: restFrame.layers,
      width: project.width,
      height: project.height,
      title: '${source.name} · ${restFrame.name}',
      fps: source.frameRate,
      commitGate: () => _ensureRigCommitAccess(context, example: example),
    );
    if (rig == null || !context.mounted) return;

    // When a rig has multiple animated clips, let the user choose whether to
    // bake only the active clip or batch-bake every clip into its own state.
    final bakeableClips = rig.clips.where(RigBakeService.canBakeClip).toList();
    var bake = true;
    var bakeAllClips = false;
    if (bakeableClips.length > 1) {
      final mode = await showDialog<String>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Bake animations'),
          content: Text(
            'This rig has ${bakeableClips.length} animated clips (${bakeableClips.map((c) => c.name).take(4).join(', ')}). '
            'Bake all clips into separate animation states, or only "${rig.activeClip?.name ?? 'current'}"?',
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, 'save'), child: const Text('Save rig only')),
            TextButton(onPressed: () => Navigator.pop(context, 'active'), child: const Text('Active clip')),
            FilledButton(onPressed: () => Navigator.pop(context, 'all'), child: const Text('Bake all clips')),
          ],
        ),
      );
      if (!context.mounted) return;
      if (mode == null || mode == 'save') {
        bake = false;
      } else if (mode == 'all') {
        bakeAllClips = true;
      }
    }

    // A shorter clip drops its tail frames, and with them any touch-ups.
    final losses = bake ? notifier.rigBakeLosses(rig, allClips: bakeAllClips) : const <AnimationFrame>[];
    if (losses.isNotEmpty) {
      bake = await showDialog<bool>(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('Replace hand-edited frames?'),
              content: Text(
                'The shorter animation removes ${losses.length} frame${losses.length == 1 ? '' : 's'} '
                'you touched up by hand.',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('Save rig only'),
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: const Text('Remove them'),
                ),
              ],
            ),
          ) ??
          false;
    }

    if (!context.mounted) return;
    // Long bakes run in the background; show how far along they are. Short
    // ones finish before the dialog would be noticed, so it waits a moment.
    final progress = ValueNotifier<double?>(null);
    var dialogOpen = false;
    final showProgress = bake
        ? Timer(const Duration(milliseconds: 300), () {
            if (!context.mounted) return;
            dialogOpen = true;
            showDialog<void>(
              context: context,
              barrierDismissible: false,
              builder: (_) => PopScope(
                canPop: false,
                child: AlertDialog(
                  title: const Text('Baking animation…'),
                  content: ValueListenableBuilder<double?>(
                    valueListenable: progress,
                    builder: (_, value, __) => LinearProgressIndicator(
                      key: const ValueKey('rig-bake-progress'),
                      value: value,
                    ),
                  ),
                ),
              ),
            );
          })
        : null;
    void closeProgress() {
      showProgress?.cancel();
      if (dialogOpen && context.mounted) Navigator.of(context, rootNavigator: true).pop();
      dialogOpen = false;
      progress.dispose();
    }

    try {
      final Rig stored;
      try {
        stored = await notifier.applyRig(
          rig,
          bake: bake,
          bakeAllClips: bakeAllClips,
          onProgress: (p) => progress.value = p,
        );
      } finally {
        closeProgress();
      }
      ref.read(analyticsProvider).logEvent(name: 'rig_saved', parameters: {
        'example': example || widget.project.isExample,
        'baked': bake && stored.outputStateId != null,
        'baked_clips': bakeAllClips ? bakeableClips.length : (bake ? 1 : 0),
        'bones': rig.bones.length,
      });
      if (bake && stored.outputStateId != null && context.mounted) {
        final msg = bakeAllClips
            ? 'Baked ${bakeableClips.length} clips into separate animations.'
            : 'Baked ${stored.activeClip!.length} frames into ${source.name} (rig).';
        AppNotification.show(
          context,
          message: msg,
          type: AppNotificationType.success,
        );
      }
    } catch (error) {
      if (context.mounted) {
        AppNotification.show(
          context,
          message: 'Couldn\'t bake the animation. Your rig was saved.',
          type: AppNotificationType.error,
        );
      }
    }
  }

  void handleEffects(BuildContext context, PixelCanvasNotifier notifier, SelectionRegion? selectionRegion) {
    final currentLayer = notifier.getCurrentLayer();

    context.showEffectsPanel(
      layer: currentLayer,
      width: project.width,
      height: project.height,
      selectionRegion: selectionRegion,
      onLayerUpdated: (updatedLayer) {
        notifier.updateLayer(updatedLayer);
      },
      onConvertToPixels: (effects) => notifier.convertCurrentLayerToPixels(effects: effects),
      onAnimate: (effect, effects, effectIndex) {
        EffectAnimationGeneratorDialog.showForCanvas(
          context,
          notifier: notifier,
          effect: effect,
          effects: effects,
          effectIndex: effectIndex,
          layerWidth: project.width,
          layerHeight: project.height,
        );
      },
    );
  }

  void showColorPicker(BuildContext context, PixelCanvasNotifier controller) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(Strings.of(context).pickAColor),
        content: SingleChildScrollView(
          child: MaterialPicker(
            pickerColor: controller.currentColor,
            onColorChanged: (color) {
              controller.currentColor = color;
            },
            enableLabel: true,
            portraitOnly: true,
          ),
        ),
        actions: <Widget>[
          ElevatedButton(
            child: Text(Strings.of(context).gotIt),
            onPressed: () {
              Navigator.of(context).pop();
            },
          ),
        ],
      ),
    );
  }
}
