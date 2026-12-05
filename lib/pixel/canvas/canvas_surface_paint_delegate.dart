import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../providers/editor_settings_provider.dart';
import 'canvas_surface_image_resolver.dart';

class PixelCanvasSurfacePaintDelegate {
  PixelCanvasSurfacePaintDelegate({
    required int gridWidth,
    required int gridHeight,
    required PixelCanvasSurfaceImageResolver imageResolver,
    required double backgroundOpacity,
    required double backgroundScale,
    required Offset backgroundOffset,
    CheckerboardStyle checkerboardStyle = CheckerboardStyle.solid,
    int checkerboardSize = 8,
  }) : _gridWidth = gridWidth,
       _gridHeight = gridHeight,
       _imageResolver = imageResolver,
       _backgroundOpacity = backgroundOpacity,
       _backgroundScale = backgroundScale,
       _backgroundOffset = backgroundOffset,
       _checkerboardStyle = checkerboardStyle,
       _checkerboardSize = checkerboardSize;

  int _gridWidth;
  int _gridHeight;
  PixelCanvasSurfaceImageResolver _imageResolver;
  double _backgroundOpacity;
  double _backgroundScale;
  Offset _backgroundOffset;
  CheckerboardStyle _checkerboardStyle;
  int _checkerboardSize;

  final Paint _baseFillPaint = Paint()..color = Colors.white;
  final Paint _borderPaint = Paint()
    ..color = Colors.grey
    ..style = PaintingStyle.stroke;
  final Paint _gridPaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 0.5;
  final Paint _backgroundPaint = Paint()..filterQuality = FilterQuality.none;
  final Paint _onionSkinPaint = Paint()..filterQuality = FilterQuality.none;

  // Grid lines recorded once per (rect, grid dimensions) and replayed as a
  // ui.Picture, instead of issuing O(gridWidth + gridHeight) drawLine calls
  // every frame.
  ui.Picture? _gridPicture;
  Rect _gridPictureRect = Rect.zero;
  int _gridPictureWidth = -1;
  int _gridPictureHeight = -1;

  ui.Picture? _checkerPicture;
  Rect _checkerPictureRect = Rect.zero;
  CheckerboardStyle? _checkerPictureStyle;
  int _checkerPictureSize = -1;

  void dispose() {
    _gridPicture?.dispose();
    _gridPicture = null;
    _checkerPicture?.dispose();
    _checkerPicture = null;
  }

  void update({
    int? gridWidth,
    int? gridHeight,
    PixelCanvasSurfaceImageResolver? imageResolver,
    double? backgroundOpacity,
    double? backgroundScale,
    Offset? backgroundOffset,
    CheckerboardStyle? checkerboardStyle,
    int? checkerboardSize,
  }) {
    _gridWidth = gridWidth ?? _gridWidth;
    _gridHeight = gridHeight ?? _gridHeight;
    _imageResolver = imageResolver ?? _imageResolver;
    _backgroundOpacity = backgroundOpacity ?? _backgroundOpacity;
    _backgroundScale = backgroundScale ?? _backgroundScale;
    _backgroundOffset = backgroundOffset ?? _backgroundOffset;
    _checkerboardStyle = checkerboardStyle ?? _checkerboardStyle;
    _checkerboardSize = checkerboardSize ?? _checkerboardSize;
  }

  void paint(Canvas canvas, Rect rect) {
    if (rect.isEmpty) {
      return;
    }

    _paintBaseFill(canvas, rect);
    _paintGrid(canvas, rect);
    _paintBackgroundImage(canvas, rect);
    _paintOnionSkinFrames(canvas, rect);
    _paintBorder(canvas, rect);
  }

  void _paintBaseFill(Canvas canvas, Rect rect) {
    if (_checkerboardStyle == CheckerboardStyle.solid) {
      canvas.drawRect(rect, _baseFillPaint);
      return;
    }

    if (_checkerPicture == null ||
        _checkerPictureRect != rect ||
        _checkerPictureStyle != _checkerboardStyle ||
        _checkerPictureSize != _checkerboardSize) {
      _checkerPicture?.dispose();
      _checkerPicture = _recordCheckerPicture(rect);
      _checkerPictureRect = rect;
      _checkerPictureStyle = _checkerboardStyle;
      _checkerPictureSize = _checkerboardSize;
    }

    canvas.drawPicture(_checkerPicture!);
  }

  ui.Picture _recordCheckerPicture(Rect rect) {
    final recorder = ui.PictureRecorder();
    final c = Canvas(recorder);
    final isDark = _checkerboardStyle == CheckerboardStyle.dark;
    final paintA = Paint()..color = isDark ? const Color(0xFF1B1F2A) : const Color(0xFFEDEAE4);
    final paintB = Paint()..color = isDark ? const Color(0xFF212634) : const Color(0xFFF7F5F1);

    c.save();
    c.clipRect(rect);
    c.drawRect(rect, paintB);
    final step = _checkerboardSize.clamp(4, 32).toDouble();
    final cols = (rect.width / step).ceil();
    final rows = (rect.height / step).ceil();
    for (var row = 0; row < rows; row++) {
      for (var col = 0; col < cols; col++) {
        if ((row + col).isEven) {
          c.drawRect(
            Rect.fromLTWH(rect.left + col * step, rect.top + row * step, step, step),
            paintA,
          );
        }
      }
    }
    c.restore();
    return recorder.endRecording();
  }

  void _paintBorder(Canvas canvas, Rect rect) {
    canvas.drawRect(rect, _borderPaint);
  }

  void _paintGrid(Canvas canvas, Rect rect) {
    if (_gridWidth <= 0 || _gridHeight <= 0) {
      return;
    }

    if (_gridPicture == null ||
        _gridPictureRect != rect ||
        _gridPictureWidth != _gridWidth ||
        _gridPictureHeight != _gridHeight) {
      _gridPicture?.dispose();
      _gridPicture = _recordGridPicture(rect);
      _gridPictureRect = rect;
      _gridPictureWidth = _gridWidth;
      _gridPictureHeight = _gridHeight;
    }

    canvas.drawPicture(_gridPicture!);
  }

  ui.Picture _recordGridPicture(Rect rect) {
    final recorder = ui.PictureRecorder();
    final gridCanvas = Canvas(recorder);

    _gridPaint.color = Colors.grey.withValues(alpha: 0.2);

    final cellWidth = rect.width / _gridWidth;
    final cellHeight = rect.height / _gridHeight;

    for (var column = 0; column <= _gridWidth; column++) {
      final x = rect.left + column * cellWidth;
      gridCanvas.drawLine(Offset(x, rect.top), Offset(x, rect.bottom), _gridPaint);
    }

    for (var row = 0; row <= _gridHeight; row++) {
      final y = rect.top + row * cellHeight;
      gridCanvas.drawLine(Offset(rect.left, y), Offset(rect.right, y), _gridPaint);
    }

    return recorder.endRecording();
  }

  void _paintBackgroundImage(Canvas canvas, Rect rect) {
    final image = _imageResolver.backgroundImage;
    if (image == null || _backgroundOpacity <= 0) {
      return;
    }

    final outputSize = rect.size;
    final imageSize = Size(image.width.toDouble(), image.height.toDouble());
    final fitted = applyBoxFit(BoxFit.cover, imageSize, outputSize);
    final sourceRect = Alignment.center.inscribe(fitted.source, Offset.zero & imageSize);

    final offsetDelta = Offset(_backgroundOffset.dx * rect.width, _backgroundOffset.dy * rect.height);

    _backgroundPaint
      ..color = Colors.white.withValues(alpha: _backgroundOpacity)
      ..filterQuality = FilterQuality.none;

    canvas.save();
    canvas.clipRect(rect);
    canvas.translate(rect.center.dx + offsetDelta.dx, rect.center.dy + offsetDelta.dy);
    canvas.scale(_backgroundScale);
    canvas.drawImageRect(
      image,
      sourceRect,
      Rect.fromCenter(center: Offset.zero, width: fitted.destination.width, height: fitted.destination.height),
      _backgroundPaint,
    );
    canvas.restore();
  }

  void _paintOnionSkinFrames(Canvas canvas, Rect rect) {
    final onionSkinFrames = _imageResolver.onionSkinFrames;
    if (onionSkinFrames.isEmpty) {
      return;
    }

    for (final frame in onionSkinFrames) {
      final sourceRect = Rect.fromLTWH(0, 0, frame.image.width.toDouble(), frame.image.height.toDouble());
      _onionSkinPaint
        ..color = Colors.white.withValues(alpha: frame.opacity)
        ..colorFilter = frame.tint != null
            ? ColorFilter.mode(frame.tint!, BlendMode.modulate)
            : null;
      canvas.drawImageRect(frame.image, sourceRect, rect, _onionSkinPaint);
    }
    _onionSkinPaint.colorFilter = null;
  }
}
