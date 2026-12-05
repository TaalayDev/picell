import 'package:flutter/material.dart';

import '../../data.dart';
import '../../data/models/selection_region.dart';
import '../../data/models/selection_state.dart';
import '../pixel_canvas_state.dart';
import '../tools.dart';
import '../../providers/editor_settings_provider.dart';
import 'canvas_host_runtime.dart';
import 'canvas_render_layer.dart';
import 'canvas_surface_image_resolver.dart';
import 'canvas_widget_bindings.dart';

class PixelCanvasRenderHost extends StatelessWidget {
  const PixelCanvasRenderHost({
    super.key,
    required this.runtime,
    required this.width,
    required this.height,
    required this.currentLayer,
    required this.currentTool,
    required this.currentColor,
    required this.brushSize,
    required this.sprayIntensity,
    required this.modifier,
    required this.mirrorAxis,
    this.mirrorAxisOffset = 0.5,
    required this.selectionState,
    required this.selectionAnimation,
    this.selectionMode = SelectionMode.replace,
    this.brushShape = BrushShape.square,
    this.pixelPerfect = false,
    this.showBrushOutline = true,
    this.tileGridSize = 0,
    this.useCustomCursors = true,
    this.rightClickAction = RightClickAction.eyedropper,
    this.secondaryColor = const Color(0xFFFFFFFF),
    required this.gridWidth,
    required this.gridHeight,
    required this.imageResolver,
    this.backgroundOpacity = 0.3,
    this.backgroundScale = 1.0,
    this.backgroundOffset = Offset.zero,
    this.checkerboardStyle = CheckerboardStyle.solid,
    this.checkerboardSize = 8,
    this.eventStream,
    this.onSelectionChanged,
    this.onMoveSelection,
    this.onSelectionResize,
    this.onSelectionRotate,
    this.onTransformStart,
    this.onTransformEnd,
    this.onAnchorChanged,
    this.onAnchorChangeEnd,
  });

  final PixelCanvasHostRuntime runtime;
  final int width;
  final int height;
  final Layer currentLayer;
  final PixelTool currentTool;
  final Color currentColor;
  final int brushSize;
  final int sprayIntensity;
  final PixelModifier modifier;
  final MirrorAxis mirrorAxis;
  final double mirrorAxisOffset;
  final SelectionState? selectionState;
  final Animation<double> selectionAnimation;
  final SelectionMode selectionMode;
  final BrushShape brushShape;
  final bool pixelPerfect;
  final bool showBrushOutline;
  final int tileGridSize;
  final bool useCustomCursors;
  final RightClickAction rightClickAction;
  final Color secondaryColor;
  final int gridWidth;
  final int gridHeight;
  final PixelCanvasSurfaceImageResolver imageResolver;
  final double backgroundOpacity;
  final double backgroundScale;
  final Offset backgroundOffset;
  final CheckerboardStyle checkerboardStyle;
  final int checkerboardSize;
  final Stream<PixelDrawEvent>? eventStream;
  final Function(SelectionRegion?)? onSelectionChanged;
  final Function(Offset)? onMoveSelection;
  final Function(SelectionRegion, SelectionRegion, Rect, Offset?)? onSelectionResize;
  final Function(SelectionRegion, SelectionRegion, double, Offset?)? onSelectionRotate;
  final Function(SelectionRegion)? onTransformStart;
  final VoidCallback? onTransformEnd;
  final Function(Offset)? onAnchorChanged;
  final VoidCallback? onAnchorChangeEnd;

  @override
  Widget build(BuildContext context) {
    final config = PixelCanvasWidgetBindings.buildRuntimeConfig(
      width: width,
      height: height,
      currentLayer: currentLayer,
      currentTool: currentTool,
      currentColor: currentColor,
      brushSize: brushSize,
      sprayIntensity: sprayIntensity,
      modifier: modifier,
      mirrorAxis: mirrorAxis,
      mirrorAxisOffset: mirrorAxisOffset,
      selectionState: selectionState,
      selectionAnimation: selectionAnimation,
      selectionMode: selectionMode,
      brushShape: brushShape,
      pixelPerfect: pixelPerfect,
      showBrushOutline: showBrushOutline,
      tileGridSize: tileGridSize,
      useCustomCursors: useCustomCursors,
      rightClickAction: rightClickAction,
      secondaryColor: secondaryColor,
      onSelectionChanged: onSelectionChanged,
      onMoveSelection: onMoveSelection,
      onSelectionResize: onSelectionResize,
      onSelectionRotate: onSelectionRotate,
      onTransformStart: onTransformStart,
      onTransformEnd: onTransformEnd,
      onAnchorChanged: onAnchorChanged,
      onAnchorChangeEnd: onAnchorChangeEnd,
    );

    return RepaintBoundary(
      child: PixelCanvasRenderLayer(
        controller: runtime.controller,
        cacheManager: runtime.cacheManager,
        gestureHandler: runtime.gestureHandler,
        toolManager: runtime.toolManager,
        config: config,
        gridWidth: gridWidth,
        gridHeight: gridHeight,
        imageResolver: imageResolver,
        backgroundOpacity: backgroundOpacity,
        backgroundScale: backgroundScale,
        backgroundOffset: backgroundOffset,
        checkerboardStyle: checkerboardStyle,
        checkerboardSize: checkerboardSize,
        eventStream: eventStream,
      ),
    );
  }
}
