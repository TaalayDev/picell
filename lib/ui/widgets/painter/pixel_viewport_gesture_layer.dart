import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../../../pixel/canvas/pixel_viewport_controller.dart';
import '../../../providers/editor_settings_provider.dart';

class PixelViewportGestureLayer extends SingleChildRenderObjectWidget {
  const PixelViewportGestureLayer({
    super.key,
    required this.controller,
    this.scrollWheelMode = ScrollWheelMode.zoom,
    this.onTwoFingerTap,
    this.invertScrollZoom = false,
    this.zoomSensitivity = 0.5,
    this.minScale = PixelViewportController.minScale,
    this.maxScale = PixelViewportController.maxScale,
    required super.child,
  });

  final PixelViewportController controller;
  final ScrollWheelMode scrollWheelMode;
  final VoidCallback? onTwoFingerTap;
  final bool invertScrollZoom;
  final double zoomSensitivity;
  final double minScale;
  final double maxScale;

  @override
  RenderObject createRenderObject(BuildContext context) {
    controller.setLimits(minScale, maxScale);
    return RenderPixelViewportGestureLayer(
      controller: controller,
      onTwoFingerTap: onTwoFingerTap,
      scrollWheelMode: scrollWheelMode,
      invertScrollZoom: invertScrollZoom,
      zoomSensitivity: zoomSensitivity,
    );
  }

  @override
  void updateRenderObject(BuildContext context, covariant RenderPixelViewportGestureLayer renderObject) {
    controller.setLimits(minScale, maxScale);
    renderObject
      ..controller = controller
      ..onTwoFingerTap = onTwoFingerTap
      ..scrollWheelMode = scrollWheelMode
      ..invertScrollZoom = invertScrollZoom
      ..zoomSensitivity = zoomSensitivity;
  }
}

class RenderPixelViewportGestureLayer extends RenderProxyBox {
  RenderPixelViewportGestureLayer({
    required this.controller,
    this.onTwoFingerTap,
    this.scrollWheelMode = ScrollWheelMode.zoom,
    this.invertScrollZoom = false,
    this.zoomSensitivity = 0.5,
  });

  PixelViewportController controller;
  VoidCallback? onTwoFingerTap;
  ScrollWheelMode scrollWheelMode;
  bool invertScrollZoom;
  double zoomSensitivity;

  final _touches = <int, Offset>{};
  int? _stylusPointer;
  Offset? _initialVector;
  Offset _startFocal = Offset.zero;
  Offset _anchor = Offset.zero;
  Offset? _trackpadFocal;
  double _startScale = 1;
  double _startAngle = 0;
  double _lastAngle = 0;
  double _twist = 0;
  double? _snap;
  bool _navigating = false;
  Duration? _tapStart;
  Offset _singleOrigin = Offset.zero;
  bool _wasPair = false;

  @override
  void detach() {
    _touches.clear();
    controller.hasStageTouch = false;
    _tapStart = null;
    _stylusPointer = null;
    _trackpadFocal = null;
    super.detach();
  }

  @override
  bool hitTestSelf(Offset position) => true;

  // Consult the live flag during hit testing, even before the cursor rebuild.
  // Flutter keeps this hit path until the pointer ends.
  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      !controller.handActive && super.hitTestChildren(result, position: position);

  @override
  void handleEvent(PointerEvent event, covariant BoxHitTestEntry entry) {
    if (event is PointerScrollEvent) {
      if (scrollWheelMode == ScrollWheelMode.pan) {
        controller.setViewport(controller.scale, controller.offset - event.scrollDelta);
      } else {
        final dy = event.scrollDelta.dy.clamp(-400.0, 400.0);
        final step = 1.08 + 0.14 * zoomSensitivity.clamp(0.1, 1.0);
        final factor = math.pow(step, (invertScrollZoom ? dy : -dy) / 100);
        controller.zoomAt(event.localPosition, controller.scale * factor);
      }
      return;
    }
    if (event is PointerPanZoomStartEvent) {
      _trackpadFocal = event.localPosition;
      _begin(event.localPosition, 0);
      return;
    }
    if (event is PointerPanZoomUpdateEvent) {
      final start = _trackpadFocal;
      if (start == null) return;
      // localPan is transformed as a point on offset stages. Use deltas.
      final focal = start + event.localPanDelta;
      _trackpadFocal = focal;
      _updateTwist(event.rotation);
      controller.anchor(_anchor, focal, _startScale * event.scale, _angle());
      return;
    }
    if (event is PointerPanZoomEndEvent) {
      _trackpadFocal = null;
      return;
    }
    if (event.kind == PointerDeviceKind.mouse) {
      if (event is PointerDownEvent && event.buttons == kPrimaryMouseButton) {
        controller.startHandDrag(event.pointer, event.localPosition);
      } else if (event is PointerMoveEvent) {
        controller.moveHand(event.pointer, event.localPosition);
      } else if (event is PointerUpEvent || event is PointerCancelEvent) {
        controller.endHandDrag(event.pointer);
      }
      return;
    }
    if (event.kind == PointerDeviceKind.stylus || event.kind == PointerDeviceKind.invertedStylus) {
      if (event is PointerDownEvent) {
        _stylusPointer = event.pointer;
        _touches.clear();
        controller.hasStageTouch = false;
        _tapStart = null;
        _initialVector = null;
      } else if (event.pointer == _stylusPointer && (event is PointerUpEvent || event is PointerCancelEvent)) {
        _stylusPointer = null;
      }
      return;
    }
    if (event.kind != PointerDeviceKind.touch || _stylusPointer != null) return;
    if (event is PointerDownEvent) {
      _touches[event.pointer] = event.localPosition;
      controller.hasStageTouch = true;
      if (_touches.length == 1) {
        _singleOrigin = event.localPosition;
        _tapStart = event.timeStamp;
        _wasPair = false;
      } else if (_touches.length == 2) {
        controller.onTouchTakeover?.call();
        if (_wasPair) _tapStart = null;
        _wasPair = true;
        _navigating = false;
        _beginTouch();
      } else if (_touches.length > 2) {
        _tapStart = null;
        _initialVector = null;
        controller.onTouchTakeover?.call();
      }
      return;
    }
    if (!_touches.containsKey(event.pointer)) return;
    if (event is PointerUpEvent || event is PointerCancelEvent) {
      _touches.remove(event.pointer);
      if (event is PointerCancelEvent) _tapStart = null;
      _initialVector = null;
      if (_touches.length == 2) _beginTouch();
      if (_touches.length == 1) _singleOrigin = _touches.values.first;
      if (_touches.isEmpty) {
        controller.hasStageTouch = false;
        final start = _tapStart;
        _tapStart = null;
        if (_wasPair && start != null && event.timeStamp - start < const Duration(milliseconds: 350)) {
          onTwoFingerTap?.call();
        }
      }
      return;
    }
    if (event is! PointerMoveEvent) return;
    _touches[event.pointer] = event.localPosition;
    if (_touches.length == 1 && (event.localPosition - _singleOrigin).distance >= 4) {
      _tapStart = null;
    }
    if (_touches.length != 2) return;
    final initial = _initialVector;
    final a = _touches.values.first;
    final b = _touches.values.last;
    final vector = b - a;
    if (initial == null || vector.distance < 2) {
      _beginTouch();
      return;
    }
    final focal = (a + b) / 2;
    final ratio = vector.distance / initial.distance;
    _updateTwist(vector.direction);
    if (!_navigating) {
      if ((focal - _startFocal).distance < 4 &&
          (vector.distance - initial.distance).abs() < 4 &&
          _twist.abs() < _threshold) {
        return;
      }
      _navigating = true;
      _tapStart = null;
    }
    // Retain the editor's damped pinch response.
    controller.anchor(_anchor, focal, _startScale * (1 + (ratio - 1) * 0.5), _angle());
  }

  void _beginTouch() {
    final a = _touches.values.first;
    final b = _touches.values.last;
    final vector = b - a;
    _initialVector = vector.distance < 2 ? null : vector;
    _begin((a + b) / 2, vector.direction);
  }

  void _begin(Offset focal, double angle) {
    _anchor = controller.toCanvas(focal);
    _startFocal = focal;
    _startScale = controller.scale;
    _startAngle = controller.rotation;
    _lastAngle = angle;
    _twist = 0;
    _snap = null;
  }

  static const _degree = math.pi / 180;
  static const _threshold = 4 * _degree;

  void _updateTwist(double angle) {
    final delta = angle - _lastAngle;
    _twist += math.atan2(math.sin(delta), math.cos(delta));
    _lastAngle = angle;
  }

  double _angle() {
    if (controller.rotationLocked || _twist.abs() <= _threshold) {
      _snap = null;
      return _startAngle;
    }
    // Blend out the dead zone so a real quarter-turn reaches exactly 90°.
    final compensation = ((12 * _degree - _twist.abs()) / 2).clamp(0.0, _threshold);
    final angle = _startAngle + _twist - _twist.sign * compensation;
    final snapped = _snap;
    if (snapped != null && (angle - snapped).abs() <= 6 * _degree) return snapped;
    const quarter = math.pi / 2;
    final nearest = (angle / quarter).round() * quarter;
    _snap = (angle - nearest).abs() <= 3 * _degree ? nearest : null;
    return _snap ?? angle;
  }
}
