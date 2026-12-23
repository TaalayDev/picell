import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../data/models/selection_region.dart';
import '../../pixel/tools.dart';
import '../../providers/editor_settings_provider.dart';
import '../pixel_point.dart';
import '../tools/brush_stamp.dart';
import 'canvas_controller.dart';
import 'canvas_gesture_handler.dart';
import 'canvas_runtime_config.dart';
import 'selection_handle_geometry.dart';
import 'selection_transform_modifiers.dart';
import 'tool_drawing_manager.dart';

class PixelCanvasInputAdapter {
  PixelCanvasInputAdapter({
    required this.controller,
    required this.gestureHandler,
    required this.toolManager,
    required PixelCanvasRuntimeConfig config,
    required Size Function() getCanvasSize,
  })  : _config = config,
        _getCanvasSize = getCanvasSize;

  static const _outsideSelectionDragThreshold = 4.0;

  final PixelCanvasController controller;
  final CanvasGestureHandler gestureHandler;
  final ToolDrawingManager toolManager;

  final Size Function() _getCanvasSize;
  PixelCanvasRuntimeConfig _config;

  SelectionRegion? _rotationOriginalRegion;
  Offset? _rotationCenter;

  SelectionRegion? _pendingInsideSelectionRegion;
  int? _pendingInsideSelectionPointer;
  Offset? _pendingInsideSelectionStart;
  Offset _pendingInsideSelectionAppliedOffset = Offset.zero;
  bool _isDraggingInsideSelection = false;
  PointerDownEvent? _pendingOutsideSelectionDownEvent;
  Offset? _pendingOutsideSelectionStart;

  /// Pointer that started the curve-defining gesture (the second tap of a
  /// curve). If the user drags meaningfully with this pointer and releases,
  /// the curve commits on release — natural touch UX.
  int? _curveDefiningPointer;
  Offset? _curveDefiningStart;
  bool _curveDefiningDidDrag = false;
  static const _curveDragCommitThreshold = 6.0;
  int? _activeSelectionHandlePointer;
  CanvasSelectionHandle? _activeSelectionHandle;
  Offset _selectionHandleStartScreen = Offset.zero;
  Offset _selectionHandleLastAppliedOffset = Offset.zero;
  Rect? _selectionHandleOriginalBounds;
  SelectionRegion? _selectionHandleOriginalRegion;
  Offset? _rotationCenterScreen;
  double _initialRotationAngle = 0.0;

  // Last canvas cell a hover preview was generated for. Hover events arrive
  // at pointer rate; the preview only changes when the cursor crosses into
  // another cell.
  math.Point<int>? _lastHoverCell;

  void updateConfig(PixelCanvasRuntimeConfig value) {
    _config = value;
    _lastHoverCell = null;
  }

  void clearLocalSelection({bool notifyProvider = false}) {
    controller.clearSelection();
    toolManager.setCurrentSelection(null);
    _clearRotationState();
    _clearSelectionHandleInteraction();
    _clearPendingInsideSelection();
    _clearPendingOutsideSelection();

    if (notifyProvider) {
      _config.onSelectionChanged?.call(null);
    }
  }

  void handleSelectionEnd(SelectionRegion? region) {
    if (region == null || region.bounds.width < 2 || region.bounds.height < 2) {
      clearLocalSelection(notifyProvider: true);
      return;
    }

    controller.setSelection(region);
    toolManager.setCurrentSelection(region);
    _config.onSelectionChanged?.call(region);
  }

  void finishPenPath() {
    if (!gestureHandler.isPenDrawingActive) return;
    final details = _createDrawDetails(Offset.zero);
    toolManager.closePenPath(controller, details, close: false);
    gestureHandler.finishPenDrawing();
  }

  void cancelPenPath() {
    if (!gestureHandler.isPenDrawingActive) return;
    gestureHandler.cancelPenDrawing();
  }

  /// Combine mode for a selection gesture starting now: Shift adds, Alt
  /// subtracts, both intersect, otherwise the toolbar toggle applies.
  /// Computed once at pointer-down — never per (frame-coalesced) move.
  SelectionMode _effectiveSelectionMode() {
    final keyboard = HardwareKeyboard.instance;
    if (keyboard.isShiftPressed && keyboard.isAltPressed) {
      return SelectionMode.intersect;
    }
    if (keyboard.isShiftPressed) return SelectionMode.add;
    if (keyboard.isAltPressed) return SelectionMode.subtract;
    return _config.selectionMode;
  }

  int? _secondaryButtonPointer;
  PixelTool? _secondaryOverrideTool;
  Color? _secondaryOverrideColor;

  void handlePointerDown(PointerDownEvent event) {
    if (event.kind == PointerDeviceKind.mouse &&
        (event.buttons & kSecondaryMouseButton) != 0) {
      _secondaryButtonPointer = event.pointer;
      switch (_config.rightClickAction) {
        case RightClickAction.eyedropper:
          _secondaryOverrideTool = PixelTool.eyedropper;
          _secondaryOverrideColor = null;
          toolManager.handleTap(
            PixelTool.eyedropper,
            _createDrawDetails(event.localPosition),
          );
          return;
        case RightClickAction.eraser:
          _secondaryOverrideTool = PixelTool.eraser;
          _secondaryOverrideColor = null;
          gestureHandler.handlePointerDown(
            event,
            PixelTool.eraser,
            _createDrawDetails(event.localPosition),
          );
          return;
        case RightClickAction.secondaryColor:
          _secondaryOverrideTool = _config.currentTool;
          _secondaryOverrideColor = _config.secondaryColor;
          gestureHandler.handlePointerDown(
            event,
            _config.currentTool,
            _createDrawDetails(
              event.localPosition,
              colorOverride: _config.secondaryColor,
            ),
          );
          return;
      }
    }

    if (_startSelectionHandleInteraction(event)) {
      return;
    }

    final isSelectionTool = _isSelectionInteractionTool(_config.currentTool);
    final selectionMode =
        isSelectionTool ? _effectiveSelectionMode() : SelectionMode.replace;
    final isCombineGesture =
        isSelectionTool && selectionMode != SelectionMode.replace;
    if (isSelectionTool) {
      toolManager.beginSelectionGesture(
          selectionMode, controller.currentSelectionRegion);
    }

    if (_config.currentTool == PixelTool.curve) {
      _handleCurveToolInteraction(event.localPosition, event.pointer);
    } else if (!isCombineGesture &&
        _shouldHandleInsideSelectionPointer(event)) {
      _pendingInsideSelectionRegion = controller.currentSelectionRegion;
      _pendingInsideSelectionPointer = event.pointer;
      _pendingInsideSelectionStart = event.localPosition;
      _pendingInsideSelectionAppliedOffset = Offset.zero;
      _isDraggingInsideSelection = false;
    } else if (!isCombineGesture &&
        _shouldHandleOutsideSelectionPointer(event)) {
      _pendingOutsideSelectionDownEvent = event;
      _pendingOutsideSelectionStart = event.localPosition;
    } else {
      // Combine gestures skip the inside-selection move machinery (Shift/Alt
      // drag draws a new shape instead of moving) and must not clear the
      // base selection before the confirm-time combine.
      gestureHandler.handlePointerDown(
          event, _config.currentTool, _createDrawDetails(event.localPosition));
    }
  }

  void handlePointerMove(PointerMoveEvent event) {
    if (_secondaryButtonPointer == event.pointer) {
      final tool = _secondaryOverrideTool;
      if (tool == PixelTool.eyedropper) {
        toolManager.handleTap(
          PixelTool.eyedropper,
          _createDrawDetails(event.localPosition),
        );
      } else if (tool != null) {
        gestureHandler.handlePointerMove(
          event,
          tool,
          _createDrawDetails(
            event.localPosition,
            colorOverride: _secondaryOverrideColor,
          ),
        );
      }
      return;
    }

    if (_isActiveSelectionHandlePointer(event.pointer)) {
      _handleSelectionHandleMove(event);
      return;
    }

    if (_isPendingInsideSelectionPointer(event.pointer)) {
      _handleInsideSelectionMove(event);
      return;
    }

    if (_isPendingOutsideSelectionPointer(event.pointer)) {
      final startPosition = _pendingOutsideSelectionStart;
      if (startPosition == null) return;

      final didStartDrag = (event.localPosition - startPosition).distance >=
          _outsideSelectionDragThreshold;
      if (didStartDrag) {
        _startNewSelectionFromPendingPointer(event);
      }
      return;
    }

    if (_config.currentTool == PixelTool.curve && toolManager.isCurveDefining) {
      if (_curveDefiningPointer == event.pointer &&
          _curveDefiningStart != null) {
        if ((event.localPosition - _curveDefiningStart!).distance >=
            _curveDragCommitThreshold) {
          _curveDefiningDidDrag = true;
        }
      }
      final details = _createDrawDetails(event.localPosition);
      toolManager.handleCurveMove(details, controller);
      return;
    }

    gestureHandler.handlePointerMove(
        event, _config.currentTool, _createDrawDetails(event.localPosition));
  }

  void handlePointerUp(PointerUpEvent event) {
    if (_secondaryButtonPointer == event.pointer) {
      final tool = _secondaryOverrideTool;
      final colorOverride = _secondaryOverrideColor;
      _secondaryButtonPointer = null;
      _secondaryOverrideTool = null;
      _secondaryOverrideColor = null;
      if (tool != null && tool != PixelTool.eyedropper) {
        gestureHandler.handlePointerUp(
          event,
          tool,
          _createDrawDetails(event.localPosition, colorOverride: colorOverride),
        );
      }
      return;
    }

    if (_isActiveSelectionHandlePointer(event.pointer)) {
      _finishSelectionHandleInteraction();
      return;
    }

    if (_config.currentTool == PixelTool.curve) {
      // Drag-release commit: if this pointer started the defining gesture
      // and the user dragged before lifting, commit the curve here so they
      // don't have to make a third tap.
      if (_curveDefiningPointer == event.pointer) {
        final didDrag = _curveDefiningDidDrag;
        _curveDefiningPointer = null;
        _curveDefiningStart = null;
        _curveDefiningDidDrag = false;
        if (didDrag && toolManager.isCurveDefining) {
          final details = _createDrawDetails(event.localPosition);
          toolManager.commitCurve(details);
          gestureHandler.markCurveDrawingFinished();
          gestureHandler.finishDrawing();
          controller.clearCurvePoints();
        }
      }
      return;
    }

    if (_isPendingInsideSelectionPointer(event.pointer)) {
      if (_isDraggingInsideSelection) {
        _config.onTransformEnd?.call();
        _clearRotationState();
      }
      _clearPendingInsideSelection();
      return;
    }

    if (_isPendingOutsideSelectionPointer(event.pointer)) {
      clearLocalSelection(notifyProvider: true);
      return;
    }

    gestureHandler.handlePointerUp(
        event, _config.currentTool, _createDrawDetails(event.localPosition));
  }

  void handlePointerCancel(PointerCancelEvent event) {
    if (_secondaryButtonPointer == event.pointer) {
      final tool = _secondaryOverrideTool;
      final colorOverride = _secondaryOverrideColor;
      _secondaryButtonPointer = null;
      _secondaryOverrideTool = null;
      _secondaryOverrideColor = null;
      if (tool != null && tool != PixelTool.eyedropper) {
        gestureHandler.handlePointerCancel(
          event,
          tool,
          _createDrawDetails(Offset.zero, colorOverride: colorOverride),
        );
      }
      return;
    }

    toolManager.cancelSelectionGesture();
    if (_curveDefiningPointer == event.pointer) {
      _curveDefiningPointer = null;
      _curveDefiningStart = null;
      _curveDefiningDidDrag = false;
    }

    if (_isActiveSelectionHandlePointer(event.pointer)) {
      _finishSelectionHandleInteraction();
      return;
    }

    if (_isPendingInsideSelectionPointer(event.pointer)) {
      if (_isDraggingInsideSelection) {
        _config.onTransformEnd?.call();
      }
      _clearPendingInsideSelection();
      return;
    }

    if (_isPendingOutsideSelectionPointer(event.pointer)) {
      _clearPendingOutsideSelection();
      return;
    }

    gestureHandler.handlePointerCancel(
        event, _config.currentTool, _createDrawDetails(Offset.zero));
  }

  void handlePointerHover(PointerHoverEvent event) {
    if (_config.width > 128 || _config.height > 128) {
      return;
    }

    if (_config.currentTool == PixelTool.curve && toolManager.isCurveDefining) {
      controller.setHoverPosition(event.localPosition);
      final details = _createDrawDetails(event.localPosition);
      toolManager.handleCurveMove(details, controller);
      return;
    }

    _updateHoverPreview(event.localPosition);
  }

  void handlePointerExit(PointerExitEvent event) {
    _lastHoverCell = null;
    controller.setHoverPosition(null);
  }

  bool _isSelectionInteractionTool(PixelTool tool) {
    return tool == PixelTool.select ||
        tool == PixelTool.ellipseSelect ||
        tool == PixelTool.lasso ||
        tool == PixelTool.smartSelect;
  }

  bool _isSelectionDragCreateTool(PixelTool tool) {
    return tool == PixelTool.select ||
        tool == PixelTool.ellipseSelect ||
        tool == PixelTool.lasso;
  }

  void _clearPendingInsideSelection() {
    _pendingInsideSelectionRegion = null;
    _pendingInsideSelectionPointer = null;
    _pendingInsideSelectionStart = null;
    _pendingInsideSelectionAppliedOffset = Offset.zero;
    _isDraggingInsideSelection = false;
  }

  void _clearPendingOutsideSelection() {
    _pendingOutsideSelectionDownEvent = null;
    _pendingOutsideSelectionStart = null;
  }

  void _clearSelectionHandleInteraction() {
    _activeSelectionHandlePointer = null;
    _activeSelectionHandle = null;
    _selectionHandleStartScreen = Offset.zero;
    _selectionHandleLastAppliedOffset = Offset.zero;
    _selectionHandleOriginalBounds = null;
    _selectionHandleOriginalRegion = null;
    _rotationCenterScreen = null;
    _initialRotationAngle = 0.0;
  }

  void _clearRotationState() {
    _rotationOriginalRegion = null;
    _rotationCenter = null;
  }

  bool _isPendingInsideSelectionPointer(int pointer) {
    return _pendingInsideSelectionPointer == pointer;
  }

  bool _isPendingOutsideSelectionPointer(int pointer) {
    return _pendingOutsideSelectionDownEvent?.pointer == pointer;
  }

  bool _isActiveSelectionHandlePointer(int pointer) {
    return _activeSelectionHandlePointer == pointer;
  }

  Offset _screenToPixel(Offset screenPos, Size canvasSize) {
    return CanvasSelectionHandleGeometry.screenToPixel(
      screenPosition: screenPos,
      canvasSize: canvasSize,
      canvasWidth: _config.width,
      canvasHeight: _config.height,
    );
  }

  Offset _clampPixelOffset(Offset pixelPos) {
    return Offset(pixelPos.dx.clamp(0.0, _config.width.toDouble()),
        pixelPos.dy.clamp(0.0, _config.height.toDouble()));
  }

  CanvasSelectionHandle? _hitTestSelectionHandle(Offset localPosition) {
    final canvasSize = _getCanvasSize();
    final selectionRegion = controller.currentSelectionRegion;
    if (canvasSize == Size.zero ||
        selectionRegion == null ||
        selectionRegion.bounds == Rect.zero) {
      return null;
    }

    final isSelectionTool = _isSelectionInteractionTool(_config.currentTool);
    final geometry = CanvasSelectionHandleGeometry.compute(
      selectionRegion: selectionRegion,
      canvasSize: canvasSize,
      canvasWidth: _config.width,
      canvasHeight: _config.height,
      showSelectionMoveHandle: !isSelectionTool,
      showSelectionTransformHandles: isSelectionTool,
      showSelectionAnchorHandle: isSelectionTool,
      selectionAnchorPoint: _config.selectionState?.anchorPoint,
      handleScale: 1.0 / controller.zoomLevel,
    );
    if (geometry == null) {
      return null;
    }
    return geometry.hitTest(localPosition);
  }

  bool _startSelectionHandleInteraction(PointerDownEvent event) {
    final selectionRegion = controller.currentSelectionRegion;
    final canvasSize = _getCanvasSize();
    final handle = _hitTestSelectionHandle(event.localPosition);
    if (selectionRegion == null || canvasSize == Size.zero || handle == null) {
      return false;
    }

    _activeSelectionHandlePointer = event.pointer;
    _activeSelectionHandle = handle;
    _selectionHandleStartScreen = event.localPosition;
    _selectionHandleLastAppliedOffset = Offset.zero;

    switch (handle) {
      case CanvasSelectionHandle.move:
        _config.onTransformStart?.call(selectionRegion);
        break;
      case CanvasSelectionHandle.rotate:
        _rotationOriginalRegion = selectionRegion;
        _selectionHandleOriginalRegion = selectionRegion;
        _rotationCenter = _config.selectionState?.effectiveAnchor ??
            selectionRegion.bounds.center;
        _rotationCenterScreen = CanvasSelectionHandleGeometry.pixelToScreen(
          pixelPosition: _rotationCenter!,
          canvasSize: canvasSize,
          canvasWidth: _config.width,
          canvasHeight: _config.height,
        );
        final pointerScreen = event.localPosition;
        final dx = pointerScreen.dx - _rotationCenterScreen!.dx;
        final dy = pointerScreen.dy - _rotationCenterScreen!.dy;
        _initialRotationAngle = math.atan2(dy, dx);
        _config.onTransformStart?.call(selectionRegion);
        break;
      case CanvasSelectionHandle.anchor:
        break;
      case CanvasSelectionHandle.topLeft:
      case CanvasSelectionHandle.topCenter:
      case CanvasSelectionHandle.topRight:
      case CanvasSelectionHandle.rightCenter:
      case CanvasSelectionHandle.bottomRight:
      case CanvasSelectionHandle.bottomCenter:
      case CanvasSelectionHandle.bottomLeft:
      case CanvasSelectionHandle.leftCenter:
        _selectionHandleOriginalBounds = selectionRegion.bounds;
        _selectionHandleOriginalRegion = selectionRegion;
        _config.onTransformStart?.call(selectionRegion);
        break;
    }

    return true;
  }

  bool _shouldHandleInsideSelectionPointer(PointerDownEvent event) {
    final selectionRegion = controller.currentSelectionRegion;
    if (selectionRegion == null ||
        !_isSelectionInteractionTool(_config.currentTool)) {
      return false;
    }

    final pixelPosition = _createDrawDetails(event.localPosition).pixelPosition;
    return selectionRegion.contains(pixelPosition.x, pixelPosition.y);
  }

  bool _shouldHandleOutsideSelectionPointer(PointerDownEvent event) {
    final selectionRegion = controller.currentSelectionRegion;
    if (selectionRegion == null ||
        !_isSelectionDragCreateTool(_config.currentTool)) {
      return false;
    }

    final pixelPosition = _createDrawDetails(event.localPosition).pixelPosition;
    return !selectionRegion.contains(pixelPosition.x, pixelPosition.y);
  }

  void _startNewSelectionFromPendingPointer(PointerMoveEvent event) {
    final downEvent = _pendingOutsideSelectionDownEvent;
    final startPosition = _pendingOutsideSelectionStart;
    if (downEvent == null || startPosition == null) return;

    clearLocalSelection();
    gestureHandler.handlePointerDown(
        downEvent, _config.currentTool, _createDrawDetails(startPosition));
    _clearPendingOutsideSelection();
    gestureHandler.handlePointerMove(
        event, _config.currentTool, _createDrawDetails(event.localPosition));
  }

  void _handleInsideSelectionMove(PointerMoveEvent event) {
    final startPosition = _pendingInsideSelectionStart;
    final baseRegion = _pendingInsideSelectionRegion;
    final canvasSize = _getCanvasSize();
    if (startPosition == null ||
        baseRegion == null ||
        canvasSize == Size.zero) {
      return;
    }

    final totalScreenDelta = event.localPosition - startPosition;
    if (!_isDraggingInsideSelection &&
        totalScreenDelta.distance < _outsideSelectionDragThreshold) {
      return;
    }

    if (!_isDraggingInsideSelection) {
      _isDraggingInsideSelection = true;
      _config.onTransformStart?.call(baseRegion);
    }

    final pixelWidth = canvasSize.width / _config.width;
    final pixelHeight = canvasSize.height / _config.height;
    if (pixelWidth <= 0 || pixelHeight <= 0) return;

    final totalPixelOffset = Offset(
        totalScreenDelta.dx / pixelWidth, totalScreenDelta.dy / pixelHeight);
    final roundedPixelOffset = Offset(totalPixelOffset.dx.roundToDouble(),
        totalPixelOffset.dy.roundToDouble());
    final pixelDelta =
        roundedPixelOffset - _pendingInsideSelectionAppliedOffset;

    if (pixelDelta != Offset.zero) {
      _pendingInsideSelectionAppliedOffset = roundedPixelOffset;
      _config.onMoveSelection?.call(pixelDelta);
    }
  }

  void _handleSelectionHandleMove(PointerMoveEvent event) {
    final handle = _activeSelectionHandle;
    final canvasSize = _getCanvasSize();
    final selectionRegion = controller.currentSelectionRegion;
    if (handle == null || canvasSize == Size.zero || selectionRegion == null) {
      return;
    }

    final pixelWidth = canvasSize.width / _config.width;
    final pixelHeight = canvasSize.height / _config.height;
    if (pixelWidth <= 0 || pixelHeight <= 0) {
      return;
    }

    switch (handle) {
      case CanvasSelectionHandle.move:
        final totalScreenDelta =
            event.localPosition - _selectionHandleStartScreen;
        final totalPixelOffset = Offset(totalScreenDelta.dx / pixelWidth,
            totalScreenDelta.dy / pixelHeight);
        final roundedPixelOffset = Offset(totalPixelOffset.dx.roundToDouble(),
            totalPixelOffset.dy.roundToDouble());
        final pixelDelta =
            roundedPixelOffset - _selectionHandleLastAppliedOffset;

        if (pixelDelta != Offset.zero) {
          _selectionHandleLastAppliedOffset = roundedPixelOffset;
          _config.onMoveSelection?.call(pixelDelta);
        }
        break;
      case CanvasSelectionHandle.rotate:
        final rotationCenterScreen = _rotationCenterScreen;
        final baseRegion = _selectionHandleOriginalRegion;
        if (rotationCenterScreen == null ||
            baseRegion == null ||
            _rotationOriginalRegion == null) {
          return;
        }

        final scenePosition = event.localPosition;
        final dx = scenePosition.dx - rotationCenterScreen.dx;
        final dy = scenePosition.dy - rotationCenterScreen.dy;
        final currentAngle = math.atan2(dy, dx);
        var rotationAngle = currentAngle - _initialRotationAngle;
        // Shift snaps to 15° steps.
        if (HardwareKeyboard.instance.isShiftPressed) {
          rotationAngle = snapSelectionRotation(rotationAngle);
        }

        final anchorPixel = _config.selectionState?.effectiveAnchor ??
            selectionRegion.bounds.center;
        final matrix = Matrix4.translationValues(
            anchorPixel.dx, anchorPixel.dy, 0.0)
          ..rotateZ(rotationAngle)
          ..multiply(
              Matrix4.translationValues(-anchorPixel.dx, -anchorPixel.dy, 0.0));

        final rotatedRegion = baseRegion.transformed(matrix);
        controller.setSelection(rotatedRegion);
        _config.onSelectionRotate?.call(rotatedRegion, _rotationOriginalRegion!,
            rotationAngle, _rotationCenter);
        break;
      case CanvasSelectionHandle.anchor:
        final newPixelPos =
            _clampPixelOffset(_screenToPixel(event.localPosition, canvasSize));
        _config.onAnchorChanged?.call(newPixelPos);
        break;
      case CanvasSelectionHandle.topLeft:
      case CanvasSelectionHandle.topCenter:
      case CanvasSelectionHandle.topRight:
      case CanvasSelectionHandle.rightCenter:
      case CanvasSelectionHandle.bottomRight:
      case CanvasSelectionHandle.bottomCenter:
      case CanvasSelectionHandle.bottomLeft:
      case CanvasSelectionHandle.leftCenter:
        final originalBounds = _selectionHandleOriginalBounds;
        final originalRegion = _selectionHandleOriginalRegion;
        if (originalBounds == null || originalRegion == null) {
          return;
        }

        final screenDelta = event.localPosition - _selectionHandleStartScreen;
        final pixelDeltaX = screenDelta.dx / pixelWidth;
        final pixelDeltaY = screenDelta.dy / pixelHeight;

        // Shift keeps the aspect ratio, Alt resizes around the center. Read
        // live so pressing or releasing them mid-drag takes effect.
        final keyboard = HardwareKeyboard.instance;
        final resized = resizeSelectionBounds(
          original: originalBounds,
          handle: handle,
          dx: pixelDeltaX,
          dy: pixelDeltaY,
          keepAspect: keyboard.isShiftPressed,
          fromCenter: keyboard.isAltPressed,
        );
        final newRect = Rect.fromLTRB(
          resized.left.roundToDouble(),
          resized.top.roundToDouble(),
          math.max(
              resized.left.roundToDouble() + 1, resized.right.roundToDouble()),
          math.max(
              resized.top.roundToDouble() + 1, resized.bottom.roundToDouble()),
        );
        final newRegion = SelectionRegion(
          path: Path()..addRect(newRect),
          bounds: newRect,
          shape: SelectionShape.rectangle,
        );
        final scaleX = newRect.width / originalBounds.width;
        final scaleY = newRect.height / originalBounds.height;
        final pivot = originalBounds.center;

        _config.onSelectionResize?.call(
          newRegion,
          originalRegion,
          Rect.fromLTWH(0, 0, scaleX, scaleY),
          Offset(pivot.dx, pivot.dy),
        );
        controller.setSelection(newRegion);
        break;
    }
  }

  void _finishSelectionHandleInteraction() {
    final handle = _activeSelectionHandle;
    if (handle == null) {
      return;
    }

    switch (handle) {
      case CanvasSelectionHandle.move:
      case CanvasSelectionHandle.rotate:
      case CanvasSelectionHandle.topLeft:
      case CanvasSelectionHandle.topCenter:
      case CanvasSelectionHandle.topRight:
      case CanvasSelectionHandle.rightCenter:
      case CanvasSelectionHandle.bottomRight:
      case CanvasSelectionHandle.bottomCenter:
      case CanvasSelectionHandle.bottomLeft:
      case CanvasSelectionHandle.leftCenter:
        _config.onTransformEnd?.call();
        _clearRotationState();
        break;
      case CanvasSelectionHandle.anchor:
        _config.onAnchorChangeEnd?.call();
        break;
    }

    _clearSelectionHandleInteraction();
  }

  void _handleCurveToolInteraction(Offset position, int pointer) {
    if (_config.currentTool != PixelTool.curve) return;

    final wasCurveActive = toolManager.isCurveActive;
    final wasCurveDefining = toolManager.isCurveDefining;
    final details = _createDrawDetails(position);

    if (!wasCurveActive) {
      // First tap of a new curve — open a batch so the commit produces
      // exactly one undo entry and goes through the normal commit path.
      gestureHandler.beginCurveDrawing();
    }

    toolManager.handleCurveTap(details, controller);

    if (!toolManager.isCurveActive) {
      // Curve was committed by this tap — finalize the batch.
      gestureHandler.markCurveDrawingFinished();
      gestureHandler.finishDrawing();
      controller.clearCurvePoints();
      _curveDefiningPointer = null;
      _curveDefiningStart = null;
      _curveDefiningDidDrag = false;
    } else if (!wasCurveDefining && toolManager.isCurveDefining) {
      // This tap was the second one — defining just started. Track the
      // pointer so we can commit on its release if the user drags.
      _curveDefiningPointer = pointer;
      _curveDefiningStart = position;
      _curveDefiningDidDrag = false;
    }
  }

  PixelDrawDetails _createDrawDetails(
    Offset position, {
    Color? colorOverride,
  }) {
    return PixelDrawDetails(
      position: position,
      size: _getCanvasSize(),
      width: _config.width,
      height: _config.height,
      currentLayer: _config.currentLayer,
      color: colorOverride ?? _config.currentColor,
      strokeWidth: _config.brushSize,
      brushShape: _config.brushShape,
      pixelPerfect: _config.pixelPerfect,
      modifier: _config.modifier,
      onStrokeUpdated: controller.setStrokePreview,
      onPixelsUpdated: (pixels) {
        if (_config.currentTool != PixelTool.select &&
            _config.currentTool != PixelTool.ellipseSelect &&
            _config.currentTool != PixelTool.lasso &&
            _config.currentTool != PixelTool.smartSelect) {
          controller.setPreviewPixels(pixels);
        }
      },
    );
  }

  bool _shouldShowHoverPreview(PixelTool tool) {
    return [
      PixelTool.pencil,
      PixelTool.eraser,
      PixelTool.line,
      PixelTool.rectangle,
      PixelTool.circle,
      PixelTool.sprayPaint,
      PixelTool.curve,
    ].contains(tool);
  }

  void _updateHoverPreview(Offset? position) {
    if (position == null ||
        !_config.showBrushOutline ||
        !_shouldShowHoverPreview(_config.currentTool)) {
      _lastHoverCell = null;
      controller.setHoverPosition(null);
      return;
    }

    final canvasSize = _getCanvasSize();
    final cell = controller.getPixelCoordinates(position, canvasSize);
    if (cell == _lastHoverCell) {
      return;
    }
    _lastHoverCell = cell;

    List<PixelPoint<int>> previewPixels;

    if (_config.currentTool == PixelTool.sprayPaint) {
      previewPixels = toolManager.generateSprayPixels(
        position,
        _config.brushSize,
        _config.sprayIntensity,
        _config.currentColor.withValues(alpha: 0.5),
        canvasSize,
      );
    } else if (_config.currentTool == PixelTool.pencil ||
        _config.currentTool == PixelTool.eraser) {
      final stamped = stampPixels(
        center: PixelPoint(cell.x, cell.y),
        strokeWidth: _config.brushSize,
        shape: _config.brushShape,
        width: _config.width,
        height: _config.height,
        color: _config.currentColor.toARGB32(),
      );
      if (_config.modifier != null) {
        final seen = <int>{for (final p in stamped) p.y * _config.width + p.x};
        for (final p in List<PixelPoint<int>>.of(stamped)) {
          for (final mp in _config.modifier!.apply(p, _config.width, _config.height)) {
            if (mp.x >= 0 &&
                mp.x < _config.width &&
                mp.y >= 0 &&
                mp.y < _config.height &&
                seen.add(mp.y * _config.width + mp.x)) {
              stamped.add(mp);
            }
          }
        }
      }
      previewPixels = controller.filterPixelsInSelection(stamped);
    } else {
      previewPixels = toolManager.generateBrushStroke(
        position,
        position,
        _config.brushSize,
        _config.currentColor,
        canvasSize,
      );
    }

    controller.setHoverPosition(position, previewPixels: previewPixels);
  }
}
