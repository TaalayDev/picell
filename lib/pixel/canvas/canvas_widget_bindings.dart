import 'package:flutter/material.dart';

import '../../core/utils/cursor_manager.dart';
import '../../data/models/layer.dart';
import '../../data/models/selection_region.dart';
import '../../data/models/selection_state.dart';
import '../../pixel/tools.dart';
import '../../providers/editor_settings_provider.dart';
import '../../pixel/tools/glowing_modifier.dart';
import '../../pixel/tools/mirror_modifier.dart';
import '../../pixel/tools/outline_modifier.dart';
import '../../pixel/tools/radial_modifier.dart';
import '../../pixel/tools/shadow_modifier.dart';
import '../pixel_point.dart';
import 'canvas_host_runtime.dart';
import 'canvas_runtime_config.dart';

class PixelCanvasWidgetBindings {
  static PixelCanvasHostCallbacks buildHostCallbacks({
    required PixelTool Function() getCurrentTool,
    required VoidCallback onStartDrawing,
    required VoidCallback onFinishDrawing,
    required Function(List<PixelPoint<int>>) onDrawShape,
    Function(SelectionRegion?)? onSelectionChanged,
    Function(Color)? onColorPicked,
    Function(Offset)? onStartPixelDrag,
    Function(Offset)? onPixelDrag,
    Function(Offset)? onPixelDragEnd,
    Function()? onUndo,
  }) {
    return PixelCanvasHostCallbacks(
      getCurrentTool: getCurrentTool,
      onStartDrawing: onStartDrawing,
      onFinishDrawing: onFinishDrawing,
      onDrawShape: onDrawShape,
      onSelectionChanged: onSelectionChanged,
      onColorPicked: onColorPicked,
      onStartPixelDrag: onStartPixelDrag,
      onPixelDrag: onPixelDrag,
      onPixelDragEnd: onPixelDragEnd,
      onUndo: onUndo,
    );
  }

  static PixelCanvasRuntimeConfig buildRuntimeConfig({
    required int width,
    required int height,
    required Layer currentLayer,
    required PixelTool currentTool,
    required Color currentColor,
    required int brushSize,
    required int sprayIntensity,
    required PixelModifier modifier,
    required MirrorAxis mirrorAxis,
    double mirrorAxisOffset = 0.5,
    required SelectionState? selectionState,
    required Animation<double> selectionAnimation,
    SelectionMode selectionMode = SelectionMode.replace,
    BrushShape brushShape = BrushShape.square,
    bool pixelPerfect = false,
    bool showBrushOutline = true,
    int tileGridSize = 0,
    bool useCustomCursors = true,
    RightClickAction rightClickAction = RightClickAction.eyedropper,
    Color secondaryColor = const Color(0xFFFFFFFF),
    Function(SelectionRegion?)? onSelectionChanged,
    Function(Offset)? onMoveSelection,
    Function(SelectionRegion, SelectionRegion, Rect, Offset?)? onSelectionResize,
    Function(SelectionRegion, SelectionRegion, double, Offset?)? onSelectionRotate,
    Function(SelectionRegion)? onTransformStart,
    VoidCallback? onTransformEnd,
    Function(Offset)? onAnchorChanged,
    VoidCallback? onAnchorChangeEnd,
  }) {
    final isSelectionTool = _isSelectionInteractionTool(currentTool);

    return PixelCanvasRuntimeConfig(
      width: width,
      height: height,
      currentTool: currentTool,
      currentLayer: currentLayer,
      currentColor: currentColor,
      brushSize: brushSize,
      sprayIntensity: sprayIntensity,
      modifier: _resolveModifier(modifier, mirrorAxis, axisOffset: mirrorAxisOffset),
      selectionState: selectionState,
      selectionMode: selectionMode,
      onSelectionChanged: onSelectionChanged,
      onMoveSelection: onMoveSelection,
      onSelectionResize: onSelectionResize,
      onSelectionRotate: onSelectionRotate,
      onTransformStart: onTransformStart,
      onTransformEnd: onTransformEnd,
      onAnchorChanged: onAnchorChanged,
      onAnchorChangeEnd: onAnchorChangeEnd,
      showSelectionMoveHandle: !isSelectionTool,
      showSelectionTransformHandles: isSelectionTool,
      showSelectionAnchorHandle: isSelectionTool,
      cursor: _resolveCursor(currentTool, useCustomCursors: useCustomCursors),
      brushShape: brushShape,
      pixelPerfect: pixelPerfect,
      showBrushOutline: showBrushOutline,
      tileGridSize: tileGridSize,
      rightClickAction: rightClickAction,
      secondaryColor: secondaryColor,
      selectionAnchorPoint: selectionState?.anchorPoint,
      selectionAnimation: selectionAnimation,
    );
  }

  static bool _isSelectionInteractionTool(PixelTool tool) {
    return tool == PixelTool.select ||
        tool == PixelTool.ellipseSelect ||
        tool == PixelTool.lasso ||
        tool == PixelTool.smartSelect;
  }

  static Modifier? _resolveModifier(
    PixelModifier modifier,
    MirrorAxis mirrorAxis, {
    double axisOffset = 0.5,
  }) {
    switch (modifier) {
      case PixelModifier.mirror:
        return MirrorModifier(mirrorAxis, axisOffset: axisOffset);
      case PixelModifier.radial:
        return const RadialModifier();
      case PixelModifier.outline:
        return const OutlineModifier();
      case PixelModifier.shadow:
        return const ShadowModifier();
      case PixelModifier.glow:
        return const GlowModifier();
      case PixelModifier.none:
        return null;
    }
  }

  static MouseCursor _resolveCursor(PixelTool tool, {bool useCustomCursors = true}) {
    if (!useCustomCursors) return tool.cursor;
    return CursorManager.instance.getCursor(tool) ?? tool.cursor;
  }
}
