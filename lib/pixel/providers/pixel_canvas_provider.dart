import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../data/models/selection_region.dart';
import '../../data/models/template.dart';
import '../../data.dart';
import '../pixel_art_converter.dart';
import '../pixel_point.dart';
import '../effects/effect_target.dart';
import '../effects/effects.dart';
import '../gradient/gradient_options.dart';
import '../pixel_canvas_state.dart';
import '../services/effect_stack_service.dart';
import '../services/palette_service.dart';
import '../services/pixel_transform_service.dart';
import '../tools.dart';
import 'editor_selection_provider.dart';
import 'pixel_controller_provider.dart';

part 'pixel_canvas_provider.g.dart';

@riverpod
class PixelCanvasNotifier extends _$PixelCanvasNotifier {
  PixelDrawController? _cachedController;

  @override
  PixelCanvasState build(Project project) {
    _cachedController = ref.watch(pixelDrawControllerProvider(project).notifier);
    return ref.watch(pixelDrawControllerProvider(project));
  }

  final StreamController<PixelDrawEvent> _eventController = StreamController.broadcast();
  late Stream<PixelDrawEvent> eventStream = _eventController.stream;

  PixelDrawController get _controller => _cachedController!;

  // Expose frequently used getters
  AnimationFrame get currentFrame => _controller.currentFrame;
  Layer get currentLayer => _controller.currentLayer;
  bool get canUndo => _controller.canUndo;
  bool get canRedo => _controller.canRedo;
  int get undoStackSize => _controller.undoStackSize;
  int get redoStackSize => _controller.redoStackSize;
  List<String> get undoStackSummary => _controller.undoStackSummary;
  List<String> get redoStackSummary => _controller.redoStackSummary;

  // Bone rigs
  Rig? rigForState(int stateId) => _controller.rigForState(stateId);
  ({Rig? rig, AnimationStateModel source, int restFrameIndex, List<AnimationFrame> frames}) prepareRigSession() =>
      _controller.prepareRigSession();
  List<AnimationFrame> prepareRigEditing(int stateId) => _controller.prepareRigEditing(stateId);
  void saveRig(Rig rig) => _controller.saveRig(rig);
  List<AnimationFrame> rigBakeLosses(Rig rig, {bool allClips = false}) =>
      _controller.rigBakeLosses(rig, allClips: allClips);
  Future<Rig> applyRig(
    Rig rig, {
    bool bake = true,
    bool bakeAllClips = false,
    void Function(double progress)? onProgress,
  }) =>
      _controller.applyRig(rig, bake: bake, bakeAllClips: bakeAllClips, onProgress: onProgress);

  // Tool and color operations
  set currentTool(PixelTool tool) => _controller.setCurrentTool(tool);
  PixelTool get currentTool => state.currentTool;

  set currentColor(Color color) => _controller.setCurrentColor(color);
  Color get currentColor => state.currentColor;

  // Drawing operations
  bool startDrawing() => _controller.startBatchDrawing();
  void endDrawing() => _controller.endBatchDrawing();
  void cancelDrawing() => _controller.cancelBatchDrawing();
  void setPixel(int x, int y) => _controller.batchSetPixel(x, y);
  void fillPixels(List<PixelPoint<int>> points) => _controller.batchFillPixels(points);
  void fill(int x, int y) => _controller.floodFill(x, y);
  void clear() => _controller.clearCanvas();
  void importPixelsToCurrentLayer(Uint32List pixels) => _controller.importPixelsToCurrentLayer(pixels);
  Color getPixelColor(int x, int y) => _controller.getPixelColor(x, y);
  GradientOptions get gradientOptions => _controller.gradientOptions;
  set gradientOptions(GradientOptions options) => _controller.gradientOptions = options;
  Uint32List? renderGradient(Offset startPx, Offset endPx) => _controller.renderGradient(startPx, endPx);
  bool applyGradient(Offset startPx, Offset endPx) => _controller.applyGradient(startPx, endPx);

  // Drag operations
  void startDrag() => _controller.startDrag();
  void dragPixels(Offset offset) => _controller.dragPixels(offset);
  void endDrag() => _controller.endDrag();

  // Layer operations
  Future<void> addLayer(String name) => _controller.addLayer(name);
  Future<void> addLayerWithPixels(Layer layer) => _controller.addLayerWithPixels(layer);
  Future<void> removeLayer(int index) => _controller.removeLayer(index);
  Future<void> removeLayers(Iterable<int> indices) => _controller.removeLayers(indices);
  Future<int> duplicateLayer(int index) => _controller.duplicateLayer(index);
  Future<void> duplicateLayers(Iterable<int> indices) => _controller.duplicateLayers(indices);
  List<Layer> copyLayers(Iterable<int> indices) => _controller.copyLayers(indices);
  Future<void> pasteLayers(
    List<Layer> layers, {
    required int sourceWidth,
    required int sourceHeight,
  }) =>
      _controller.pasteLayers(
        layers,
        sourceWidth: sourceWidth,
        sourceHeight: sourceHeight,
      );
  Future<bool> flushPendingProjectSave() => _controller.flushPendingProjectSave();
  Future<void> setLayersVisibility(Iterable<int> indices, bool visible) =>
      _controller.setLayersVisibility(indices, visible);
  Future<void> setLayersLocked(Iterable<int> indices, bool locked) => _controller.setLayersLocked(indices, locked);
  Future<void> setLayersOpacity(Iterable<int> indices, double opacity) =>
      _controller.setLayersOpacity(indices, opacity);
  void selectLayer(int index) => _controller.selectLayer(index);
  Future<void> toggleLayerVisibility(int index) => _controller.toggleLayerVisibility(index);
  Future<void> reorderLayers(int oldIndex, int newIndex) => _controller.reorderLayers(oldIndex, newIndex);
  void updateLayer(Layer updatedLayer) => _controller.updateLayer(updatedLayer);
  Layer getCurrentLayer() => _controller.currentLayer;
  bool get currentLayerIsProcedural => _controller.currentLayerIsProcedural;
  bool convertCurrentLayerToPixels({List<Effect>? effects}) =>
      _controller.convertCurrentLayerToPixels(effects: effects);

  // Frame operations
  Future<void> addFrame(String name, {int? copyFrame, int? stateId}) =>
      _controller.addFrame(name, copyFrameId: copyFrame, stateId: stateId);
  Future<void> removeFrame(int index) => _controller.removeFrame(index);
  Future<void> removeFramesByIds(Set<int> frameIds) => _controller.removeFramesByIds(frameIds);
  Future<void> duplicateFramesByIds(Iterable<int> frameIds) => _controller.duplicateFramesByIds(frameIds);
  Future<void> updateFramesDurationByIds(Iterable<int> frameIds, int duration) =>
      _controller.updateFramesDurationByIds(frameIds, duration);
  void selectFrame(int frameId) => _controller.selectFrame(frameId);
  Set<int> get selectedFrameIds => _controller.selectedFrameIds;
  void selectFrames(int frameId, {bool toggle = false, bool extendRange = false}) =>
      _controller.selectFrames(frameId, toggle: toggle, extendRange: extendRange);
  void selectAllFrames() => _controller.selectAllFrames();
  void renameFrame(int frameId, String name) => _controller.renameFrame(frameId, name);
  Future<void> reverseFrames(Iterable<int> frameIds) => _controller.reverseFrames(frameIds);
  Future<void> moveFramesToState(Iterable<int> frameIds, int stateId, {bool copy = false}) =>
      _controller.moveFramesToState(frameIds, stateId, copy: copy);
  void extendFrameSelection(int delta) => _controller.extendFrameSelection(delta);
  Future<void> moveSelectedFrames(int delta) => _controller.moveSelectedFrames(delta);
  Future<void> moveSelectedLayers(int delta) => _controller.moveSelectedLayers(delta);
  Future<bool> mergeLayers(Iterable<int> indices) => _controller.mergeLayers(indices);
  Future<bool> mergeLayerDown() => _controller.mergeLayerDown();
  void selectAdjacentLayer(int delta) => _controller.selectAdjacentLayer(delta);
  void setSelectionTarget(EditorSelectionTarget target) => _controller.setSelectionTarget(target);
  Future<bool> deleteSelected() => _controller.deleteSelected();
  Future<bool> duplicateSelected() => _controller.duplicateSelected();
  void nextFrame() => _controller.nextFrame();
  void prevFrame() => _controller.previousFrame();

  Future<void> updateFrame(int index, AnimationFrame frame) => _controller.updateFrame(index, frame);
  Future<void> reorderFrames(int oldIndex, int newIndex) => _controller.reorderFrames(oldIndex, newIndex);
  Future<void> reorderFramesByIds(Set<int> draggedIds, int targetId) =>
      _controller.reorderFramesByIds(draggedIds, targetId);
  Future<void> addGeneratedEffectFrames(
    List<AnimationFrame> frames, {
    required int sourceFrameId,
    int? sourceLayerId,
    List<int>? sourceLayerIds,
    int? activeLayerId,
    bool flattened = false,
  }) =>
      _controller.addGeneratedEffectFrames(
        frames,
        sourceFrameId: sourceFrameId,
        sourceLayerId: sourceLayerId,
        sourceLayerIds: sourceLayerIds,
        activeLayerId: activeLayerId,
        flattened: flattened,
      );

  /// Layers multi-selected in the layers panel (frame indices). Reported by
  /// the panel; use [effectLayerIndices] to read it safely. Selection edits
  /// (move, scale, rotate, flip, delete, cut) act on all of them.
  List<int> _selectedLayerIndices = const [];
  List<int> get selectedLayerIndices => _selectedLayerIndices;
  set selectedLayerIndices(List<int> indices) {
    _selectedLayerIndices = indices;
    _controller.selectedLayerIndices = indices;
  }

  /// The layers an effect should act on: the multi-selection when it is
  /// valid for the current frame and contains the active layer, otherwise
  /// only the active layer.
  List<int> get effectLayerIndices => EffectTarget.resolveSelection(
        selected: selectedLayerIndices,
        activeIndex: state.currentLayerIndex,
        layerCount: state.layers.length,
      );

  /// Snapshot of what an animated effect can be applied to right now.
  ({AnimationFrame frame, int activeIndex, List<int> selectedIndices}) get effectLayerContext => (
        frame: currentFrame,
        activeIndex: state.currentLayerIndex,
        selectedIndices: effectLayerIndices,
      );

  /// Builds the target for animating `effects[effectIndex]` of the active
  /// layer across [effectLayerIndices].
  EffectTarget buildEffectTarget({
    required List<Effect> effects,
    required int effectIndex,
    EffectMultiLayerMode mode = EffectMultiLayerMode.merged,
  }) =>
      EffectTarget.fromFrame(
        frameLayers: state.layers,
        indices: effectLayerIndices,
        primaryIndex: state.currentLayerIndex,
        primaryEffects: effects,
        primaryAnimatedIndex: effectIndex,
        mode: mode,
      );

  // Animation state operations
  Future<void> addAnimationState(String name, int frameRate) => _controller.addAnimationState(name, frameRate);
  Future<void> removeAnimationState(int stateId) => _controller.removeAnimationState(stateId);
  Future<void> copyAnimationState(int stateId) => _controller.copyAnimationState(stateId);
  void selectAnimationState(int stateId) => _controller.selectAnimationState(stateId);

  // Selection operations
  /// A selection the user made; undoable. See [PixelDrawController.selectRegion].
  void setSelection(SelectionRegion? region) => _controller.selectRegion(region);
  void moveSelection(Offset delta) => _controller.moveSelection(delta);

  /// Deselect; undoable, and Reselect brings it back.
  void clearSelection() {
    _eventController.add(const ClearSelectionEvent());
    _controller.selectRegion(null);
  }

  void reselect() => _controller.reselect();
  bool get canReselect => _controller.canReselect;
  void selectLayerPixels(int index) => _controller.selectLayerPixels(index);

  void clearSelectionArea() => _controller.clearSelectionArea();
  bool get hasTransformSession => _controller.hasTransformSession;
  bool commitTransformSession() => _controller.commitTransformSession();
  bool cancelTransformSession() => _controller.cancelTransformSession();
  void nudgeSelection(Offset delta) => _controller.nudgeSelection(delta);
  void setSelectionBounds(Rect bounds) => _controller.setSelectionBounds(bounds);
  void rotateSelectionBy(double angle) => _controller.rotateSelectionBy(angle);
  Future<void> cutToNewLayer() => _controller.selectionToNewLayer(clearSource: true);
  Future<void> copyToNewLayer() => _controller.selectionToNewLayer(clearSource: false);

  /// Returns copied pixels (canvas-sized, non-selected pixels are 0).
  Uint32List? copySelectionPixels() => _controller.copySelectionPixels();

  /// Clears selected pixels and returns their data.
  Uint32List? cutSelectionPixels() => _controller.cutSelectionPixels();

  /// Pastes [pixels] as a new floating layer and selects it.
  Future<void> pastePixels(
    Uint32List pixels,
    SelectionRegion region, {
    required int sourceWidth,
    required int sourceHeight,
    bool inPlace = false,
  }) =>
      _controller.pastePixels(
        pixels,
        region,
        sourceWidth: sourceWidth,
        sourceHeight: sourceHeight,
        inPlace: inPlace,
      );
  Uint32List? copyMergedSelectionPixels() => _controller.copyMergedSelectionPixels();
  void fillSelection(Color color) => _controller.fillSelection(color);
  void strokeSelection(Color color, {bool inside = true}) => _controller.strokeSelection(color, inside: inside);
  bool get canCropToSelection => _controller.canCropToSelection;
  Future<Project?> cropCanvasToSelection() => _controller.cropCanvasToSelection();
  void selectAll() => _controller.selectAll();
  void invertSelection() => _controller.invertSelectionRegion();
  void growSelection() => _controller.growSelectionRegion();
  void shrinkSelection() => _controller.shrinkSelectionRegion();
  void autoSelectLayer() => _controller.autoSelectLayer();
  void setAnchorPoint(Offset anchor) => _controller.setAnchorPoint(anchor);
  void persistAnchorPoint() => _controller.persistAnchorPoint();
  void flipSelection({required bool horizontal}) => _controller.flipSelectionPixels(horizontal: horizontal);
  Future<void> transformLayers(Iterable<int> indices, PixelTransform transform) =>
      _controller.transformLayers(indices, transform);
  void transformSelection(PixelTransform transform) => _controller.transformSelection(transform);

  void addTemplate(Template template) => _controller.addTemplate(template);

  // Undo/Redo operations
  void undo() => _controller.undo();
  void redo() => _controller.redo();

  void setCurrentModifier(PixelModifier modifier) {
    _controller.setCurrentModifier(modifier);
  }

  void pushEvent(PixelDrawEvent event) {
    _eventController.add(event);
  }

  // Import/Export operations
  Future<void> exportJson(BuildContext context) => _controller.exportProjectAsJson(context);
  Future<void> exportImage(
    BuildContext context, {
    bool background = false,
    double? exportWidth,
    double? exportHeight,
  }) =>
      _controller.exportImage(
        context: context,
        withBackground: background,
        exportWidth: exportWidth,
        exportHeight: exportHeight,
      );
  Future<void> share(BuildContext context) => _controller.shareProject(context);
  Future<void> importImage(
    BuildContext context, {
    bool isBackground = false,
    PixelArtConversionOptions options = const PixelArtConversionOptions(),
  }) {
    if (isBackground) {
      return _controller.importImageAsBackground(context);
    } else {
      return _controller.importImageAsLayer(context, options: options);
    }
  }

  Future<void> exportAnimation(
    BuildContext context, {
    bool background = false,
    double? exportWidth,
    double? exportHeight,
  }) =>
      _controller.exportAnimation(
        context: context,
        frames: state.currentFrames,
        withBackground: background,
        exportWidth: exportWidth,
        exportHeight: exportHeight,
      );

  Future<void> exportSpriteSheet(
    BuildContext context, {
    required int columns,
    required int spacing,
    required bool includeAllFrames,
    bool withBackground = false,
    Color backgroundColor = Colors.white,
    double? exportWidth,
    double? exportHeight,
  }) =>
      _controller.exportSpriteSheet(
        context: context,
        columns: columns,
        spacing: spacing,
        includeAllFrames: includeAllFrames,
        withBackground: withBackground,
        backgroundColor: backgroundColor,
        exportWidth: exportWidth,
        exportHeight: exportHeight,
      );

  // Layer effects operations
  void applyEffectToLayer(Effect effect) => _controller.applyEffectToLayer(effect);

  EffectStackAddResult addLayerEffect(Effect effect) {
    final result = EffectStackService.addEffect(_controller.currentLayer, effect);
    if (result.didAdd) updateLayer(result.layer);
    return result;
  }

  void updateLayerEffect(int effectIndex, Effect updatedEffect) {
    final effects = [..._controller.currentLayer.effects];
    effects[effectIndex] = updatedEffect;
    final updatedLayer = _controller.currentLayer.copyWith(effects: effects);
    updateLayer(updatedLayer);
  }

  void removeLayerEffect(int effectIndex) {
    final effects = [..._controller.currentLayer.effects];
    effects.removeAt(effectIndex);
    final updatedLayer = _controller.currentLayer.copyWith(effects: effects);
    updateLayer(updatedLayer);
  }

  void clearLayerEffects() {
    final updatedLayer = _controller.currentLayer.copyWith(effects: []);
    updateLayer(updatedLayer);
  }

  /// Set the pixels of the current layer directly (used when importing from tilemap)
  void setLayerPixels(Uint32List pixels) {
    final updatedLayer = _controller.currentLayer.copyWith(pixels: pixels);
    updateLayer(updatedLayer);
  }

  /// Replaces pixels matching [from] (within [tolerance] 0..255) with [to] on
  /// the active layer and returns the number of pixels updated.
  int replaceColorInCurrentLayer(Color from, Color to, {int tolerance = 0}) {
    final result = PaletteService.replaceColorInPixels(
      _controller.currentLayer.pixels,
      from.toARGB32(),
      to.toARGB32(),
      tolerance: tolerance,
    );
    if (result.replaced > 0) {
      setLayerPixels(result.pixels);
    }
    return result.replaced;
  }

  void resizeSelectionNew(
    Rect targetBounds, {
    SelectionRegion? region,
  }) {
    _controller.resizeSelectionNew(targetBounds, region: region);
  }

  void rotateSelectionNew(
    double angle, {
    Offset? pivot,
    SelectionRegion? region,
  }) {
    _controller.rotateSelectionNew(angle, pivot: pivot, region: region);
  }

  void startTransformSelection(SelectionRegion region) {
    _controller.startTransformSelection(region);
  }

  void endTransformSelection() {
    _controller.endTransformSelection();
  }
}
