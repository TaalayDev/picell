part of 'rig_editor_controller.dart';

/// Influence painting and smart pixel-weight operations for [RigEditorController].
extension RigPaintOps on RigEditorController {
  int get brushSize => _brushSize;
  set brushSize(int value) {
    value = value.clamp(RigEditorController.minBrushSize, RigEditorController.maxBrushSize);
    if (value == _brushSize) return;
    _brushSize = value;
    _notifyWorkflow();
  }

  /// Whether the brush takes pixels away from every bone instead of giving
  /// them to the selected one.
  bool get influenceErase => _influenceErase;
  set influenceErase(bool value) {
    if (value == _influenceErase) return;
    _influenceErase = value;
    _notifyWorkflow();
  }

  /// Brush painting vs. one-tap connected pixel island flood-fill.
  InfluencePaintMode get paintMode => _paintMode;
  set paintMode(InfluencePaintMode value) {
    if (value == _paintMode) return;
    _paintMode = value;
    _notifyWorkflow();
  }

  /// Shows bone weight overlay in Setup mode even outside the Paint tool.
  bool get showInfluenceOverlay => _showInfluenceOverlay;
  set showInfluenceOverlay(bool value) {
    if (value == _showInfluenceOverlay) return;
    _showInfluenceOverlay = value;
    _notifyWorkflow();
  }

  /// Assigns the entire 4-connected opaque pixel island under [point] on the
  /// active (or topmost visible) layer to the selected bone, or erases it when
  /// [influenceErase] is enabled. Single undo step.
  bool floodAssignIsland(Offset point) {
    if (!canPaintInfluence) return false;
    final sx = point.dx.floor(), sy = point.dy.floor();
    if (sx < 0 || sy < 0 || sx >= width || sy >= height) return false;
    final cell = sy * width + sx;
    final boneId = _influenceErase ? null : _selectedBoneId;
    final layers = restLayers.where((l) => l.stableKey != null && l.isVisible).toList();
    Layer? targetLayer;
    if (_paintLayerKey != null) {
      final candidate = layers.where((l) => l.stableKey == _paintLayerKey).firstOrNull;
      if (candidate != null && (_pixelsOf(candidate)[cell] >> 24) != 0) targetLayer = candidate;
    } else {
      for (final layer in layers.reversed) {
        if ((_pixelsOf(layer)[cell] >> 24) != 0) {
          targetLayer = layer;
          break;
        }
      }
    }
    if (targetLayer == null) return false;
    final island = RigInfluencePaint.connectedIsland(point.dx, point.dy, _pixelsOf(targetLayer), width, height);
    if (island.isEmpty) return false;

    final layerKey = targetLayer.stableKey!;
    final parts = RigInfluencePaint.paint(
      _rig.parts,
      layerKey: layerKey,
      boneId: boneId,
      pixels: island,
      width: width,
      height: height,
      drawOrder: restLayers.indexWhere((l) => l.stableKey == layerKey),
      newId: _newId,
    );
    if (identical(parts, _rig.parts)) return false;
    final before = _rig;
    _commit(_rig.copyWith(parts: parts));
    return !identical(before, _rig);
  }

  /// Auto-weights [layerKey] (or [paintLayerKey], or every visible layer when
  /// both are null) by assigning each opaque pixel to its nearest bone segment.
  /// Single undo step.
  bool autoWeightLayers({String? layerKey}) {
    if (_mode != RigMode.setup || _rig.bones.isEmpty) return false;
    final targetKey = layerKey ?? _paintLayerKey;
    final targets = [
      for (final (index, layer) in restLayers.indexed)
        if (layer.stableKey != null &&
            layer.isVisible &&
            (targetKey == null || layer.stableKey == targetKey))
          (index: index, layer: layer),
    ];
    if (targets.isEmpty) return false;

    var parts = _rig.parts;
    for (final entry in targets) {
      parts = RigInfluencePaint.autoWeightLayer(
        parts,
        bones: _rig.bones,
        layerKey: entry.layer.stableKey!,
        pixels: _pixelsOf(entry.layer),
        width: width,
        height: height,
        drawOrder: entry.index,
        newId: _newId,
      );
    }
    if (identical(parts, _rig.parts)) return false;
    final before = _rig;
    _commit(_rig.copyWith(parts: parts));
    return !identical(before, _rig);
  }

  /// The only layer the brush works on, or null to paint whatever is visible
  /// under it (the topmost layer with a pixel there).
  String? get paintLayerKey => _paintLayerKey;
  set paintLayerKey(String? key) {
    if (key != null && restLayers.indexWhere((l) => l.stableKey == key) < 0) key = null;
    if (key == _paintLayerKey) return;
    _paintLayerKey = key;
    _notifyWorkflow();
  }

  /// Whether a stroke would do something now: erasing, or a bone is selected.
  bool get canPaintInfluence => _mode == RigMode.setup && (_influenceErase || selectedBone != null);

  Uint32List _pixelsOf(Layer layer) =>
      _layerPixels[layer.stableKey ?? layer.id] ??= layer.processedPixels(width, height);

  /// Paints with the brush along the line from [from] to [to] (canvas
  /// pixels), giving the pixels to the selected bone, or - when erasing - to
  /// nobody. Call between [beginGesture] and [endGesture] so a stroke is one
  /// undo step. Returns whether anything changed.
  bool paintInfluence(Offset from, Offset to) {
    if (!canPaintInfluence) return false;
    final boneId = _influenceErase ? null : _selectedBoneId;

    final cells = <int>{};
    final steps = math.max(1, ((to - from).distance * 2).ceil());
    for (var i = 0; i <= steps; i++) {
      final p = Offset.lerp(from, to, i / steps)!;
      cells.addAll(RigInfluencePaint.brush(p.dx, p.dy, _brushSize, width, height));
    }

    // Which layer each pixel belongs to: the chosen one, else the topmost
    // visible layer that has a pixel there.
    final byLayer = <String, List<int>>{};
    final layers = restLayers.where((l) => l.stableKey != null && l.isVisible).toList();
    final armed = _paintLayerKey;
    for (final cell in cells) {
      if (armed != null) {
        final layer = layers.where((l) => l.stableKey == armed).firstOrNull;
        if (layer != null && (_pixelsOf(layer)[cell] >> 24) != 0) (byLayer[armed] ??= []).add(cell);
        continue;
      }
      for (final layer in layers.reversed) {
        if ((_pixelsOf(layer)[cell] >> 24) != 0) {
          (byLayer[layer.stableKey!] ??= []).add(cell);
          break;
        }
      }
    }

    var parts = _rig.parts;
    for (final entry in byLayer.entries) {
      parts = RigInfluencePaint.paint(
        parts,
        layerKey: entry.key,
        boneId: boneId,
        pixels: entry.value,
        width: width,
        height: height,
        drawOrder: restLayers.indexWhere((l) => l.stableKey == entry.key),
        newId: _newId,
      );
    }
    if (identical(parts, _rig.parts)) return false;
    final before = _rig;
    _commit(_rig.copyWith(parts: parts));
    return !identical(before, _rig);
  }

  /// Every layer that [boneId] owns at least some pixels of through a mask.
  bool boneHasMaskedPixels(String boneId) => _rig.parts.any((p) => p.boneId == boneId && p.mask != null);

  /// All parts of the layer (more than one once it has been painted over).
  List<RigPart> partsOfLayer(String layerKey) => [
        for (final p in _rig.parts)
          if (p.layerKey == layerKey) p,
      ];

  /// Per bone, the opaque pixels it moves (as one path of canvas-pixel
  /// rectangles), for tinting the canvas while painting. Cached per rig.
  Map<String, Path> get influenceOverlay {
    if (identical(_overlayRig, _rig)) return _overlay;
    _overlayRig = _rig;
    final byKey = {
      for (final l in restLayers)
        if (l.stableKey != null) l.stableKey!: l,
    };
    final paths = <String, Path>{};
    for (final part in RigLayerInfluences.resolve(_rig, width, height)) {
      final layer = byKey[part.layerKey];
      if (layer == null || !layer.isVisible) continue;
      final pixels = _pixelsOf(layer);
      final mask = part.mask;
      final path = paths.putIfAbsent(part.boneId, Path.new);
      for (var y = 0; y < height; y++) {
        var runStart = -1;
        for (var x = 0; x <= width; x++) {
          final i = y * width + x;
          final on = x < width && (pixels[i] >> 24) != 0 && (mask == null || (i < mask.length && mask[i] != 0));
          if (on && runStart < 0) runStart = x;
          if (!on && runStart >= 0) {
            path.addRect(Rect.fromLTRB(runStart.toDouble(), y.toDouble(), x.toDouble(), y + 1.0));
            runStart = -1;
          }
        }
      }
    }
    return _overlay = paths;
  }
}
