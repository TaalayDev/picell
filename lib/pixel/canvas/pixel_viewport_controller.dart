import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// View-only state. Coordinates passed to navigation operations are local to
/// the untransformed stage, including the space around the centered artwork.
class PixelViewportController extends ChangeNotifier {
  PixelViewportController({double initialScale = 1.0, Offset initialOffset = Offset.zero})
      : _scale = initialScale,
        _offset = initialOffset;

  static const double minScale = 0.5;
  static const double maxScale = 5.0;
  double _min = minScale;
  double _max = maxScale;
  double _scale;
  Offset _offset;
  double _rotation = 0;
  bool _locked = false;
  Size _stage = Size.zero;
  Size _canvas = Size.zero;
  double _oneToOne = 1;
  Offset origin = Offset.zero;
  // The outer stage also sees contacts in the margin outside the artwork.
  bool hasStageTouch = false;
  VoidCallback? onTouchTakeover;

  double get scale => _scale;
  Offset get offset => _offset;
  double get rotation => _rotation;
  bool get rotationLocked => _locked;
  final zoomReadout = ValueNotifier<double>(1);
  final rotationReadout = ValueNotifier<(double, bool)>((0, false));
  bool _disposed = false;
  double get zoomRatio => _scale / _oneToOne;
  Offset get center => _stage.center(Offset.zero);

  // Pointer ownership survives key-up until that mouse button is released.
  final handCursor = ValueNotifier<MouseCursor?>(null);
  bool _space = false;
  int? _panPointer;
  Offset _panStart = Offset.zero;
  Offset _panOffset = Offset.zero;
  bool get handActive => _space || _panPointer != null;

  void holdSpace() {
    _space = true;
    if (_panPointer == null) handCursor.value = SystemMouseCursors.grab;
  }

  void releaseSpace() {
    _space = false;
    if (_panPointer == null) handCursor.value = null;
  }

  void cancelHand() {
    if (_disposed) return;
    _panPointer = null;
    releaseSpace();
  }

  void startHandDrag(int pointer, Offset position) {
    if (!_space || _panPointer != null) return;
    _panPointer = pointer;
    _panStart = position;
    _panOffset = _offset;
    handCursor.value = SystemMouseCursors.grabbing;
  }

  void moveHand(int pointer, Offset position) {
    if (pointer == _panPointer) setViewport(_scale, _panOffset + (position - _panStart));
  }

  void endHandDrag(int pointer) {
    if (pointer != _panPointer) return;
    _panPointer = null;
    handCursor.value = _space ? SystemMouseCursors.grab : null;
  }

  void setLimits(double min, double max) {
    _min = min;
    _max = max;
    if (clampScale(scale) != scale) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!_disposed) zoomAt(center, scale);
      });
    }
  }

  double clampScale(double value) => value.clamp(_min, _max);

  /// Called during layout, before building the transform. Preserve the same
  /// normalized artwork point at the center when panels or orientation change.
  void layout(
      {required Size stage,
      required Size canvas,
      required int rows,
      required double devicePixelRatio,
      required double padding}) {
    final oldSize = _canvas;
    final oldCenter = toCanvas(center);
    _stage = stage;
    _canvas = canvas;
    origin = center - canvas.center(Offset.zero);
    final contentHeight = canvas.height - 2 * padding;
    final previousRatio = _oneToOne;
    _oneToOne = contentHeight > 0 ? rows / (contentHeight * devicePixelRatio) : 1;
    if (previousRatio != _oneToOne || oldSize != canvas) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!_disposed) {
          zoomReadout.value = zoomRatio;
          notifyListeners();
        }
      });
    }
    if (!oldSize.isEmpty && oldSize != canvas) {
      double resize(double v, double before, double after) =>
          before <= 2 * padding ? after / 2 : padding + (v - padding) * (after - 2 * padding) / (before - 2 * padding);
      final anchor = Offset(
          resize(oldCenter.dx, oldSize.width, canvas.width), resize(oldCenter.dy, oldSize.height, canvas.height));
      _offset = center - origin - _rotate(anchor * _scale, _rotation);
    }
  }

  static Offset _rotate(Offset p, double angle) {
    if (angle == 0) return p;
    final c = math.cos(angle);
    final s = math.sin(angle);
    return Offset(c * p.dx - s * p.dy, s * p.dx + c * p.dy);
  }

  Offset toCanvas(Offset stagePoint) => _rotate(stagePoint - origin - _offset, -_rotation) / _scale;
  Offset toStage(Offset local) => origin + _offset + _rotate(local * _scale, _rotation);

  void setViewport(double scale, Offset offset, {double? angle}) {
    final next = clampScale(scale);
    final rotation = angle == null ? _rotation : _normalize(angle);
    if (_scale == next && _offset == offset && _rotation == rotation) return;
    _scale = next;
    _offset = offset;
    _rotation = rotation;
    rotationReadout.value = (rotation, _locked);
    zoomReadout.value = zoomRatio;
    notifyListeners();
  }

  void anchor(Offset local, Offset focal, double scale, double angle) {
    final next = clampScale(scale);
    setViewport(next, focal - origin - _rotate(local * next, angle), angle: angle);
  }

  void zoomAt(Offset focal, double scale) {
    if (clampScale(scale) == _scale) return;
    anchor(toCanvas(focal), focal, scale, _rotation);
  }

  void zoomIn() => zoomAt(center, _scale * 1.1);
  void zoomOut() => zoomAt(center, _scale / 1.1);
  void actualSize() => zoomAt(center, _oneToOne);

  static double _normalize(double angle) {
    final normalized = math.atan2(math.sin(angle), math.cos(angle));
    return normalized.abs() < 1e-9 ? 0 : normalized;
  }

  void rotateTo(double angle) => anchor(toCanvas(center), center, _scale, _normalize(angle));

  void toggleRotationLock() {
    _locked = !_locked;
    rotationReadout.value = (_rotation, _locked);
  }

  void fit() {
    if (_canvas.isEmpty || _stage.isEmpty) return;
    final c = math.cos(_rotation).abs();
    final s = math.sin(_rotation).abs();
    final w = _canvas.width * c + _canvas.height * s;
    final h = _canvas.height * c + _canvas.width * s;
    anchor(_canvas.center(Offset.zero), center, math.min(_stage.width / w, _stage.height / h), _rotation);
  }

  void reset() => setViewport(1, Offset.zero, angle: 0);

  @override
  void dispose() {
    _disposed = true;
    zoomReadout.dispose();
    rotationReadout.dispose();
    handCursor.dispose();
    super.dispose();
  }
}
