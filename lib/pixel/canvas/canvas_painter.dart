import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../data.dart';
import '../../data/models/selection_region.dart';
import '../pixel_point.dart';
import '../tools.dart';
import '../tools/mirror_modifier.dart';
import 'canvas_controller.dart';
import 'canvas_quad_vertices_buffer.dart';
import 'canvas_runtime_config.dart';
import 'layer_cache_manager.dart';
import 'selection_handle_geometry.dart';
import 'stroke_cell_order.dart';

/// Paint delegate for rendering the pixel canvas scene.
class PixelCanvasPaintDelegate {
  static final Paint _srcOverVerticesPaint = Paint();
  static final Paint _clearVerticesPaint = Paint()..blendMode = BlendMode.clear;
  static const int _opaqueHoverAlpha = 0x99;
  static final int _eraserHoverColorValue =
      Colors.red.withValues(alpha: 0.4).toARGB32();

  PixelCanvasController _controller;
  LayerCacheManager _cacheManager;
  PixelCanvasRuntimeConfig _config;
  PixelCanvasQuadVerticesBuffer _quadVerticesBuffer;
  // Limit retained vertices by actual geometry, so compact wide strokes
  // can span many more cells without increasing the memory budget.
  static const _chunkSize = 4096;
  static const _maxQuads = 131072;
  int _cachedQuads = 0;
  late final _cellOrder = StrokeCellOrder(_chunkSize);
  final _strokeChunks = <ui.Vertices?>[];
  Object? _geometry;
  Size? _cellSize;

  void clearStrokeGeometry() {
    for (final chunk in _strokeChunks) {
      chunk?.dispose();
    }
    _strokeChunks.clear();
    _cachedQuads = 0;
    _geometry = null;
  }

  final Paint _layerSavePaint = Paint();
  final Paint _imagePaint = Paint();
  final Paint _hoverBorderPaint = Paint()..style = PaintingStyle.stroke;
  final Paint _gradientGuideOutlinePaint = Paint()
    ..style = PaintingStyle.stroke
    ..color = Colors.black.withValues(alpha: 0.6);
  final Paint _gradientGuidePaint = Paint()
    ..style = PaintingStyle.stroke
    ..color = Colors.white;
  final Paint _gradientHandleFillPaint = Paint()..style = PaintingStyle.fill;
  final Paint _selectionOutlineBackgroundPaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.5
    ..color = Colors.black;
  final Paint _selectionOutlineDashPaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.0
    ..color = Colors.white;
  final Paint _handleShadowPaint = Paint()
    ..color = Colors.black.withValues(alpha: 0.2)
    ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);
  final Paint _handleFillPaint = Paint()..style = PaintingStyle.fill;
  final Paint _handleBorderPaint = Paint()..style = PaintingStyle.stroke;
  final Paint _penStrokePaint = Paint()
    ..style = PaintingStyle.stroke
    ..color = Colors.red;
  final Paint _penPointPaint = Paint()
    ..style = PaintingStyle.fill
    ..color = Colors.red;
  final Paint _penCloseIndicatorPaint = Paint()
    ..style = PaintingStyle.stroke
    ..color = Colors.green;
  final Paint _lassoStrokePaint = Paint()..style = PaintingStyle.stroke;
  final Paint _lassoPointPaint = Paint()..style = PaintingStyle.fill;
  final Paint _lassoCloseLinePaint = Paint()..style = PaintingStyle.stroke;
  final Paint _lassoCloseFillPaint = Paint()..style = PaintingStyle.fill;
  final Paint _curveGuidePaint = Paint()..style = PaintingStyle.stroke;
  final Paint _curvePointPaint = Paint()..style = PaintingStyle.fill;
  final Paint _curveControlPaint = Paint()..style = PaintingStyle.fill;
  final Paint _curveControlLinePaint = Paint()..style = PaintingStyle.stroke;
  final Paint _curvePreviewPaint = Paint()..style = PaintingStyle.stroke;
  final Path _penPath = Path();
  final Path _lassoPath = Path();
  final Path _curvePath = Path();
  final Float64List _selectionScaleTransform = Float64List(16);

  // Marching-ants dash cache: the dash geometry is precomputed into a few
  // quantized phase variants when the selection or zoom changes, so the
  // per-frame cost is two drawPath calls instead of Path.computeMetrics()
  // plus dash extraction on every tick.
  static const int _dashPhaseSteps = 10;
  SelectionRegion? _cachedDashRegion;
  double _cachedDashPixelWidth = 0;
  double _cachedDashPixelHeight = 0;
  Path? _cachedScaledSelectionPath;
  List<Path>? _cachedDashPhases;

  PixelCanvasController get controller => _controller;
  LayerCacheManager get cacheManager => _cacheManager;
  PixelCanvasRuntimeConfig get config => _config;
  PixelCanvasQuadVerticesBuffer get quadVerticesBuffer => _quadVerticesBuffer;

  int get width => _config.width;
  int get height => _config.height;
  PixelTool get currentTool => _config.currentTool;
  Color get currentColor => _config.currentColor;
  bool get showSelectionMoveHandle => _config.showSelectionMoveHandle;
  bool get showSelectionTransformHandles =>
      _config.showSelectionTransformHandles;
  bool get showSelectionAnchorHandle => _config.showSelectionAnchorHandle;
  Offset? get selectionAnchorPoint => _config.selectionAnchorPoint;
  double get selectionAnimationValue =>
      _config.selectionAnimation?.value ?? 0.0;

  PixelCanvasPaintDelegate({
    required PixelCanvasController controller,
    required LayerCacheManager cacheManager,
    required PixelCanvasRuntimeConfig config,
    required PixelCanvasQuadVerticesBuffer quadVerticesBuffer,
  })  : _controller = controller,
        _cacheManager = cacheManager,
        _config = config,
        _quadVerticesBuffer = quadVerticesBuffer;

  void update({
    PixelCanvasController? controller,
    LayerCacheManager? cacheManager,
    PixelCanvasRuntimeConfig? config,
    PixelCanvasQuadVerticesBuffer? quadVerticesBuffer,
  }) {
    _controller = controller ?? _controller;
    _cacheManager = cacheManager ?? _cacheManager;
    _config = config ?? _config;
    _quadVerticesBuffer = quadVerticesBuffer ?? _quadVerticesBuffer;
  }

  void paint(Canvas canvas, Size size) {
    final pixelWidth = size.width / width;
    final pixelHeight = size.height / height;

    final cellSize = Size(pixelWidth, pixelHeight);
    if (!identical(_geometry, controller.strokeGeometry) || _cellSize != cellSize) {
      clearStrokeGeometry();
      _geometry = controller.strokeGeometry;
      _cellSize = cellSize;
    }

    _drawLayers(canvas, size, pixelWidth, pixelHeight);
    _drawTileGrid(canvas, size, pixelWidth, pixelHeight);
    _drawSymmetryGuide(canvas, size);

    // _drawSelectionRect(canvas, pixelWidth, pixelHeight);
    _drawGradientGuide(canvas, pixelWidth, pixelHeight);
    _drawPenPath(canvas);
    _drawCurveGuides(canvas, size);
    _drawLassoPath(canvas, size);

    if (controller.previewPixels.isEmpty &&
        controller.livePreviewImage == null) {
      _drawHoverPreview(canvas, size, pixelWidth, pixelHeight);
    }

    _drawSelectionOutline(canvas, pixelWidth, pixelHeight);
    _drawSelectionHandles(canvas, pixelWidth, pixelHeight);
  }

  void _drawLayers(
      Canvas canvas, Size size, double pixelWidth, double pixelHeight) {
    final canvasRect = Offset.zero & size;

    for (int i = 0; i < controller.layers.length; i++) {
      final layer = controller.layers[i];

      if (!layer.isVisible || layer.opacity == 0) continue;
      final isCurrentLayer = i == controller.currentLayerIndex;

      final bool needsSaveLayer =
          _needsLayerSaveLayer(layerIndex: i, layer: layer);
      if (needsSaveLayer) {
        _layerSavePaint
          ..color = Colors.white.withValues(alpha: layer.opacity)
          ..blendMode = layer.blendMode.uiBlendMode;
        canvas.saveLayer(canvasRect, _layerSavePaint);
      }

      final gradientPreview =
          isCurrentLayer ? controller.gradientPreviewImage : null;
      if (gradientPreview != null) {
        _drawCachedLayer(canvas, gradientPreview, canvasRect);
      } else if (isCurrentLayer && controller.hasLivePreviewImage) {
        _drawCachedLayer(canvas, controller.livePreviewImage!, canvasRect);
      } else {
        final cachedImage = cacheManager.getLayerImage(layer.layerId);

        if (cachedImage != null) {
          _drawCachedLayer(canvas, cachedImage, canvasRect);
        } else {
          _drawLayerPixels(canvas, layer, pixelWidth, pixelHeight);
        }
      }

      if (isCurrentLayer &&
          controller.pendingPreviewStart < controller.previewPixels.length) {
        _drawPreviewPixels(canvas, size, pixelWidth, pixelHeight);
      }

      // Clipping mask: restrict this layer's alpha to the nearest non-clipped
      // visible base layer beneath it.
      if (layer.clippingMask) {
        final baseLayer = _findClippingBaseLayer(i);
        if (baseLayer != null) {
          final maskPaint = Paint()..blendMode = BlendMode.dstIn;
          canvas.saveLayer(canvasRect, maskPaint);
          final baseImage = cacheManager.getLayerImage(baseLayer.layerId);
          if (baseImage != null) {
            _drawCachedLayer(canvas, baseImage, canvasRect);
          } else {
            _drawLayerPixels(canvas, baseLayer, pixelWidth, pixelHeight);
          }
          canvas.restore();
        }
      }

      if (needsSaveLayer) {
        canvas.restore();
      }
    }
  }

  Layer? _findClippingBaseLayer(int index) {
    for (int j = index - 1; j >= 0; j--) {
      final candidate = controller.layers[j];
      if (!candidate.clippingMask) {
        return candidate.isVisible && candidate.opacity > 0 ? candidate : null;
      }
    }
    return null;
  }

  bool _needsLayerSaveLayer({required int layerIndex, required Layer layer}) {
    if (layer.opacity < 1.0 ||
        layer.blendMode != LayerBlendMode.normal ||
        layer.clippingMask) {
      return true;
    }

    final isCurrentLayer = layerIndex == controller.currentLayerIndex;
    if (!isCurrentLayer) {
      return false;
    }

    // Eraser preview uses BlendMode.clear. Isolate only the current layer so
    // clearing reveals lower layers instead of punching through the whole scene.
    return currentTool == PixelTool.eraser &&
        controller.previewPixels.isNotEmpty;
  }

  void _drawCachedLayer(Canvas canvas, ui.Image image, Rect canvasRect) {
    final imageRect =
        Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble());

    canvas.drawImageRect(image, imageRect, canvasRect, _imagePaint);
  }

  void _drawLayerPixels(
      Canvas canvas, Layer layer, double pixelWidth, double pixelHeight) {
    final processedPixels = layer.processedPixels(width, height);
    quadVerticesBuffer.reset();

    for (int y = 0; y < height; y++) {
      for (int x = 0; x < width; x++) {
        final index = y * width + x;
        if (index >= processedPixels.length) continue;

        final colorValue = processedPixels[index];
        if (colorValue == 0) continue; // Skip transparent/empty

        if ((colorValue & 0xFF000000) == 0) continue;

        final left = x * pixelWidth;
        final top = y * pixelHeight;
        final right = left + pixelWidth;
        final bottom = top + pixelHeight;

        if (quadVerticesBuffer.isFull) {
          _drawBufferedVertices(canvas, BlendMode.srcOver);
        }
        quadVerticesBuffer.addQuad(
            left: left,
            top: top,
            right: right,
            bottom: bottom,
            colorValue: colorValue);
      }
    }

    _drawBufferedVertices(canvas, BlendMode.srcOver);
  }

  void _drawPreviewPixels(
      Canvas canvas, Size size, double pixelWidth, double pixelHeight) {
    final previewPixels = controller.previewPixels;
    if (previewPixels.isEmpty) return;

    _drawPixelsAsVertices(canvas, previewPixels, pixelWidth, pixelHeight);
  }

  void _drawPixelsAsVertices(Canvas canvas, List<PixelPoint<int>> pixels,
      double pixelWidth, double pixelHeight) {
    final isErasing = controller.currentTool == PixelTool.eraser;
    quadVerticesBuffer.reset();

    final mode = isErasing ? BlendMode.clear : BlendMode.srcOver;
    final paint = isErasing ? _clearVerticesPaint : _srcOverVerticesPaint;
    var start = controller.pendingPreviewStart;
    if (_geometry != null) {
      // Only complete chunks are immutable. Rebuild the partial tip on
      // each paint and invalidate the cache on corner pruning or resize.
      while (_cachedQuads + _chunkSize <= _maxQuads &&
          (_strokeChunks.length + 1) * _chunkSize <= pixels.length) {
        final first = _strokeChunks.length * _chunkSize;
        _cacheRuns(pixels, first, pixelWidth, pixelHeight, isErasing);
        _strokeChunks.add(quadVerticesBuffer.buildVertices());
        quadVerticesBuffer.reset();
      }
      for (final chunk in _strokeChunks) {
        if (chunk != null) canvas.drawVertices(chunk, mode, paint);
      }
      start = _strokeChunks.length * _chunkSize;
    }
    _bufferCells(canvas, pixels, start, pixels.length, pixelWidth, pixelHeight, mode);
    _drawBufferedVertices(canvas, mode);
  }

  // Only completed freehand chunks have unique, immutable cells.
  // Keep the moving tip in input order to avoid sorting it on every frame.
  void _cacheRuns(List<PixelPoint<int>> pixels, int first,
      double pixelWidth, double pixelHeight, bool erasing) {
    final order = _cellOrder.rowMajor(pixels, first, width, height);
    var i = 0;
    while (i < order.length) {
      final start = pixels[first + order[i++]];
      var endX = start.x + 1;
      while (i < order.length) {
        final next = pixels[first + order[i]];
        if (next.y != start.y || next.x != endX || next.color != start.color) {
          break;
        }
        endX++;
        i++;
      }
      if (!erasing && (start.color & 0xFF000000) == 0) continue;
      quadVerticesBuffer.addQuad(
          left: start.x * pixelWidth,
          top: start.y * pixelHeight,
          right: endX * pixelWidth,
          bottom: (start.y + 1) * pixelHeight,
          colorValue: start.color);
      _cachedQuads++;
    }
  }

  void _bufferCells(Canvas canvas, List<PixelPoint<int>> pixels, int start,
      int end, double pixelWidth, double pixelHeight, BlendMode mode) {
    for (var i = start; i < end; i++) {
      final point = pixels[i];
      if (mode != BlendMode.clear && (point.color & 0xFF000000) == 0) continue;
      final left = point.x * pixelWidth;
      final top = point.y * pixelHeight;
      if (quadVerticesBuffer.isFull) _drawBufferedVertices(canvas, mode);
      quadVerticesBuffer.addQuad(
          left: left,
          top: top,
          right: left + pixelWidth,
          bottom: top + pixelHeight,
          colorValue: point.color);
    }
  }

  void _drawHoverPreview(
      Canvas canvas, Size size, double pixelWidth, double pixelHeight) {
    final hoverPixels = controller.hoverPreviewPixels;
    if (hoverPixels.isEmpty) return;

    final isErasing = controller.currentTool == PixelTool.eraser;
    quadVerticesBuffer.reset();

    for (final point in hoverPixels) {
      final hoverColorValue = isErasing
          ? _eraserHoverColorValue
          : (point.color & 0x00FFFFFF) | (_opaqueHoverAlpha << 24);

      final left = point.x * pixelWidth;
      final top = point.y * pixelHeight;
      final right = left + pixelWidth;
      final bottom = top + pixelHeight;

      if (quadVerticesBuffer.isFull) {
        _drawBufferedVertices(canvas, BlendMode.srcOver);
      }
      quadVerticesBuffer.addQuad(
          left: left,
          top: top,
          right: right,
          bottom: bottom,
          colorValue: hoverColorValue);
    }

    if (!quadVerticesBuffer.isEmpty) {
      _drawBufferedVertices(canvas, BlendMode.srcOver);
      // Add a subtle border for better visibility
      _drawHoverBorder(canvas, hoverPixels, pixelWidth, pixelHeight);
    }
  }

  void _drawBufferedVertices(Canvas canvas, BlendMode blendMode) {
    final vertices = quadVerticesBuffer.buildVertices();
    if (vertices == null) {
      return;
    }

    final paint = switch (blendMode) {
      BlendMode.clear => _clearVerticesPaint,
      _ => _srcOverVerticesPaint,
    };
    canvas.drawVertices(vertices, blendMode, paint);
    quadVerticesBuffer.reset();
  }

  void _drawTileGrid(
      Canvas canvas, Size size, double pixelWidth, double pixelHeight) {
    final step = _config.tileGridSize;
    if (step <= 0 || step >= width && step >= height) return;

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0 / controller.zoomLevel
      ..color = Colors.black.withValues(alpha: 0.28);

    for (var x = step; x < width; x += step) {
      final dx = x * pixelWidth;
      canvas.drawLine(Offset(dx, 0), Offset(dx, size.height), paint);
    }
    for (var y = step; y < height; y += step) {
      final dy = y * pixelHeight;
      canvas.drawLine(Offset(0, dy), Offset(size.width, dy), paint);
    }
  }

  void _drawSymmetryGuide(Canvas canvas, Size size) {
    final modifier = _config.modifier;
    if (modifier is! MirrorModifier) return;

    final invZoom = 1.0 / controller.zoomLevel;
    final darkPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8 * invZoom
      ..color = Colors.black.withValues(alpha: 0.45);
    final lightPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0 * invZoom
      ..color = Colors.white.withValues(alpha: 0.9);

    void drawDashedLine(Offset start, Offset end) {
      final total = (end - start).distance;
      final dash = 5.0 * invZoom;
      final gap = 4.0 * invZoom;
      final dir = (end - start) / (total == 0 ? 1 : total);
      for (var d = 0.0; d < total; d += dash + gap) {
        final p1 = start + dir * d;
        final p2 = start + dir * (d + dash).clamp(0.0, total);
        canvas.drawLine(p1, p2, darkPaint);
        canvas.drawLine(p1, p2, lightPaint);
      }
    }

    final axis = modifier.axis;
    final offset = modifier.axisOffset.clamp(0.05, 0.95);
    if (axis == MirrorAxis.vertical || axis == MirrorAxis.both) {
      drawDashedLine(Offset(size.width * offset, 0), Offset(size.width * offset, size.height));
    }
    if (axis == MirrorAxis.horizontal || axis == MirrorAxis.both) {
      drawDashedLine(Offset(0, size.height * offset), Offset(size.width, size.height * offset));
    }
  }

  void _drawHoverBorder(Canvas canvas, List<PixelPoint<int>> hoverPixels,
      double pixelWidth, double pixelHeight) {
    if (hoverPixels.isEmpty) return;

    final invZoom = 1.0 / controller.zoomLevel;
    final cells = <int>{for (final p in hoverPixels) p.y * width + p.x};
    final outlinePath = Path();

    for (final p in hoverPixels) {
      final left = p.x * pixelWidth;
      final top = p.y * pixelHeight;
      final right = left + pixelWidth;
      final bottom = top + pixelHeight;

      if (p.y == 0 || !cells.contains((p.y - 1) * width + p.x)) {
        outlinePath.moveTo(left, top);
        outlinePath.lineTo(right, top);
      }
      if (p.y == height - 1 || !cells.contains((p.y + 1) * width + p.x)) {
        outlinePath.moveTo(left, bottom);
        outlinePath.lineTo(right, bottom);
      }
      if (p.x == 0 || !cells.contains(p.y * width + (p.x - 1))) {
        outlinePath.moveTo(left, top);
        outlinePath.lineTo(left, bottom);
      }
      if (p.x == width - 1 || !cells.contains(p.y * width + (p.x + 1))) {
        outlinePath.moveTo(right, top);
        outlinePath.lineTo(right, bottom);
      }
    }

    _hoverBorderPaint
      ..color = Colors.black.withValues(alpha: 0.65)
      ..strokeWidth = 2.0 * invZoom;
    canvas.drawPath(outlinePath, _hoverBorderPaint);

    _hoverBorderPaint
      ..color = Colors.white.withValues(alpha: 0.92)
      ..strokeWidth = 1.0 * invZoom;
    canvas.drawPath(outlinePath, _hoverBorderPaint);
  }

  /// Start → end guide line with endpoint handles. The gradient itself is
  /// previewed pixel-exact through [PixelCanvasController.gradientPreviewImage].
  void _drawGradientGuide(
      Canvas canvas, double pixelWidth, double pixelHeight) {
    final gradientStart = controller.gradientStart;
    final gradientEnd = controller.gradientEnd;
    if (gradientStart == null || gradientEnd == null) return;

    final start =
        Offset(gradientStart.dx * pixelWidth, gradientStart.dy * pixelHeight);
    final end =
        Offset(gradientEnd.dx * pixelWidth, gradientEnd.dy * pixelHeight);
    final unit = 1.0 / controller.zoomLevel;

    _gradientGuideOutlinePaint.strokeWidth = 3 * unit;
    _gradientGuidePaint.strokeWidth = 1.5 * unit;
    canvas.drawLine(start, end, _gradientGuideOutlinePaint);
    canvas.drawLine(start, end, _gradientGuidePaint);

    for (final (point, color) in [
      (start, currentColor),
      (end, Colors.white),
    ]) {
      _gradientHandleFillPaint.color = color.withValues(alpha: 1);
      canvas.drawCircle(point, 5 * unit, _gradientGuideOutlinePaint);
      canvas.drawCircle(point, 4 * unit, _gradientHandleFillPaint);
      canvas.drawCircle(point, 4 * unit, _gradientGuidePaint);
    }
  }

  void _drawSelectionOutline(
      Canvas canvas, double pixelWidth, double pixelHeight) {
    final SelectionRegion? selectionRegion = controller.currentSelectionRegion;
    if (selectionRegion == null || selectionRegion.bounds == Rect.zero) {
      return;
    }

    _ensureSelectionDashCache(selectionRegion, pixelWidth, pixelHeight);

    canvas.drawPath(
        _cachedScaledSelectionPath!, _selectionOutlineBackgroundPaint);

    final phase =
        (selectionAnimationValue * _dashPhaseSteps).floor() % _dashPhaseSteps;
    canvas.drawPath(_cachedDashPhases![phase], _selectionOutlineDashPaint);
  }

  void _ensureSelectionDashCache(
      SelectionRegion region, double pixelWidth, double pixelHeight) {
    if (identical(region, _cachedDashRegion) &&
        _cachedDashPixelWidth == pixelWidth &&
        _cachedDashPixelHeight == pixelHeight &&
        _cachedDashPhases != null) {
      return;
    }

    _updateSelectionScaleTransform(pixelWidth, pixelHeight);
    final scaledPath = region.path.transform(_selectionScaleTransform);

    const dashLength = 6.0;
    const gapLength = 4.0;
    const totalDash = dashLength + gapLength;

    // PathMetrics is single-pass; materialize once. The PathMetric objects
    // stay valid because the source path is retained in the cache.
    final metrics = scaledPath.computeMetrics().toList();
    final phases = List<Path>.generate(_dashPhaseSteps, (step) {
      final offset = (step / _dashPhaseSteps) * totalDash;
      final dashPath = Path();
      for (final metric in metrics) {
        double distance = -offset;
        while (distance < metric.length) {
          final start = distance.clamp(0.0, metric.length);
          final end = (distance + dashLength).clamp(0.0, metric.length);
          if (end > start) {
            dashPath.addPath(metric.extractPath(start, end), Offset.zero);
          }
          distance += totalDash;
        }
      }
      return dashPath;
    });

    _cachedDashRegion = region;
    _cachedDashPixelWidth = pixelWidth;
    _cachedDashPixelHeight = pixelHeight;
    _cachedScaledSelectionPath = scaledPath;
    _cachedDashPhases = phases;
  }

  void _drawSelectionHandles(
      Canvas canvas, double pixelWidth, double pixelHeight) {
    final SelectionRegion? selectionRegion = controller.currentSelectionRegion;
    if (selectionRegion == null || selectionRegion.bounds == Rect.zero) {
      return;
    }

    final geometry = CanvasSelectionHandleGeometry.compute(
      selectionRegion: selectionRegion,
      canvasSize: Size(pixelWidth * width, pixelHeight * height),
      canvasWidth: width,
      canvasHeight: height,
      showSelectionMoveHandle: showSelectionMoveHandle,
      showSelectionTransformHandles: showSelectionTransformHandles,
      showSelectionAnchorHandle: showSelectionAnchorHandle,
      selectionAnchorPoint: selectionAnchorPoint,
      handleScale: 1.0 / controller.zoomLevel,
    );
    if (geometry == null) {
      return;
    }

    final scale = geometry.handleScale;
    _handleShadowPaint.maskFilter =
        MaskFilter.blur(BlurStyle.normal, 2.0 * scale);
    final radius = geometry.scaledCenterHandleRadius;

    if (showSelectionTransformHandles) {
      for (final position in geometry.transformHandleCenters) {
        _drawSquareHandle(canvas, position, geometry.scaledHandleSize, scale);
      }

      if (geometry.rotationHandleCenter != null) {
        _drawCircleHandle(
          canvas,
          geometry.rotationHandleCenter!,
          radius,
          scale,
          Colors.green.shade300,
        );
      }
    }

    if (showSelectionMoveHandle && geometry.moveHandleCenter != null) {
      _drawCircleHandle(
        canvas,
        geometry.moveHandleCenter!,
        radius,
        scale,
        Colors.blue.shade400,
      );
    }

    if (showSelectionAnchorHandle && geometry.anchorHandleCenter != null) {
      _drawCircleHandle(
        canvas,
        geometry.anchorHandleCenter!,
        radius,
        scale,
        Colors.orange.withValues(alpha: 0.8),
      );
    }
  }

  void _drawSquareHandle(
      Canvas canvas, Offset position, double size, double scale) {
    final rect = Rect.fromCenter(center: position, width: size, height: size);
    final rrect = RRect.fromRectAndRadius(rect, Radius.circular(2.0 * scale));

    canvas.drawRRect(rrect.shift(Offset(0, scale)), _handleShadowPaint);

    _handleFillPaint.color = Colors.white;
    canvas.drawRRect(rrect, _handleFillPaint);

    _handleBorderPaint
      ..color = Colors.blue
      ..strokeWidth = 1.5 * scale;
    canvas.drawRRect(rrect, _handleBorderPaint);
  }

  void _drawCircleHandle(Canvas canvas, Offset center, double radius,
      double scale, Color fillColor) {
    canvas.drawCircle(center + Offset(0, scale), radius, _handleShadowPaint);

    _handleFillPaint.color = fillColor;
    canvas.drawCircle(center, radius, _handleFillPaint);

    _handleBorderPaint
      ..color = Colors.white
      ..strokeWidth = 2.0 * scale;
    canvas.drawCircle(center, radius, _handleBorderPaint);
  }

  void _drawPenPath(Canvas canvas) {
    final penPoints = controller.penPoints;
    if (!controller.isDrawingPenPath || penPoints.isEmpty) return;

    _penStrokePaint.strokeWidth = 1.5 / controller.zoomLevel;
    _penPointPaint.color = Colors.red;
    _penPath.reset();

    if (penPoints.length == 1) {
      // Single point - draw a circle
      canvas.drawCircle(
          penPoints.first, 2.0 / controller.zoomLevel, _penPointPaint);
    } else {
      // Multiple points - draw connected lines
      _penPath.moveTo(penPoints.first.dx, penPoints.first.dy);
      for (int i = 1; i < penPoints.length; i++) {
        _penPath.lineTo(penPoints[i].dx, penPoints[i].dy);
      }

      canvas.drawPath(_penPath, _penStrokePaint);

      // Show closing indicator if near start point
      if (penPoints.length > 2 &&
          (penPoints.last - penPoints.first).distance <= 15) {
        _penCloseIndicatorPaint.strokeWidth = 1.5 / controller.zoomLevel;
        canvas.drawLine(
            penPoints.last, penPoints.first, _penCloseIndicatorPaint);
      }
    }
  }

  void _drawLassoPath(Canvas canvas, Size size) {
    if (!controller.isDrawingLasso || controller.lassoPreviewPoints.isEmpty) {
      return;
    }

    final points = controller.lassoPreviewPoints;

    _lassoStrokePaint
      ..color = Colors.blue.withValues(alpha: 0.8)
      ..strokeWidth = 2.0 / controller.zoomLevel;
    _lassoPointPaint.color = Colors.blue.withValues(alpha: 0.7);
    _lassoCloseLinePaint
      ..color = Colors.green.withValues(alpha: 0.8)
      ..strokeWidth = 2.0 / controller.zoomLevel;
    _lassoCloseFillPaint.color = Colors.green.withValues(alpha: 0.6);

    if (points.length == 1) {
      canvas.drawCircle(points.first, 3.0 / controller.zoomLevel,
          _lassoPointPaint..color = Colors.blue);
    } else {
      _lassoPath
        ..reset()
        ..moveTo(points.first.dx, points.first.dy);
      for (int i = 1; i < points.length; i++) {
        _lassoPath.lineTo(points[i].dx, points[i].dy);
      }
      canvas.drawPath(_lassoPath, _lassoStrokePaint);

      // Closing indicator when near start
      if (points.length > 2 && (points.last - points.first).distance <= 15) {
        canvas.drawLine(points.last, points.first, _lassoCloseLinePaint);
        canvas.drawCircle(
            points.first, 4.0 / controller.zoomLevel, _lassoCloseFillPaint);
      }

      // Dot at each vertex for visibility
      for (final point in points) {
        canvas.drawCircle(point, 1.5 / controller.zoomLevel, _lassoPointPaint);
      }
    }
  }

  void _drawCurveGuides(Canvas canvas, Size size) {
    final curveStart = controller.curveStartPoint;
    final curveEnd = controller.curveEndPoint;
    final curveControl = controller.curveControlPoint;

    if (!controller.isDrawingCurve || curveStart == null) return;

    _curveGuidePaint
      ..color = Colors.blue.withValues(alpha: 0.7)
      ..strokeWidth = 1.5 / controller.zoomLevel;
    _curvePointPaint.color = Colors.blue;
    _curveControlPaint.color = Colors.red;
    _curveControlLinePaint
      ..color = Colors.red.withValues(alpha: 0.5)
      ..strokeWidth = 1.0 / controller.zoomLevel;

    // Draw start point
    canvas.drawCircle(curveStart, 3.0 / controller.zoomLevel, _curvePointPaint);

    // Draw end point if it exists
    if (curveEnd != null) {
      canvas.drawCircle(curveEnd, 3.0 / controller.zoomLevel, _curvePointPaint);

      // Draw line between start and end points
      canvas.drawLine(curveStart, curveEnd, _curveGuidePaint);

      // Draw control point and guides if it exists
      if (curveControl != null) {
        // Draw control point
        canvas.drawCircle(
            curveControl, 4.0 / controller.zoomLevel, _curveControlPaint);

        // Draw control lines
        canvas.drawLine(curveStart, curveControl, _curveControlLinePaint);
        canvas.drawLine(curveEnd, curveControl, _curveControlLinePaint);

        // Draw the actual curve preview
        _drawCurvePreview(canvas, curveStart, curveControl, curveEnd);
      }
    }
  }

  void _drawCurvePreview(
      Canvas canvas, Offset start, Offset control, Offset end) {
    _curvePreviewPaint
      ..color = currentColor.withValues(alpha: 0.8)
      ..strokeWidth = 2.0 / controller.zoomLevel;

    _curvePath
      ..reset()
      ..moveTo(start.dx, start.dy)
      ..quadraticBezierTo(control.dx, control.dy, end.dx, end.dy);

    canvas.drawPath(_curvePath, _curvePreviewPaint);
  }

  void _updateSelectionScaleTransform(double pixelWidth, double pixelHeight) {
    _selectionScaleTransform[0] = pixelWidth;
    _selectionScaleTransform[1] = 0.0;
    _selectionScaleTransform[2] = 0.0;
    _selectionScaleTransform[3] = 0.0;
    _selectionScaleTransform[4] = 0.0;
    _selectionScaleTransform[5] = pixelHeight;
    _selectionScaleTransform[6] = 0.0;
    _selectionScaleTransform[7] = 0.0;
    _selectionScaleTransform[8] = 0.0;
    _selectionScaleTransform[9] = 0.0;
    _selectionScaleTransform[10] = 1.0;
    _selectionScaleTransform[11] = 0.0;
    _selectionScaleTransform[12] = 0.0;
    _selectionScaleTransform[13] = 0.0;
    _selectionScaleTransform[14] = 0.0;
    _selectionScaleTransform[15] = 1.0;
  }
}
