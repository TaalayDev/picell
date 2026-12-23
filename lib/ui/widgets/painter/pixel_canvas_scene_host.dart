import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../data.dart';
import '../../../data/models/selection_region.dart';
import '../../../l10n/strings.dart';
import '../../../pixel/canvas/canvas_gesture_handler.dart';
import '../../../pixel/canvas/canvas_host_runtime.dart';
import '../../../pixel/canvas/pixel_canvas_callbacks.dart';
import '../../../pixel/canvas/canvas_render_host.dart';
import '../../../pixel/canvas/canvas_surface_models.dart';
import '../../../pixel/canvas/canvas_surface_runtime.dart';
import '../../../pixel/canvas/pixel_viewport_controller.dart';
import '../../../pixel/pixel_canvas_state.dart';
import '../../../pixel/providers/pixel_canvas_provider.dart';
import '../../../pixel/tools.dart';
import '../../../providers/background_image_provider.dart';
import '../../../providers/editor_settings_provider.dart';
import '../notifications/app_notification.dart';

class PixelCanvasSceneHost extends ConsumerStatefulWidget {
  const PixelCanvasSceneHost({
    super.key,
    required this.project,
    required this.state,
    required this.notifier,
    required this.currentTool,
    required this.currentColor,
    required this.modifier,
    required this.brushSize,
    required this.sprayIntensity,
    required this.mirrorAxis,
    required this.viewportController,
    required this.eventStream,
    required this.editorSettings,
    required this.enableMultiTouchViewportNavigation,
    required this.showPrevFrames,
    this.selectionMode = SelectionMode.replace,
    this.onionSkinOpacity = 0.5,
    this.onToolAutoSwitch,
  });

  final Project project;
  final PixelCanvasState state;
  final PixelCanvasNotifier notifier;
  final PixelTool currentTool;
  final Color currentColor;
  final PixelModifier modifier;
  final int brushSize;
  final int sprayIntensity;
  final MirrorAxis mirrorAxis;
  final PixelViewportController viewportController;
  final Stream<PixelDrawEvent>? eventStream;
  final EditorSettings editorSettings;
  final bool enableMultiTouchViewportNavigation;
  final bool showPrevFrames;
  final SelectionMode selectionMode;
  final double onionSkinOpacity;
  final Function(PixelTool)? onToolAutoSwitch;

  @override
  ConsumerState<PixelCanvasSceneHost> createState() =>
      _PixelCanvasSceneHostState();
}

class _PixelCanvasSceneHostState extends ConsumerState<PixelCanvasSceneHost>
    with SingleTickerProviderStateMixin {
  late final PixelCanvasHostRuntime _canvasRuntime;
  late final PixelCanvasSurfaceRuntime _surfaceRuntime;
  late final AnimationController _selectionAnimationController;
  late bool _aboveGridThreshold;

  void _checkGridThreshold() {
    final above = widget.viewportController.scale >= widget.editorSettings.pixelGridMinZoom;
    if (above != _aboveGridThreshold) setState(() => _aboveGridThreshold = above);
  }

  @override
  void initState() {
    super.initState();
    _aboveGridThreshold = widget.viewportController.scale >= widget.editorSettings.pixelGridMinZoom;
    widget.viewportController.addListener(_checkGridThreshold);
    _selectionAnimationController =
        AnimationController(duration: const Duration(seconds: 1), vsync: this);
    _syncSelectionTicker();
    final sceneConfig = _buildSceneConfig();
    _canvasRuntime = PixelCanvasHostRuntime.create(
      width: widget.project.width,
      height: widget.project.height,
      layers: widget.state.layers,
      currentLayerIndex: widget.state.currentLayerIndex,
      currentTool: widget.currentTool,
      viewportController: widget.viewportController,
      inputMode: sceneConfig.inputMode,
      twoFingerUndoEnabled: sceneConfig.twoFingerUndoEnabled,
      enableMultiTouchViewportNavigation:
          widget.enableMultiTouchViewportNavigation,
      selectionState: widget.state.selectionState,
      wandTolerance: _wandToleranceThreshold,
      wandContiguous: widget.editorSettings.wandContiguous,
      callbacks: _buildHostCallbacks(),
    );
    _surfaceRuntime = PixelCanvasSurfaceRuntime();

    final backgroundImage = ref.read(backgroundImageProvider);
    _surfaceRuntime.update(
        backgroundImageBytes: backgroundImage.image,
        onionSkinFrames: sceneConfig.onionSkinFrames);
  }

  /// Maps the settings' 0-100% wand tolerance onto the selection service's
  /// Euclidean ARGB distance threshold.
  int get _wandToleranceThreshold =>
      (widget.editorSettings.wandTolerance / 100 * 255).round();

  /// Runs the marching-ants ticker only while a selection exists. A
  /// permanently repeating controller forces the canvas layer to repaint
  /// every frame even during plain drawing.
  void _syncSelectionTicker() {
    final hasSelection = widget.state.selectionState != null;
    if (hasSelection && !_selectionAnimationController.isAnimating) {
      _selectionAnimationController.repeat();
    } else if (!hasSelection && _selectionAnimationController.isAnimating) {
      _selectionAnimationController
        ..stop()
        ..value = 0;
    }
  }

  @override
  void didUpdateWidget(covariant PixelCanvasSceneHost oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.viewportController != widget.viewportController) {
      oldWidget.viewportController.removeListener(_checkGridThreshold);
      widget.viewportController.addListener(_checkGridThreshold);
    }
    _aboveGridThreshold = widget.viewportController.scale >= widget.editorSettings.pixelGridMinZoom;
    _syncSelectionTicker();
    final sceneConfig = _buildSceneConfig();
    _canvasRuntime.update(
      layers: widget.state.layers,
      currentLayerIndex: widget.state.currentLayerIndex,
      currentTool: widget.currentTool,
      viewportController: widget.viewportController,
      inputMode: sceneConfig.inputMode,
      twoFingerUndoEnabled: sceneConfig.twoFingerUndoEnabled,
      enableMultiTouchViewportNavigation:
          widget.enableMultiTouchViewportNavigation,
      selectionState: widget.state.selectionState,
      wandTolerance: _wandToleranceThreshold,
      wandContiguous: widget.editorSettings.wandContiguous,
    );

    final backgroundImage = ref.read(backgroundImageProvider);
    _surfaceRuntime.update(
        backgroundImageBytes: backgroundImage.image,
        onionSkinFrames: sceneConfig.onionSkinFrames);
  }

  @override
  void dispose() {
    widget.viewportController.removeListener(_checkGridThreshold);
    _selectionAnimationController.dispose();
    _surfaceRuntime.dispose();
    _canvasRuntime.dispose();
    super.dispose();
  }

  void _startDrawing() {
    if (widget.notifier.startDrawing()) return;

    AppNotification.warning(
      context,
      Strings.of(context).proceduralLayerDrawingBlocked,
      duration: const Duration(seconds: 2),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sceneConfig = _buildSceneConfig();
    final backgroundImage = ref.watch(backgroundImageProvider);
    ref.listen(backgroundImageProvider, (_, next) {
      _surfaceRuntime.update(
          backgroundImageBytes: next.image,
          onionSkinFrames: sceneConfig.onionSkinFrames);
    });

    return PixelCanvasRenderHost(
      runtime: _canvasRuntime,
      width: widget.project.width,
      height: widget.project.height,
      currentLayer: widget.state.layers[widget.state.currentLayerIndex],
      currentTool: widget.currentTool,
      currentColor: widget.currentColor,
      modifier: widget.modifier,
      brushSize: widget.brushSize,
      sprayIntensity: widget.sprayIntensity,
      mirrorAxis: widget.mirrorAxis,
      mirrorAxisOffset: widget.editorSettings.mirrorAxisOffset,
      selectionState: widget.state.selectionState,
      selectionAnimation: _selectionAnimationController,
      selectionMode: widget.selectionMode,
      brushShape: widget.editorSettings.brushShape,
      pixelPerfect: widget.editorSettings.pixelPerfect,
      showBrushOutline: widget.editorSettings.showBrushOutline,
      tileGridSize: widget.editorSettings.tileGridSize,
      useCustomCursors: widget.editorSettings.useCustomCursors,
      rightClickAction: widget.editorSettings.rightClickAction,
      secondaryColor: widget.editorSettings.secondaryColor,
      gridWidth: sceneConfig.gridWidth,
      gridHeight: sceneConfig.gridHeight,
      imageResolver: _surfaceRuntime.imageResolver,
      backgroundOpacity: backgroundImage.opacity,
      backgroundScale: backgroundImage.scale,
      backgroundOffset: backgroundImage.offset,
      checkerboardStyle: widget.editorSettings.checkerboardStyle,
      checkerboardSize: widget.editorSettings.checkerboardSize,
      eventStream: widget.eventStream,
      onSelectionChanged: sceneConfig.callbacks.onSelectionChanged,
      onMoveSelection: sceneConfig.callbacks.onMoveSelection,
      onSelectionResize: sceneConfig.callbacks.onSelectionResize,
      onSelectionRotate: sceneConfig.callbacks.onSelectionRotate,
      onTransformStart: sceneConfig.callbacks.onTransformStart,
      onTransformEnd: sceneConfig.callbacks.onTransformEnd,
      onAnchorChanged: sceneConfig.callbacks.onAnchorChanged,
      onAnchorChangeEnd: sceneConfig.callbacks.onAnchorChangeEnd,
    );
  }

  PixelCanvasHostCallbacks _buildHostCallbacks() {
    return PixelCanvasHostCallbacks(
      getCurrentTool: () => widget.currentTool,
      onStartDrawing: _startDrawing,
      onFinishDrawing: () => widget.notifier.endDrawing(),
      onCancelDrawing: () => widget.notifier.cancelDrawing(),
      onDrawShape: (points) => widget.notifier.fillPixels(points),
      onSelectionChanged: (region) {
        if (region == null) {
          widget.notifier.clearSelection();
        } else {
          widget.notifier.setSelection(region);
        }
      },
      onColorPicked: (color) {
        widget.notifier.currentColor =
            color == Colors.transparent ? Colors.white : color;
        widget.onToolAutoSwitch?.call(PixelTool.pencil);
      },
      onStartPixelDrag: (_) {
        if (widget.currentTool == PixelTool.drag) {
          widget.notifier.startDrag();
        }
      },
      onPixelDrag: (offset) {
        if (widget.currentTool == PixelTool.drag) {
          widget.notifier.dragPixels(offset);
        }
      },
      onPixelDragEnd: (_) {
        if (widget.currentTool == PixelTool.drag) {
          widget.notifier.endDrag();
        }
      },
      onUndo: widget.notifier.undo,
      renderGradientPreview: widget.notifier.renderGradient,
      onGradientApply: widget.notifier.applyGradient,
    );
  }

  _PixelCanvasSceneConfig _buildSceneConfig() {
    final inputMode = widget.editorSettings.inputMode == InputMode.stylusOnly
        ? GestureInputMode.stylusOnly
        : GestureInputMode.standard;

    return _PixelCanvasSceneConfig(
      callbacks: PixelCanvasCallbacks(
        onStartDrawing: _startDrawing,
        onFinishDrawing: widget.notifier.endDrawing,
        onDrawShape: widget.notifier.fillPixels,
        onSelectionChanged: (region) {
          if (region == null) {
            widget.notifier.clearSelection();
          } else {
            widget.notifier.setSelection(region);
          }
        },
        onMoveSelection: widget.notifier.moveSelection,
        onSelectionResize: (newRegion, oldRegion, newBounds, center) {
          widget.notifier
              .resizeSelectionNew(newRegion.bounds, region: newRegion);
        },
        onSelectionRotate: (newRegion, oldRegion, angle, center) {
          widget.notifier
              .rotateSelectionNew(angle, pivot: center, region: newRegion);
        },
        onTransformStart: widget.notifier.startTransformSelection,
        onTransformEnd: widget.notifier.endTransformSelection,
        onAnchorChanged: widget.notifier.setAnchorPoint,
        onAnchorChangeEnd: widget.notifier.persistAnchorPoint,
        onColorPicked: (color) {
          widget.notifier.currentColor =
              color == Colors.transparent ? Colors.white : color;
          widget.onToolAutoSwitch?.call(PixelTool.pencil);
        },
        onStartPixelDrag: (_) {
          if (widget.currentTool == PixelTool.drag) {
            widget.notifier.startDrag();
          }
        },
        onPixelDrag: (offset) {
          if (widget.currentTool == PixelTool.drag) {
            widget.notifier.dragPixels(offset);
          }
        },
        onPixelDragEnd: (_) {
          if (widget.currentTool == PixelTool.drag) {
            widget.notifier.endDrag();
          }
        },
        onUndo: widget.notifier.undo,
      ),
      inputMode: inputMode,
      twoFingerUndoEnabled: widget.editorSettings.twoFingerUndoEnabled,
      gridWidth: widget.editorSettings.showGrid &&
              _aboveGridThreshold
          ? (widget.project.width < 64 ? widget.project.width : 64)
          : 0,
      gridHeight: widget.editorSettings.showGrid &&
              _aboveGridThreshold
          ? (widget.project.height < 64 ? widget.project.height : 64)
          : 0,
      onionSkinFrames: widget.showPrevFrames
          ? _buildOnionSkinFrames()
          : const <PixelCanvasOnionSkinFrame>[],
    );
  }

  List<PixelCanvasOnionSkinFrame> _buildOnionSkinFrames() {
    final frames = widget.state.currentFrames;
    final currentIdx = widget.state.currentFrameIndex;
    if (frames.length <= 1 || currentIdx < 0 || currentIdx >= frames.length) {
      return const <PixelCanvasOnionSkinFrame>[];
    }

    final prevCount = widget.editorSettings.onionSkinPrevCount;
    final nextCount = widget.editorSettings.onionSkinNextCount;
    final tintEnabled = widget.editorSettings.onionSkinTintEnabled;
    final prevTint = tintEnabled ? Colors.redAccent : null;
    final nextTint = tintEnabled ? Colors.lightBlueAccent : null;
    final result = <PixelCanvasOnionSkinFrame>[];

    for (var offset = prevCount; offset >= 1; offset--) {
      final idx = currentIdx - offset;
      if (idx < 0) continue;
      final falloff = (widget.onionSkinOpacity / offset).clamp(0.08, 0.7);
      result.add(PixelCanvasOnionSkinFrame(
        frameId: frames[idx].id,
        width: widget.project.width,
        height: widget.project.height,
        layers: frames[idx].layers,
        opacity: falloff,
        tint: prevTint,
      ));
    }

    for (var offset = 1; offset <= nextCount; offset++) {
      final idx = currentIdx + offset;
      if (idx >= frames.length) break;
      final falloff = (widget.onionSkinOpacity / offset).clamp(0.08, 0.7);
      result.add(PixelCanvasOnionSkinFrame(
        frameId: frames[idx].id,
        width: widget.project.width,
        height: widget.project.height,
        layers: frames[idx].layers,
        opacity: falloff,
        tint: nextTint,
      ));
    }

    return result;
  }

  double _calculateOnionSkinOpacity(
      int forIndex, int count, double maxOpacity) {
    if (count <= 0 || forIndex.abs() > count) return 0.0;

    final opacityRange = maxOpacity - 0.01;
    final step = opacityRange / count;
    final opacity = step * (forIndex.abs() - 1);

    return opacity.clamp(0.05, maxOpacity);
  }
}

class _PixelCanvasSceneConfig {
  const _PixelCanvasSceneConfig({
    required this.callbacks,
    required this.inputMode,
    required this.twoFingerUndoEnabled,
    required this.gridWidth,
    required this.gridHeight,
    required this.onionSkinFrames,
  });

  final PixelCanvasCallbacks callbacks;
  final GestureInputMode inputMode;
  final bool twoFingerUndoEnabled;
  final int gridWidth;
  final int gridHeight;
  final List<PixelCanvasOnionSkinFrame> onionSkinFrames;
}
