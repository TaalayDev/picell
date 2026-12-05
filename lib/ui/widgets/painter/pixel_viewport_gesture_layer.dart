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
    this.invertScrollZoom = false,
    this.zoomSensitivity = 0.5,
    this.minScale = PixelViewportController.minScale,
    this.maxScale = PixelViewportController.maxScale,
    required super.child,
  });

  final PixelViewportController controller;
  final ScrollWheelMode scrollWheelMode;
  final bool invertScrollZoom;
  final double zoomSensitivity;
  final double minScale;
  final double maxScale;

  @override
  RenderObject createRenderObject(BuildContext context) {
    return RenderPixelViewportGestureLayer(
      controller: controller,
      scrollWheelMode: scrollWheelMode,
      invertScrollZoom: invertScrollZoom,
      zoomSensitivity: zoomSensitivity,
      minScale: minScale,
      maxScale: maxScale,
    );
  }

  @override
  void updateRenderObject(BuildContext context, covariant RenderPixelViewportGestureLayer renderObject) {
    renderObject
      ..controller = controller
      ..scrollWheelMode = scrollWheelMode
      ..invertScrollZoom = invertScrollZoom
      ..zoomSensitivity = zoomSensitivity
      ..minScale = minScale
      ..maxScale = maxScale;
  }
}

class RenderPixelViewportGestureLayer extends RenderProxyBox {
  RenderPixelViewportGestureLayer({
    required PixelViewportController controller,
    ScrollWheelMode scrollWheelMode = ScrollWheelMode.zoom,
    bool invertScrollZoom = false,
    double zoomSensitivity = 0.5,
    double minScale = PixelViewportController.minScale,
    double maxScale = PixelViewportController.maxScale,
  })  : _controller = controller,
        scrollWheelMode = scrollWheelMode,
        invertScrollZoom = invertScrollZoom,
        zoomSensitivity = zoomSensitivity,
        minScale = minScale,
        maxScale = maxScale;

  static const double _touchScaleSensitivity = 0.5;

  ScrollWheelMode scrollWheelMode;
  bool invertScrollZoom;
  double zoomSensitivity;
  double minScale;
  double maxScale;

  final Map<int, PointerEvent> _activeTouchPointers = <int, PointerEvent>{};
  double? _gestureStartScale;
  double _initialPointerDistance = 0.0;
  Offset _normalizedOffset = Offset.zero;
  Offset? _trackpadStartFocalPoint;
  Offset _trackpadPan = Offset.zero;
  double? _trackpadStartScale;

  PixelViewportController _controller;
  PixelViewportController get controller => _controller;
  set controller(PixelViewportController value) {
    if (identical(_controller, value)) {
      return;
    }
    _controller = value;
  }

  @override
  bool hitTestSelf(Offset position) => true;

  @override
  void handleEvent(PointerEvent event, covariant BoxHitTestEntry entry) {
    if (event is PointerScrollEvent) {
      _handlePointerScroll(event);
      return;
    }
    if (event is PointerPanZoomStartEvent) {
      _handlePanZoomStart(event);
      return;
    }
    if (event is PointerPanZoomUpdateEvent) {
      _handlePanZoomUpdate(event);
      return;
    }
    if (event is PointerPanZoomEndEvent) {
      _resetTrackpadGesture();
      return;
    }

    if (event.kind != PointerDeviceKind.touch) {
      return;
    }

    if (event is PointerDownEvent) {
      _activeTouchPointers[event.pointer] = event;
      if (_activeTouchPointers.length == 2) {
        final pointers = _activeTouchPointers.values.toList(growable: false);
        final focalPoint = Offset(
          (pointers[0].localPosition.dx + pointers[1].localPosition.dx) / 2,
          (pointers[0].localPosition.dy + pointers[1].localPosition.dy) / 2,
        );
        _gestureStartScale = controller.scale;
        _normalizedOffset =
            (controller.offset - (focalPoint - controller.origin)) / math.max(controller.scale, 0.0001);
        _initialPointerDistance = (pointers[0].localPosition - pointers[1].localPosition).distance;
      }
      return;
    }

    if (event is PointerMoveEvent) {
      if (!_activeTouchPointers.containsKey(event.pointer)) {
        return;
      }
      _activeTouchPointers[event.pointer] = event;
      if (_activeTouchPointers.length != 2 || _gestureStartScale == null) {
        return;
      }

      final pointers = _activeTouchPointers.values.toList(growable: false);
      final focalPoint = Offset(
        (pointers[0].localPosition.dx + pointers[1].localPosition.dx) / 2,
        (pointers[0].localPosition.dy + pointers[1].localPosition.dy) / 2,
      );
      final currentDistance = (pointers[0].localPosition - pointers[1].localPosition).distance;
      if (_initialPointerDistance <= 0) {
        return;
      }

      final scaleRatio = currentDistance / _initialPointerDistance;
      final adjustedScaleRatio = 1 + ((scaleRatio - 1) * _touchScaleSensitivity);
      final nextScale = (_gestureStartScale! * adjustedScaleRatio).clamp(minScale, maxScale);
      final nextOffset = (focalPoint - controller.origin) + _normalizedOffset * nextScale;
      controller.setViewport(nextScale, nextOffset);
      return;
    }

    if (event is PointerUpEvent || event is PointerCancelEvent) {
      _activeTouchPointers.remove(event.pointer);
      if (_activeTouchPointers.length < 2) {
        _resetTouchGesture();
      }
    }
  }

  void _handlePanZoomStart(PointerPanZoomStartEvent event) {
    _trackpadStartFocalPoint = event.localPosition;
    _trackpadPan = Offset.zero;
    _trackpadStartScale = controller.scale;
    _normalizedOffset =
        (controller.offset - (event.localPosition - controller.origin)) / math.max(controller.scale, 0.0001);
  }

  void _handlePanZoomUpdate(PointerPanZoomUpdateEvent event) {
    final startFocalPoint = _trackpadStartFocalPoint;
    final startScale = _trackpadStartScale;
    if (startFocalPoint == null || startScale == null) {
      return;
    }

    // Flutter's _TransformedPointerPanZoomUpdateEvent transforms `localPan` as
    // a point rather than a delta, subtracting this layer's global origin on
    // every update. Accumulate `localPanDelta` instead so panning starts
    // without jumping when the viewport sits below/right of editor chrome.
    _trackpadPan += event.localPanDelta;
    final nextScale = (startScale * event.scale).clamp(minScale, maxScale);
    final focalPoint = startFocalPoint + _trackpadPan;
    final nextOffset = (focalPoint - controller.origin) + _normalizedOffset * nextScale;
    controller.setViewport(nextScale, nextOffset);
  }

  void _handlePointerScroll(PointerScrollEvent event) {
    if (scrollWheelMode == ScrollWheelMode.pan) {
      controller.setViewport(controller.scale, controller.offset - event.scrollDelta);
      return;
    }

    final dy = event.scrollDelta.dy;
    if (dy == 0) return;
    final direction = (invertScrollZoom ? 1.0 : -1.0) * (dy > 0 ? 1.0 : -1.0);
    final step = 1.0 + (0.08 + 0.14 * zoomSensitivity.clamp(0.1, 1.0));
    final factor = direction > 0 ? step : 1.0 / step;
    final nextScale = (controller.scale * factor).clamp(minScale, maxScale);
    if (nextScale == controller.scale) return;

    final focal = event.localPosition - controller.origin;
    final normalized = (controller.offset - focal) / math.max(controller.scale, 0.0001);
    final nextOffset = focal + normalized * nextScale;
    controller.setViewport(nextScale, nextOffset);
  }

  void _resetTouchGesture() {
    _gestureStartScale = null;
    _initialPointerDistance = 0.0;
  }

  void _resetTrackpadGesture() {
    _trackpadStartFocalPoint = null;
    _trackpadPan = Offset.zero;
    _trackpadStartScale = null;
  }
}
