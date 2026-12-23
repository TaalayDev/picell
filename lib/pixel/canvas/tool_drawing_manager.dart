import 'dart:math';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:picell/pixel/tools/eraser_tool.dart';

import '../../data/models/selection_region.dart';
import '../services/selection_service.dart';
import '../tools.dart';
import '../tools/fill_tool.dart';
import '../tools/pencil_tool.dart';
import '../tools/selection_tools.dart';
import '../tools/eyedropper_tool.dart';
import '../tools/pen_tool.dart';
import '../tools/shape_tool.dart';
import '../tools/shape_util.dart';
import '../tools/smart_selection_tool.dart';
import '../pixel_point.dart';
import '../tools/curve_tool.dart';
import '../tools/spray_tool.dart';
import '../tools/gradient_tool.dart';
import '../tools/texture_brush_tool.dart';
import 'canvas_controller.dart';

/// Manages tool-specific drawing operations with pixel-perfect generation.
class ToolDrawingManager {
  final int width;
  final int height;
  final Function(Color)? onColorPicked;

  /// Fired during drag to show live selection preview (local controller only).
  final Function(SelectionRegion?)? onSelectionChanged;

  /// Fired on drag release to confirm the final selection (updates provider).
  final Function(SelectionRegion?)? onSelectionEnd;

  /// Fired on every lasso point update (screen-space points + drawing flag).
  final Function(List<Offset>, bool)? onLassoUpdate;
  final void Function(Offset start, Offset end)? onGradientPreview;
  final void Function(Offset startPx, Offset endPx)? onGradientApply;
  final VoidCallback? onGradientClear;
  final VoidCallback? onGradientCancel;

  /// Viewport zoom, so gradient handles are grabbable at any zoom level.
  final double Function()? gradientZoomLevel;

  late final SelectionService _selectionService;
  late final ShapeUtils _shapeUtils;

  // Current selection for filtering drawing operations
  SelectionRegion? _currentSelection;

  late final FillTool _fillTool;
  late final PencilTool _pencilTool;
  late final PenTool _penTool;
  late final EraserTool _eraserTool;
  late final CurveTool _curveTool;
  late final LineTool _lineTool;
  late final RectangleTool _rectangleTool;
  late final OvalToolBresenham _circleTool;

  // Selection tools (new implementation)
  late final RectSelectionTool _rectSelectionTool;
  late final EllipseSelectionTool _ellipseSelectionTool;
  late final LassoSelectionTool _lassoSelectionTool;
  late final SmartSelectionTool _smartSelectionTool;

  late final EyedropperTool _eyedropperTool;
  late final SprayTool _sprayTool;

  // Extra shape tools
  late final HeartTool _heartTool;
  late final DiamondTool _diamondTool;
  late final ArrowTool _arrowTool;
  late final HexagonTool _hexagonTool;
  late final LightningTool _lightningTool;
  late final CrossTool _crossTool;
  late final TriangleTool _triangleTool;
  late final SpiralTool _spiralTool;
  late final CloudTool _cloudTool;

  late final GradientTool _gradientTool;

  // Texture tools
  TextureBrushTool? _currentTextureBrush;
  int? _selectedTextureId;
  BlendMode _textureBlendMode = BlendMode.srcOver;
  TextureBrushMode _textureMode = TextureBrushMode.brush;
  TextureFillMode _textureFillMode = TextureFillMode.tile;
  double _textureSpacingMultiplier = 1.0;

  final _random = Random();

  bool get isCurveActive => _curveTool.hasStartPoint;
  bool get isCurveDefining => _curveTool.isDefiningCurve;
  Offset? get curveStartPoint => _curveTool.startPoint;
  Offset? get curveEndPoint => _curveTool.endPoint;
  Offset? get curveControlPoint => _curveTool.controlPoint;

  List<Offset> get lassoPreviewPoints => _lassoSelectionTool.previewPoints;
  bool get isDrawingLasso => _lassoSelectionTool.isDrawing;

  // Texture brush getters
  TextureBrushTool? get currentTextureBrush => _currentTextureBrush;
  int? get selectedTextureId => _selectedTextureId;
  BlendMode get textureBlendMode => _textureBlendMode;

  ToolDrawingManager({
    required this.width,
    required this.height,
    this.onColorPicked,
    this.onSelectionChanged,
    this.onSelectionEnd,
    this.onLassoUpdate,
    this.onGradientPreview,
    this.onGradientApply,
    this.onGradientClear,
    this.onGradientCancel,
    this.gradientZoomLevel,
  }) {
    _initializeTools();
  }

  void setCurrentSelection(SelectionRegion? selection) {
    _currentSelection = selection;
  }

  /// Updates magic-wand behavior from editor settings.
  void setWandOptions({required int tolerance, required bool contiguous}) {
    _smartSelectionTool
      ..tolerance = tolerance
      ..contiguous = contiguous;
  }

  // ── Selection combine gestures (add/subtract) ──
  //
  // Captured once at pointer-down; the tool draws its new shape normally and
  // the combine with the base region happens at confirm time via
  // [resolveSelectionGesture]. Live preview intentionally shows only the new
  // shape — combining per pointer-move would rebuild the marching-ants dash
  // cache every frame.
  SelectionMode _activeGestureMode = SelectionMode.replace;
  SelectionRegion? _gestureBaseRegion;

  /// True while an add/subtract gesture is in flight (queried before
  /// [resolveSelectionGesture], which resets the state).
  bool get hasActiveCombineGesture => _gestureBaseRegion != null;

  void beginSelectionGesture(SelectionMode mode, SelectionRegion? base) {
    _activeGestureMode = mode;
    _gestureBaseRegion = mode == SelectionMode.replace ? null : base;
  }

  void cancelSelectionGesture() {
    _activeGestureMode = SelectionMode.replace;
    _gestureBaseRegion = null;
  }

  /// Cancels an interrupted lasso and clears its live preview.
  void cancelLassoGesture() {
    _lassoSelectionTool.cancel();
  }

  /// Combines [newRegion] with the base region captured at gesture start and
  /// resets the gesture state. Returns null when the result is empty (e.g.
  /// everything was subtracted) — callers should clear the selection.
  SelectionRegion? resolveSelectionGesture(SelectionRegion? newRegion) {
    final mode = _activeGestureMode;
    final base = _gestureBaseRegion;
    cancelSelectionGesture();

    if (newRegion == null || newRegion.bounds == Rect.zero) {
      // Degenerate new shape: replace clears as before; add, subtract and
      // intersect keep the existing selection untouched.
      return mode == SelectionMode.replace ? newRegion : base;
    }
    if (mode == SelectionMode.replace || base == null) {
      return newRegion;
    }

    final combined = base.combine(newRegion, mode);
    if (combined.bounds.isEmpty) return null;
    return combined;
  }

  void _initializeTools() {
    _selectionService = SelectionService(width: width, height: height);

    _shapeUtils = ShapeUtils(width: width, height: height);

    _fillTool = FillTool();
    _pencilTool = PencilTool();
    _penTool = PenTool();
    _eraserTool = EraserTool();
    _curveTool = CurveTool();
    _lineTool = LineTool();
    _rectangleTool = RectangleTool();
    _circleTool = OvalToolBresenham();

    // New selection tools
    _rectSelectionTool = RectSelectionTool(
      selectionService: _selectionService,
      onPreview: onSelectionChanged,
      onConfirm: onSelectionEnd,
    );
    _ellipseSelectionTool = EllipseSelectionTool(
      selectionService: _selectionService,
      onPreview: onSelectionChanged,
      onConfirm: onSelectionEnd,
    );
    _lassoSelectionTool = LassoSelectionTool(
      selectionService: _selectionService,
      onConfirm: onSelectionEnd,
      onLassoUpdate: onLassoUpdate,
    );
    _smartSelectionTool = SmartSelectionTool(selectionService: _selectionService, onSelectionEnd: onSelectionEnd);

    _eyedropperTool = EyedropperTool(onColorPicked: (color) => onColorPicked?.call(color));
    _sprayTool = SprayTool();
    _gradientTool = GradientTool(
      onGradientPreview: onGradientPreview ?? (_, __) {},
      onGradientApply: onGradientApply ?? (_, __) {},
      onGradientClear: onGradientClear ?? () {},
      onGradientCancel: onGradientCancel,
      zoomLevel: gradientZoomLevel,
    );

    _heartTool = HeartTool();
    _diamondTool = DiamondTool();
    _arrowTool = ArrowTool();
    _hexagonTool = HexagonTool();
    _lightningTool = LightningTool();
    _crossTool = CrossTool();
    _triangleTool = TriangleTool();
    _spiralTool = SpiralTool();
    _cloudTool = CloudTool();
  }

  Tool _getTool(PixelTool toolType) {
    return switch (toolType) {
      PixelTool.pencil => _pencilTool,
      PixelTool.pen => _penTool,
      PixelTool.eraser => _eraserTool,
      PixelTool.curve => _curveTool,
      PixelTool.line => _lineTool,
      PixelTool.rectangle => _rectangleTool,
      PixelTool.circle => _circleTool,
      PixelTool.fill => _fillTool,
      PixelTool.gradient => _gradientTool,
      PixelTool.select => _rectSelectionTool,
      PixelTool.ellipseSelect => _ellipseSelectionTool,
      PixelTool.lasso => _lassoSelectionTool,
      PixelTool.smartSelect => _smartSelectionTool,
      PixelTool.eyedropper => _eyedropperTool,
      PixelTool.sprayPaint => _sprayTool,
      PixelTool.heart => _heartTool,
      PixelTool.diamond => _diamondTool,
      PixelTool.arrow => _arrowTool,
      PixelTool.hexagon => _hexagonTool,
      PixelTool.lightning => _lightningTool,
      PixelTool.cross => _crossTool,
      PixelTool.triangle => _triangleTool,
      PixelTool.spiral => _spiralTool,
      PixelTool.cloud => _cloudTool,
      PixelTool.textureBrush => _currentTextureBrush ?? _pencilTool,
      PixelTool.textureFill => _currentTextureBrush ?? _pencilTool,
      _ => _pencilTool,
    };
  }

  /// MARK: Gradient Tool Methods

  /// Whether a released gradient is waiting for commit or cancel.
  bool get hasPendingGradient => _gradientTool.hasPendingGradient;
  bool get isGradientActive => _gradientTool.isActive;

  /// Bakes the pending gradient in (Enter, tool switch).
  bool commitGradient() => _gradientTool.commit();

  /// Drops the pending gradient (Esc).
  bool cancelGradient() => _gradientTool.cancel();

  /// Aborts an in-progress gradient drag, restoring the previous pending one.
  void cancelGradientDrag() => _gradientTool.cancelDrag();

  /// Re-renders the pending gradient preview after the layer changed.
  void refreshGradient() => _gradientTool.refresh();

  void handleTap(PixelTool toolType, PixelDrawDetails details) {
    final tool = _getTool(toolType);
    tool.onStart(details);
  }

  void startDrawing(PixelTool toolType, PixelDrawDetails details) {
    final tool = _getTool(toolType);
    tool.onStart(details);
  }

  void continueDrawing(PixelTool toolType, PixelDrawDetails details) {
    final tool = _getTool(toolType);
    tool.onMove(details);
  }

  void continueFreehand(PixelTool tool, List<PixelDrawDetails> samples) {
    if (tool == PixelTool.pencil) {
      _pencilTool.moveBatch(samples);
    } else {
      assert(tool == PixelTool.eraser);
      _eraserTool.moveBatch(samples);
    }
  }

  void endDrawing(PixelTool toolType, PixelDrawDetails details) {
    final tool = _getTool(toolType);
    tool.onEnd(details);
  }

  /// MARK: Texture Brush Tool Methods
  Future<bool> setTextureBrush({
    int? textureId,
    String? textureName,
    BlendMode? blendMode,
    TextureBrushMode? mode,
    TextureFillMode? fillMode,
    double? spacingMultiplier,
  }) async {
    try {
      _selectedTextureId = textureId;
      _textureBlendMode = blendMode ?? _textureBlendMode;
      _textureMode = mode ?? _textureMode;
      _textureFillMode = fillMode ?? _textureFillMode;
      _textureSpacingMultiplier = spacingMultiplier ?? _textureSpacingMultiplier;

      _currentTextureBrush = await TextureManager().createTextureBrush(
        textureId: textureId,
        textureName: textureName,
        blendMode: _textureBlendMode,
        mode: _textureMode,
        fillMode: _textureFillMode,
        spacingMultiplier: _textureSpacingMultiplier,
      );

      return _currentTextureBrush != null;
    } catch (e) {
      print('Error setting texture brush: $e');
      _currentTextureBrush = null;
      return false;
    }
  }

  void setTextureBlendMode(BlendMode blendMode) {
    _textureBlendMode = blendMode;
    if (_selectedTextureId != null) {
      setTextureBrush(textureId: _selectedTextureId, blendMode: blendMode);
    }
  }

  void setTextureFill(bool isFill) {
    setTextureBrush(
      mode: isFill ? TextureBrushMode.fill : TextureBrushMode.brush,
      spacingMultiplier: _textureSpacingMultiplier,
      fillMode: TextureFillMode.stretch,
    );
  }

  void clearTextureBrush() {
    _currentTextureBrush = null;
    _selectedTextureId = null;
  }

  /// MARK: Curve Tool
  void handleCurveTap(PixelDrawDetails details, PixelCanvasController controller) {
    _curveTool.onStart(details);

    if (_curveTool.hasStartPoint && _curveTool.hasEndPoint) {
      controller.setCurvePoints(_curveTool.startPoint, _curveTool.endPoint, _curveTool.controlPoint);
    }
  }

  void handleCurveMove(PixelDrawDetails details, PixelCanvasController controller) {
    if (_curveTool.isDefiningCurve) {
      _curveTool.onMove(details);

      controller.setCurvePoints(_curveTool.startPoint, _curveTool.endPoint, details.position);
    }
  }

  /// Commits the curve at the current control point (used for drag-release
  /// commit on touch where there's no hover phase).
  void commitCurve(PixelDrawDetails details) {
    _curveTool.commit(details);
  }

  void resetCurveTool() {
    _curveTool = CurveTool();
  }

  /// MARK: Pen Tool
  void handlePenTap(PixelDrawDetails details, PixelCanvasController controller, {VoidCallback? onPathClosed}) {
    final position = details.position;
    final penPoints = List<Offset>.from(controller.penPoints);
    const closeThreshold = 10.0;

    if (penPoints.isNotEmpty) {
      final startPoint = penPoints[0];
      if ((position - startPoint).distance <= closeThreshold) {
        penPoints.add(startPoint);
        _finalizePenPath(penPoints, details, controller, close: true);
        onPathClosed?.call();
      } else {
        penPoints.add(position);
        controller.setPenPoints(penPoints);
        _updatePenPathPreview(penPoints, details, controller);
      }
    } else {
      penPoints.add(position);
      controller.setPenPoints(penPoints);
      controller.setDrawingPenPath(true);
      _updatePenPathPreview(penPoints, details, controller);
    }
  }

  void _updatePenPathPreview(List<Offset> penPoints, PixelDrawDetails details, PixelCanvasController controller) {
    if (penPoints.length < 2) {
      final pixelPos = details.pixelPosition;
      if (_isValidPoint(pixelPos.x, pixelPos.y)) {
        final pixels = [PixelPoint(pixelPos.x, pixelPos.y, color: details.color.value)];
        controller.setPreviewPixels(pixels);
      }
      return;
    }

    final pixels = _shapeUtils.getPenPathPixels(penPoints, close: false, size: details.size);

    final coloredPixels = pixels.map((point) {
      return PixelPoint(point.x, point.y, color: details.color.value);
    }).toList();

    controller.setPreviewPixels(coloredPixels);
  }

  void _finalizePenPath(
    List<Offset> penPoints,
    PixelDrawDetails details,
    PixelCanvasController controller, {
    bool close = true,
  }) {
    if (penPoints.length > 1) {
      final pixels = _shapeUtils.getPenPathPixels(penPoints, close: close, size: details.size);

      final coloredPixels = pixels.map((point) {
        return PixelPoint(point.x, point.y, color: details.color.value);
      }).toList();

      controller.setPreviewPixels(coloredPixels);
    }

    controller.setPenPoints([]);
    controller.setDrawingPenPath(false);
  }

  void closePenPath(PixelCanvasController controller, PixelDrawDetails details, {bool close = true}) {
    final penPoints = List<Offset>.from(controller.penPoints);
    if (penPoints.isNotEmpty && controller.isDrawingPenPath) {
      _finalizePenPath(penPoints, details, controller, close: close);
    }
  }

  // MARK: Selection helpers

  List<PixelPoint<int>> filterPointsBySelection(List<PixelPoint<int>> pixels) {
    if (_currentSelection == null) return pixels;
    final sel = _currentSelection!;
    return pixels.where((point) => sel.contains(point.x, point.y)).toList();
  }

  List<PixelPoint<int>> applyModifier(PixelPoint<int> pixel, Modifier? modifier) {
    if (modifier == null) return [pixel];

    final modifiedPixels = modifier.apply(pixel, width, height);
    return [pixel] +
        modifiedPixels.where((point) {
          return point.x >= 0 &&
              point.x < width &&
              point.y >= 0 &&
              point.y < height &&
              (_currentSelection == null || _currentSelection!.contains(point.x, point.y));
        }).toList();
  }

  List<PixelPoint<int>> generateBrushStroke(
    Offset startPos,
    Offset endPos,
    int brushSize,
    Color color,
    Size canvasSize,
  ) {
    final pixelWidth = canvasSize.width / width;
    final pixelHeight = canvasSize.height / height;

    final startX = (startPos.dx / pixelWidth).floor();
    final startY = (startPos.dy / pixelHeight).floor();
    final endX = (endPos.dx / pixelWidth).floor();
    final endY = (endPos.dy / pixelHeight).floor();

    final List<PixelPoint<int>> pixels = [];

    final linePoints = _shapeUtils.getLinePoints(startX, startY, endX, endY);

    for (final point in linePoints) {
      final brushPixels = _shapeUtils.getBrushPixels(point.x, point.y, brushSize);
      pixels.addAll(brushPixels.map((p) => PixelPoint(p.x, p.y, color: color.value)));
    }

    return filterPointsBySelection(pixels);
  }

  List<PixelPoint<int>> generateSprayPixels(
    Offset position,
    int brushSize,
    int intensity,
    Color color,
    Size canvasSize,
  ) {
    final pixelWidth = canvasSize.width / width;
    final pixelHeight = canvasSize.height / height;

    final x = (position.dx / pixelWidth).floor();
    final y = (position.dy / pixelHeight).floor();

    final List<PixelPoint<int>> pixels = [];
    final radius = brushSize.toDouble();

    for (int i = 0; i < intensity; i++) {
      final angle = _random.nextDouble() * 2 * pi;
      final distance = sqrt(_random.nextDouble()) * radius;

      final offsetX = (distance * cos(angle)).round();
      final offsetY = (distance * sin(angle)).round();

      final px = x + offsetX;
      final py = y + offsetY;

      if (_isValidPoint(px, py)) {
        pixels.add(PixelPoint(px, py, color: color.value));
      }
    }

    return filterPointsBySelection(pixels);
  }

  List<PixelPoint<int>> generateShapePreview(
    PixelTool tool,
    Offset startPos,
    Offset currentPos,
    Color color,
    Size canvasSize,
  ) {
    final pixelWidth = canvasSize.width / width;
    final pixelHeight = canvasSize.height / height;

    final startX = (startPos.dx / pixelWidth).floor();
    final startY = (startPos.dy / pixelHeight).floor();
    final currentX = (currentPos.dx / pixelWidth).floor();
    final currentY = (currentPos.dy / pixelHeight).floor();

    List<PixelPoint<int>> shapePixels = [];

    switch (tool) {
      case PixelTool.line:
        shapePixels = _shapeUtils.getLinePixels(startX, startY, currentX, currentY);
        break;
      case PixelTool.rectangle:
        shapePixels = _shapeUtils.getRectanglePixels(startX, startY, currentX, currentY);
        break;
      case PixelTool.circle:
        shapePixels = _shapeUtils.getCirclePixels(startX, startY, currentX, currentY);
        break;
      default:
        break;
    }

    return filterPointsBySelection(shapePixels.map((p) => PixelPoint(p.x, p.y, color: color.value)).toList());
  }

  bool _isValidPoint(int x, int y) {
    return x >= 0 && x < width && y >= 0 && y < height;
  }
}
