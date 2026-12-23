import 'dart:ui' as ui;
import 'dart:async';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:picell/core.dart';

import '../../data.dart';
import '../../data/models/selection_region.dart';
import '../../pixel/tools.dart';
import '../effects/effects.dart';
import '../pixel_point.dart';
import 'layer_cache_manager.dart';

/// Controls the state and operations of the pixel canvas
class PixelCanvasController extends ChangeNotifier {
  final int width;
  final int height;
  final LayerCacheManager cacheManager;

  // Canvas state
  List<Layer> _layers = [];
  int _currentLayerIndex = 0;
  PixelTool _currentTool = PixelTool.pencil;
  double _zoomLevel = 1.0;
  Offset _offset = Offset.zero;

  ui.Image? _livePreviewImage;
  Timer? _previewImageUpdateTimer;
  bool _previewImageBuildRunning = false;
  int _previewRevision = 0;
  int _livePreviewRevision = -1;
  int _imageGeneration = 0;
  int _liveStrokeLength = 0;
  int _buildingStrokeLength = 0;

  // A completed effects image covers a stable prefix of the current stroke.
  // The painter can show the tip immediately without blending that prefix twice.
  int get pendingPreviewStart {
    if (!hasEffectPreview) return 0;
    return _strokeSource == null ? _previewPixels.length : _liveStrokeLength;
  }

  List<PixelPoint<int>> _previewPixels = [];
  // Changes whenever previously published geometry can no longer be reused.
  Object? _strokeGeometry;
  Object? get strokeGeometry => hasEffectPreview ? null : _strokeGeometry;
  List<PixelPoint<int>>? _strokeSource;
  SelectionRegion? _strokeSelection;
  Layer? _strokeLayer;
  // Source indices of visible cells, only needed for clipped strokes.
  final List<int> _selectedIndices = [];
  Uint32List _cachedPixels = Uint32List(0);

  // Drawing state
  SelectionRegion? _currentSelectionRegion;
  List<Offset> _penPoints = [];
  bool _isDrawingPenPath = false;
  Offset? _gradientStart;
  Offset? _gradientEnd;
  Uint32List? _gradientPreviewPixels;
  ui.Image? _gradientPreviewImage;
  int _gradientPreviewRevision = 0;
  bool _gradientPreviewBuildRunning = false;
  bool _previewEffectsEnabled = true;

  // Curve state
  Offset? _curveStartPoint;
  Offset? _curveEndPoint;
  Offset? _curveControlPoint;
  bool _isDrawingCurve = false;

  Offset? _hoverPosition;
  List<PixelPoint<int>> _hoverPreviewPixels = [];

  // Lasso preview state (screen-space points updated during free-hand draw)
  List<Offset> _lassoPreviewPoints = [];
  bool _isDrawingLasso = false;

  PixelCanvasController({
    required this.width,
    required this.height,
    required List<Layer> layers,
    required int currentLayerIndex,
    required this.cacheManager,
  })  : _layers = List.from(layers),
        _currentLayerIndex = currentLayerIndex,
        _cachedPixels = Uint32List(width * height);

  // Getters
  List<Layer> get layers => _layers;
  int get currentLayerIndex => _currentLayerIndex;
  PixelTool get currentTool => _currentTool;
  double get zoomLevel => _zoomLevel;
  Offset get offset => _offset;

  ui.Image? get livePreviewImage => _livePreviewImage;
  bool get hasFreshLivePreviewImage =>
      _livePreviewImage != null &&
      _previewPixels.isNotEmpty &&
      _livePreviewRevision == _previewRevision;

  // Keep the last complete effects frame on screen while the next one is
  // rendered. Switching to raw preview pixels in between changes the whole
  // layer's appearance and makes the canvas flash during a stroke.
  bool get hasEffectPreview =>
      _previewEffectsEnabled &&
      _previewPixels.isNotEmpty &&
      currentLayer.effects.isNotEmpty;
  bool get hasLivePreviewImage =>
      _livePreviewImage != null &&
      _previewPixels.isNotEmpty &&
      (hasEffectPreview || hasFreshLivePreviewImage);

  List<PixelPoint<int>> get previewPixels => _previewPixels;
  Uint32List get cachedPixels => _cachedPixels;

  Offset? get curveStartPoint => _curveStartPoint;
  Offset? get curveEndPoint => _curveEndPoint;
  Offset? get curveControlPoint => _curveControlPoint;
  bool get isDrawingCurve => _isDrawingCurve;

  SelectionRegion? get currentSelectionRegion => _currentSelectionRegion;

  List<Offset> get penPoints => _penPoints;
  bool get isDrawingPenPath => _isDrawingPenPath;
  Offset? get gradientStart => _gradientStart;
  Offset? get gradientEnd => _gradientEnd;

  /// The current layer as it will look with the in-progress gradient applied
  /// (effects included). Drawn in place of the layer's cached image.
  ui.Image? get gradientPreviewImage => _gradientPreviewImage;

  bool get previewEffectsEnabled => _previewEffectsEnabled;

  Offset? get hoverPosition => _hoverPosition;
  List<PixelPoint<int>> get hoverPreviewPixels => _hoverPreviewPixels;

  List<Offset> get lassoPreviewPoints => _lassoPreviewPoints;
  bool get isDrawingLasso => _isDrawingLasso;

  Layer get currentLayer => _layers[_currentLayerIndex];
  int get currentLayerId => currentLayer.layerId;

  void initialize(List<Layer> layers) {
    _layers = List.from(layers);
    _updateCachedPixels(cacheAll: true);
    notifyListeners();
  }

  void updateLayers(List<Layer> layers) {
    if (!listEquals(_layers, layers)) {
      final bool needsFullCache = _layers.length != layers.length;
      // Edits can touch layers other than the current one (multi-layer
      // selection transforms, undo of them); re-cache any layer whose
      // instance changed.
      final previous = {for (final l in _layers) l.layerId: l};
      final changedLayerIds = {
        for (final l in layers)
          if (!identical(previous[l.layerId], l)) l.layerId,
      };
      _layers = List.from(layers);
      _updateCachedPixels(
          cacheAll: needsFullCache, changedLayerIds: changedLayerIds);

      final revision = _previewRevision;
      scheduleMicrotask(() {
        // A rapid new stroke may already own the preview by this point.
        if (revision == _previewRevision) clearPreviewPixels();
        // A committed gradient's preview stood in for the layer until now.
        if (_gradientStart == null && _gradientPreviewPixels != null) {
          setGradientPreviewPixels(null);
        }
      });
      notifyListeners();
    }
  }

  void setCurrentLayerIndex(int index) {
    if (_currentLayerIndex != index && index >= 0 && index < _layers.length) {
      _clearPreviewPixels();
      _currentLayerIndex = index;
      _updateCachedPixels();
      notifyListeners();
    }
  }

  void setCurrentTool(PixelTool tool) {
    if (_currentTool != tool) {
      _currentTool = tool;
      _clearDrawingState();
      notifyListeners();
    }
  }

  void setZoomLevel(double zoom) {
    if (_zoomLevel != zoom) {
      _zoomLevel = zoom.clamp(0.1, 20.0);
      notifyListeners();
    }
  }

  void setOffset(Offset offset) {
    if (_offset != offset) {
      _offset = offset;
      notifyListeners();
    }
  }

  /// The outer transform handles translation without repainting the artwork.
  /// Scale still affects the stroke width of guides and selection handles.
  void setZoomAndOffset(double zoom, Offset offset) {
    final clamped = zoom.clamp(0.1, 20.0);
    _offset = offset;
    if (_zoomLevel == clamped) return;
    _zoomLevel = clamped;
    notifyListeners();
  }

  void setPreviewEffectsEnabled(bool enabled) {
    if (_previewEffectsEnabled != enabled) {
      _previewEffectsEnabled = enabled;
      _previewRevision++;
      _clearLivePreviewImage();
      if (_previewPixels.isNotEmpty) {
        _schedulePreviewImageRebuild();
      }
      notifyListeners();
    }
  }

  /// Whether the preview must be composited into a merged layer image.
  /// Strokes without effects render through the fast vertices path in the painter
  /// with BlendMode.srcOver (or BlendMode.clear for eraser). Only layers with
  /// active effects require a live merged image preview so that effects (e.g. blur,
  /// glow, noise) are rendered accurately during the stroke.
  bool get _needsLivePreviewImage {
    if (_previewPixels.isEmpty) return false;
    return _previewEffectsEnabled && currentLayer.effects.isNotEmpty;
  }

  void _schedulePreviewImageRebuild() {
    if (!_needsLivePreviewImage) {
      _clearLivePreviewImage();
      return;
    }
    if (_previewImageUpdateTimer?.isActive == true ||
        _previewImageBuildRunning) {
      return;
    }

    // Build at a bounded rate during continuous strokes. Resetting this timer
    // for every point would starve the preview until the pen stops moving.
    final hasEffects =
        _previewEffectsEnabled && currentLayer.effects.isNotEmpty;
    final debounce = Duration(milliseconds: hasEffects ? 33 : 10);

    _previewImageUpdateTimer = Timer(debounce, () async {
      _previewImageUpdateTimer = null;
      if (!_needsLivePreviewImage) return;
      final revision = _previewRevision;
      final generation = _imageGeneration;
      final layer = currentLayer;
      final source = _strokeSource;
      final length = _previewPixels.length;
      _buildingStrokeLength = length;
      bool valid() => generation == _imageGeneration &&
          identical(layer, currentLayer) &&
          _needsLivePreviewImage &&
          (revision == _previewRevision ||
              (source != null && identical(source, _strokeSource)));
      _previewImageBuildRunning = true;
      try {
        final pixelsForPreview = await _buildPreviewLayerPixels();
        if (!valid()) return;

        final image = await ImageHelper.createImageFromPixels(
            pixelsForPreview, width, height);
        if (!valid()) {
          image.dispose();
          return;
        }

        _livePreviewImage?.dispose();
        _livePreviewImage = image;
        _livePreviewRevision = revision;
        _liveStrokeLength = length;
        notifyListeners();
      } catch (e) {
        debugPrint('Preview image failed: $e');
      } finally {
        _buildingStrokeLength = 0;
        _previewImageBuildRunning = false;
        if (_needsLivePreviewImage && revision != _previewRevision) {
          _schedulePreviewImageRebuild();
        }
      }
    });
  }

  Future<Uint32List> _buildPreviewLayerPixels() async {
    // Strokes are stored in the raw layer. Apply effects once to the merged
    // raw pixels, just as Layer.processedPixels does after the stroke commits.
    final basePixels = _previewEffectsEnabled
        ? currentLayer.pixels
        : currentLayer.processedPixels(width, height);
    final mergedPixels = _mergePixelsWithPoints(basePixels, _previewPixels);

    if (!_previewEffectsEnabled || currentLayer.effects.isEmpty) {
      return mergedPixels;
    }

    return EffectsManager.applyMultipleEffectsAsync(
        mergedPixels, width, height, currentLayer.effects);
  }

  void _clearLivePreviewImage() {
    _imageGeneration++;
    _liveStrokeLength = 0;
    _previewImageUpdateTimer?.cancel();
    _livePreviewImage?.dispose();
    _livePreviewImage = null;
    _livePreviewRevision = -1;
  }

  /// Called on stroke end / tool finish – commits preview to layer & cleans up
  void commitPreviewAndClear() {
    // Old code still works (uses _previewPixels list)
    // Provider will apply the points to raw layer pixels via DrawingService

    // Clean up new system
    _clearLivePreviewImage();
    _previewRevision++;

    // Keep old clear for now
    _forgetStroke();
    _previewPixels = [];

    _updateCurrentLayerCache();
    notifyListeners();
  }

  void clearPreviewPixels() {
    _clearPreviewPixels();
    notifyListeners();
  }

  void _updateCachedPixels(
      {bool cacheAll = false, Set<int> changedLayerIds = const {}}) {
    // Existing implementation unchanged for now
    // Later phases (composite cache) will replace this entirely
    _cachedPixels = Uint32List(width * height);

    for (var i = 0; i < _layers.length; i++) {
      final layer = _layers[i];
      if (!layer.isVisible) {
        cacheManager.removeLayer(layer.layerId);
        continue;
      }

      final processedPixels = layer.processedPixels(width, height);
      _cachedPixels = _mergePixels(_cachedPixels, processedPixels);

      if (i == _currentLayerIndex ||
          cacheAll ||
          changedLayerIds.contains(layer.layerId)) {
        cacheManager.updateLayer(layer.layerId, processedPixels, width, height);
      }
    }

    // Old preview merge (kept temporarily)
    if (_previewPixels.isNotEmpty) {
      _cachedPixels = _mergePixelsWithPoints(_cachedPixels, _previewPixels);
    }
  }

  void _forgetStroke() {
    _strokeGeometry = null;
    _strokeSource = null;
    _strokeSelection = null;
    _strokeLayer = null;
    _selectedIndices.clear();
  }

  void setStrokePreview(List<PixelPoint<int>> pixels, int unchanged) {
    final selection = _currentSelectionRegion;
    if (!identical(pixels, _strokeSource) ||
        !identical(selection, _strokeSelection) ||
        !identical(currentLayer, _strokeLayer)) {
      _clearLivePreviewImage();
      unchanged = 0;
      _strokeGeometry = Object();
      _strokeSource = pixels;
      _strokeSelection = selection;
      _strokeLayer = currentLayer;
      _selectedIndices.clear();
      _previewPixels = [];
    }
    final previousLength = _previewPixels.length;
    if (selection == null) {
      _previewPixels.length = unchanged;
    } else {
      while (_selectedIndices.isNotEmpty && _selectedIndices.last >= unchanged) {
        _selectedIndices.removeLast();
        _previewPixels.removeLast();
      }
    }
    if (_previewPixels.length < previousLength) _strokeGeometry = Object();
    // A corrected corner may remove cells already baked into an image.
    if (_previewPixels.length < _liveStrokeLength) {
      _clearLivePreviewImage();
    } else if (_previewPixels.length < _buildingStrokeLength) {
      _imageGeneration++;
    }
    if (selection == null) {
      _previewPixels.addAll(pixels.getRange(unchanged, pixels.length));
    } else {
      for (var i = unchanged; i < pixels.length; i++) {
        final point = pixels[i];
        if (selection.contains(point.x, point.y)) {
          _selectedIndices.add(i);
          _previewPixels.add(point);
        }
      }
    }
    _previewChanged();
  }

  void setPreviewPixels(List<PixelPoint<int>> pixels) {
    if (_strokeSource != null) _clearLivePreviewImage();
    _forgetStroke();
    _previewPixels =
        List<PixelPoint<int>>.from(filterPixelsInSelection(pixels));
    _previewChanged();
  }

  void _previewChanged() {
    _previewRevision++;
    _schedulePreviewImageRebuild();
    notifyListeners();
  }

  @override
  void dispose() {
    _clearPreviewPixels();
    _gradientPreviewPixels = null;
    _gradientPreviewRevision++;
    _clearGradientPreviewImage();
    super.dispose();
  }

  void applyLayerCache() {
    _updateCurrentLayerCache();
  }

  void setCurvePoints(Offset? start, Offset? end, Offset? control) {
    _curveStartPoint = start;
    _curveEndPoint = end;
    _curveControlPoint = control;
    _isDrawingCurve = start != null;
    notifyListeners();
  }

  void clearCurvePoints() {
    _curveStartPoint = null;
    _curveEndPoint = null;
    _curveControlPoint = null;
    _isDrawingCurve = false;
    notifyListeners();
  }

  List<PixelPoint<int>> filterPixelsInSelection(List<PixelPoint<int>> pixels) {
    if (_currentSelectionRegion == null) return pixels;
    final sel = _currentSelectionRegion!;

    return pixels.where((point) => sel.contains(point.x, point.y)).toList();
  }

  void setSelection(SelectionRegion? region) {
    _currentSelectionRegion = region;
    notifyListeners();
  }

  /// Keeps widget-owned selection state in sync without triggering a rebuild
  /// while the widget tree is already updating.
  void syncSelectionWithoutNotify(SelectionRegion? region) {
    _currentSelectionRegion = region;
  }

  void clearSelection() {
    if (_currentSelectionRegion != null) {
      _currentSelectionRegion = null;
      notifyListeners();
    }
  }

  void updateLassoPreview(List<Offset> points, bool isDrawing) {
    _lassoPreviewPoints = List<Offset>.from(points);
    _isDrawingLasso = isDrawing;
    notifyListeners();
  }

  void clearLassoPreview() {
    if (_lassoPreviewPoints.isNotEmpty || _isDrawingLasso) {
      _lassoPreviewPoints = [];
      _isDrawingLasso = false;
      notifyListeners();
    }
  }

  void setHoverPosition(Offset? position,
      {List<PixelPoint<int>>? previewPixels}) {
    if (position == null &&
        _hoverPosition == null &&
        _hoverPreviewPixels.isEmpty) {
      return;
    }
    _hoverPosition = position;
    _hoverPreviewPixels = List<PixelPoint<int>>.from(previewPixels ?? const []);
    notifyListeners();
  }

  void setPenPoints(List<Offset> points) {
    _penPoints = points;
    notifyListeners();
  }

  void setDrawingPenPath(bool isDrawing) {
    _isDrawingPenPath = isDrawing;
    notifyListeners();
  }

  void setGradient(Offset? start, Offset? end) {
    _gradientStart = start;
    _gradientEnd = end;
    notifyListeners();
  }

  /// Sets the full-layer gradient preview (null clears it). Images are built
  /// one at a time; moves that arrive mid-build collapse into the latest.
  void setGradientPreviewPixels(Uint32List? pixels) {
    _gradientPreviewPixels = pixels;
    _gradientPreviewRevision++;
    if (pixels == null) {
      _clearGradientPreviewImage();
      notifyListeners();
      return;
    }
    if (!_gradientPreviewBuildRunning) _buildGradientPreviewImage();
  }

  Future<void> _buildGradientPreviewImage() async {
    _gradientPreviewBuildRunning = true;
    try {
      while (_gradientPreviewPixels != null) {
        final revision = _gradientPreviewRevision;
        var pixels = _gradientPreviewPixels!;
        final effects = currentLayer.effects;
        if (_previewEffectsEnabled && effects.isNotEmpty) {
          pixels = await EffectsManager.applyMultipleEffectsAsync(
              pixels, width, height, effects);
        }
        final image =
            await ImageHelper.createImageFromPixels(pixels, width, height);
        if (revision != _gradientPreviewRevision ||
            _gradientPreviewPixels == null) {
          image.dispose();
          if (_gradientPreviewPixels == null) break;
          continue;
        }
        _gradientPreviewImage?.dispose();
        _gradientPreviewImage = image;
        notifyListeners();
        break;
      }
    } catch (e) {
      debugPrint('Gradient preview failed: $e');
    } finally {
      _gradientPreviewBuildRunning = false;
    }
  }

  void _clearGradientPreviewImage() {
    _gradientPreviewImage?.dispose();
    _gradientPreviewImage = null;
  }

  /// Transform screen position to canvas coordinates
  Offset transformPosition(Offset screenPosition) {
    return (screenPosition - _offset) / _zoomLevel;
  }

  /// Transform canvas coordinates to screen position
  Offset transformToScreen(Offset canvasPosition) {
    return canvasPosition * _zoomLevel + _offset;
  }

  /// Check if a point is within canvas bounds
  bool isValidPoint(int x, int y) {
    return x >= 0 && x < width && y >= 0 && y < height;
  }

  /// Convert screen offset to pixel coordinates
  Point<int> getPixelCoordinates(Offset position, Size canvasSize) {
    final pixelWidth = canvasSize.width / width;
    final pixelHeight = canvasSize.height / height;

    return Point<int>((position.dx / pixelWidth).floor(),
        (position.dy / pixelHeight).floor());
  }

  // void _updateCachedPixels({bool cacheAll = false}) {
  //   _cachedPixels = Uint32List(width * height);

  //   for (var i = 0; i < _layers.length; i++) {
  //     final layer = _layers[i];
  //     if (!layer.isVisible) {
  //       cacheManager.removeLayer(layer.layerId);
  //       continue;
  //     }

  //     final processedPixels = layer.processedPixels;
  //     _cachedPixels = _mergePixels(_cachedPixels, processedPixels);

  //     if (i == _currentLayerIndex || cacheAll) {
  //       cacheManager.updateLayer(layer.layerId, processedPixels, width, height);
  //     }
  //   }

  //   if (_previewPixels.isNotEmpty) {
  //     _cachedPixels = _mergePixelsWithPoints(_cachedPixels, _previewPixels);
  //   }
  // }

  void _updateCurrentLayerCache() {
    if (_currentLayerIndex < _layers.length) {
      final layer = _layers[_currentLayerIndex];
      final processedPixels = layer.processedPixels(width, height);
      cacheManager.updateLayer(layer.layerId, processedPixels, width, height);
    }
  }

  void _clearPreviewPixels() {
    _clearLivePreviewImage();
    _previewRevision++;
    _forgetStroke();
    _previewPixels = [];
  }

  void _clearDrawingState() {
    _clearPreviewPixels();
    _penPoints = [];
    _isDrawingPenPath = false;
    _gradientStart = null;
    _gradientEnd = null;

    _curveStartPoint = null;
    _curveEndPoint = null;
    _curveControlPoint = null;
    _isDrawingCurve = false;
  }

  Uint32List _mergePixels(Uint32List base, Uint32List overlay) {
    final merged = Uint32List.fromList(base);
    for (int i = 0; i < overlay.length && i < merged.length; i++) {
      final src = overlay[i];
      if (src != 0) {
        final dst = merged[i];
        final srcAlpha = (src >>> 24) & 0xFF;
        if (srcAlpha == 0) {
          // Keep dst
        } else if (srcAlpha == 0xFF || dst == 0) {
          merged[i] = src;
        } else {
          merged[i] = Color.alphaBlend(Color(src), Color(dst)).toARGB32();
        }
      }
    }
    return merged;
  }

  Uint32List _mergePixelsWithPoints(
      Uint32List base, List<PixelPoint<int>> points) {
    final merged = Uint32List.fromList(base);
    final isEraser = _currentTool == PixelTool.eraser;
    for (final point in points) {
      final index = point.y * width + point.x;
      if (index >= 0 && index < merged.length) {
        if (isEraser) {
          merged[index] = Colors.transparent.toARGB32();
        } else {
          final src = point.color;
          final dst = base[index];
          final srcAlpha = (src >>> 24) & 0xFF;
          if (srcAlpha == 0) {
            merged[index] = dst;
          } else if (srcAlpha == 0xFF || dst == 0) {
            merged[index] = src;
          } else {
            merged[index] =
                Color.alphaBlend(Color(src), Color(dst)).toARGB32();
          }
        }
      }
    }
    return merged;
  }
}
