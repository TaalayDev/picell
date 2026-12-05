import 'dart:ui' as ui;

import 'package:custom_mouse_cursor/custom_mouse_cursor.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../pixel/tools.dart';

/// Describes a custom SVG pointer asset and its click hotspot in logical pixels
/// (relative to a [logicalSize]×[logicalSize] viewBox, default 24×24).
@immutable
class CursorSpec {
  const CursorSpec(
    this.assetPath, {
    required this.hotX,
    required this.hotY,
    this.logicalSize = 24,
  });

  final String assetPath;
  final int hotX;
  final int hotY;
  final int logicalSize;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CursorSpec &&
          other.assetPath == assetPath &&
          other.hotX == hotX &&
          other.hotY == hotY &&
          other.logicalSize == logicalSize;

  @override
  int get hashCode => Object.hash(assetPath, hotX, hotY, logicalSize);
}

typedef CursorAssetLoader = Future<MouseCursor?> Function(CursorSpec spec);

class CursorManager {
  static CursorManager? _instance;
  static CursorManager get instance {
    _instance ??= CursorManager._();
    return _instance!;
  }

  CursorManager._();

  static const double _rasterDevicePixelRatio = 2.0;

  static const _pencilSpec = CursorSpec('assets/cursors/cursor_pencil.svg', hotX: 2, hotY: 22);
  static const _brushSpec = CursorSpec('assets/cursors/cursor_brush.svg', hotX: 3, hotY: 21);
  static const _eraserSpec = CursorSpec('assets/cursors/cursor_eraser.svg', hotX: 4, hotY: 20);
  static const _fillSpec = CursorSpec('assets/cursors/cursor_fill.svg', hotX: 4, hotY: 20);
  static const _eyedropperSpec = CursorSpec('assets/cursors/cursor_eyedropper.svg', hotX: 2, hotY: 22);
  static const _spraySpec = CursorSpec('assets/cursors/cursor_spray.svg', hotX: 6, hotY: 6);
  static const _penSpec = CursorSpec('assets/cursors/cursor_pen.svg', hotX: 2, hotY: 22);
  static const _crosshairSpec = CursorSpec('assets/cursors/cursor_crosshair.svg', hotX: 12, hotY: 12);
  static const _selectSpec = CursorSpec('assets/cursors/cursor_select.svg', hotX: 12, hotY: 12);
  static const _lassoSpec = CursorSpec('assets/cursors/cursor_lasso.svg', hotX: 3, hotY: 21);
  static const _wandSpec = CursorSpec('assets/cursors/cursor_wand.svg', hotX: 5, hotY: 5);
  static const _gradientSpec = CursorSpec('assets/cursors/cursor_gradient.svg', hotX: 12, hotY: 12);
  static const _handSpec = CursorSpec('assets/cursors/cursor_hand.svg', hotX: 12, hotY: 12);
  static const _rotateSpec = CursorSpec('assets/cursors/cursor_rotate.svg', hotX: 12, hotY: 12);

  /// Declarative mapping from every [PixelTool] to its SVG cursor spec.
  static const Map<PixelTool, CursorSpec> toolSpecs = {
    PixelTool.pencil: _pencilSpec,
    PixelTool.brush: _brushSpec,
    PixelTool.textureBrush: _brushSpec,
    PixelTool.eraser: _eraserSpec,
    PixelTool.fill: _fillSpec,
    PixelTool.textureFill: _fillSpec,
    PixelTool.eyedropper: _eyedropperSpec,
    PixelTool.sprayPaint: _spraySpec,
    PixelTool.pen: _penSpec,
    PixelTool.line: _crosshairSpec,
    PixelTool.pixelPerfectLine: _crosshairSpec,
    PixelTool.curve: _crosshairSpec,
    PixelTool.rectangle: _crosshairSpec,
    PixelTool.circle: _crosshairSpec,
    PixelTool.contour: _crosshairSpec,
    PixelTool.heart: _crosshairSpec,
    PixelTool.diamond: _crosshairSpec,
    PixelTool.arrow: _crosshairSpec,
    PixelTool.hexagon: _crosshairSpec,
    PixelTool.lightning: _crosshairSpec,
    PixelTool.cross: _crosshairSpec,
    PixelTool.triangle: _crosshairSpec,
    PixelTool.spiral: _crosshairSpec,
    PixelTool.cloud: _crosshairSpec,
    PixelTool.select: _selectSpec,
    PixelTool.ellipseSelect: _selectSpec,
    PixelTool.lasso: _lassoSpec,
    PixelTool.smartSelect: _wandSpec,
    PixelTool.gradient: _gradientSpec,
    PixelTool.drag: _handSpec,
    PixelTool.rotate: _rotateSpec,
  };

  final Map<PixelTool, MouseCursor> _cursors = {};
  Future<void>? _initFuture;

  bool get isInitialized => _initFuture != null;

  static bool get _supportsCustomCursors {
    if (kIsWeb) return true;
    return defaultTargetPlatform == TargetPlatform.macOS ||
        defaultTargetPlatform == TargetPlatform.windows ||
        defaultTargetPlatform == TargetPlatform.linux;
  }

  /// Preloads and registers all SVG tool cursors once at app startup.
  ///
  /// Safe to call multiple times (idempotent) and a no-op on mobile platforms.
  Future<void> init({
    CursorAssetLoader? loader,
    bool? forceEnable,
  }) {
    final existing = _initFuture;
    if (existing != null) return existing;

    final future = _loadAll(
      loader: loader ?? _loadCursorFromSvgAsset,
      enabled: forceEnable ?? _supportsCustomCursors,
    );
    _initFuture = future;
    return future;
  }

  Future<void> _loadAll({
    required CursorAssetLoader loader,
    required bool enabled,
  }) async {
    if (!enabled) return;

    final uniqueSpecs = toolSpecs.values.toSet();
    final loadedBySpec = <CursorSpec, MouseCursor>{};

    await Future.wait(
      uniqueSpecs.map((spec) async {
        try {
          final cursor = await loader(spec);
          if (cursor != null) {
            loadedBySpec[spec] = cursor;
          }
        } catch (error, stackTrace) {
          debugPrint('CursorManager: failed to load ${spec.assetPath}: $error\n$stackTrace');
        }
      }),
    );

    for (final entry in toolSpecs.entries) {
      final cursor = loadedBySpec[entry.value];
      if (cursor != null) {
        _cursors[entry.key] = cursor;
      }
    }
  }

  MouseCursor? getCursor(PixelTool tool) => _cursors[tool];

  @visibleForTesting
  void reset() {
    _cursors.clear();
    _initFuture = null;
  }

  /// Rasterizes an SVG asset at [_rasterDevicePixelRatio]× resolution into a
  /// [ui.Image] and registers it as a [CustomMouseCursor].
  static Future<MouseCursor> _loadCursorFromSvgAsset(CursorSpec spec) async {
    final pictureInfo = await vg.loadPicture(SvgAssetLoader(spec.assetPath), null);
    ui.Picture? scaledPicture;
    ui.Image? image;
    try {
      final pixelSize = (spec.logicalSize * _rasterDevicePixelRatio).round();
      final srcWidth = pictureInfo.size.width > 0 ? pictureInfo.size.width : spec.logicalSize.toDouble();
      final srcHeight = pictureInfo.size.height > 0 ? pictureInfo.size.height : spec.logicalSize.toDouble();

      final recorder = ui.PictureRecorder();
      final canvas = ui.Canvas(recorder);
      canvas.scale(pixelSize / srcWidth, pixelSize / srcHeight);
      canvas.drawPicture(pictureInfo.picture);

      scaledPicture = recorder.endRecording();
      image = await scaledPicture.toImage(pixelSize, pixelSize);

      final hotX = (spec.hotX * _rasterDevicePixelRatio).round().clamp(0, pixelSize - 1);
      final hotY = (spec.hotY * _rasterDevicePixelRatio).round().clamp(0, pixelSize - 1);

      return await CustomMouseCursor.image(
        image,
        hotX: hotX,
        hotY: hotY,
        thisImagesDevicePixelRatio: _rasterDevicePixelRatio,
      );
    } finally {
      image?.dispose();
      scaledPicture?.dispose();
      pictureInfo.picture.dispose();
    }
  }
}
