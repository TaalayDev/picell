import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../../pixel/tools.dart';
import '../pixel_point.dart';
import 'canvas_controller.dart';
import 'pixel_viewport_controller.dart';
import 'tool_drawing_manager.dart';

/// Input mode for touch/stylus handling
enum GestureInputMode {
  /// Both touch and stylus can draw
  standard,

  /// Only stylus can draw, touch is for navigation only
  stylusOnly,
}

class CanvasGestureHandler {
  final PixelCanvasController controller;
  final ToolDrawingManager toolManager;
  PixelViewportController viewportController;

  final VoidCallback onStartDrawing;
  final VoidCallback onFinishDrawing;
  final VoidCallback? onCancelDrawing;
  final Function(List<PixelPoint<int>>) onDrawShape;
  final Function(Offset)? onStartPixelDrag;
  final Function(Offset)? onPixelDrag;
  final Function(Offset)? onPixelDragEnd;
  final VoidCallback? onUndo;

  /// Current input mode - determines how touch vs stylus is handled
  GestureInputMode inputMode = GestureInputMode.standard;

  /// Whether two-finger tap undo is enabled
  bool twoFingerUndoEnabled = true;

  /// Whether raw two-pointer navigation should be handled inside the canvas.
  /// When false, parent viewport runtime owns pinch/pan.
  bool enableMultiTouchViewportNavigation = true;

  int _pointerCount = 0;
  Offset? _panStartPosition;
  // Move-tool drag distance since the pointer went down, in canvas pixels.
  Offset _pixelDragDelta = Offset.zero;
  Offset? _twoFingerStartFocalPoint;
  int? _twoFingerStartTimeMs;
  double? _initialTwoFingerScale;
  bool _isTwoFingerPotentiallyUndo = false;
  Offset _normalizedOffset = Offset.zero;
  // Stored once when two fingers land; used for scale ratio in the raw-pointer path.
  double _initialTwoPointerDistance = 0.0;

  bool _isDrawingActive = false;

  final Map<int, PointerEvent> _activePointers = {};
  bool _isRawPointerDrawing = false;

  // Keep turns between frames for freehand tools. Endpoint-based tools
  // still only need the most recent position.
  List<PixelDrawDetails> _pendingMoves = [];
  PixelTool? _pendingMoveTool;
  bool _moveFlushScheduled = false;

  /// Separate flag for selection tools — they don't trigger onStartDrawing/onFinishDrawing.
  bool _isSelectionDrawingActive = false;

  bool get hasActivePointers => _activePointers.isNotEmpty;
  int get activePointerCount => _activePointers.length;

  bool _canDrawWithPointer(PointerDeviceKind kind) {
    if (inputMode == GestureInputMode.standard) return true;
    return _isStylus(kind);
  }

  bool _isStylus(PointerDeviceKind kind) =>
      kind == PointerDeviceKind.stylus || kind == PointerDeviceKind.invertedStylus;

  bool _shouldUseForNavigation(PointerDeviceKind kind) {
    if (inputMode == GestureInputMode.standard) return false;
    return kind == PointerDeviceKind.touch;
  }

  /// Returns true for all selection tools (rect, ellipse, lasso, magic wand).
  bool _isSelectionTool(PixelTool tool) {
    return tool == PixelTool.select ||
        tool == PixelTool.ellipseSelect ||
        tool == PixelTool.lasso ||
        tool == PixelTool.smartSelect;
  }

  /// Tools whose gestures don't run inside a drawing batch: selections, and
  /// the gradient, which commits itself (possibly long after release).
  bool _isUnbatchedTool(PixelTool tool) =>
      _isSelectionTool(tool) || tool == PixelTool.gradient;

  CanvasGestureHandler({
    required this.controller,
    required this.toolManager,
    required this.viewportController,
    required this.onStartDrawing,
    required this.onFinishDrawing,
    required this.onDrawShape,
    this.onCancelDrawing,
    this.onStartPixelDrag,
    this.onPixelDrag,
    this.onPixelDragEnd,
    this.onUndo,
  });

  void _scheduleDrawingMove(PixelTool tool, PixelDrawDetails details) {
    if (_pendingMoveTool != tool ||
        (tool != PixelTool.pencil && tool != PixelTool.eraser)) {
      _pendingMoves.clear();
    }
    if (_pendingMoves.isNotEmpty) {
      final last = _pendingMoves.last;
      if (last.pixelPosition == details.pixelPosition &&
          last.strokeWidth == details.strokeWidth &&
          last.brushShape == details.brushShape &&
          last.pixelPerfect == details.pixelPerfect &&
          last.modifier == details.modifier) {
        return;
      }
    }
    _pendingMoveTool = tool;
    _pendingMoves.add(details);
    if (_moveFlushScheduled) return;
    _moveFlushScheduled = true;
    SchedulerBinding.instance.scheduleFrameCallback((_) {
      _moveFlushScheduled = false;
      _flushPendingMove();
    });
  }

  /// Drain before release so the final segment uses the last sampled turn.
  void _flushPendingMove() {
    final tool = _pendingMoveTool;
    if (tool == null) return;
    final moves = _pendingMoves;
    _pendingMoves = [];
    _pendingMoveTool = null;
    if (_isRawPointerDrawing || _isSelectionDrawingActive || _isDrawingActive) {
      if (tool == PixelTool.pencil || tool == PixelTool.eraser) {
        toolManager.continueFreehand(tool, moves);
      } else {
        toolManager.continueDrawing(tool, moves.last);
      }
    }
  }

  void _discardPendingMove() {
    _pendingMoveTool = null;
    _pendingMoves.clear();
  }

  void handleScaleStart(ScaleStartDetails details, PixelTool currentTool,
      PixelDrawDetails drawDetails) {
    _pointerCount = details.pointerCount;

    if (_pointerCount == 1) {
      _handleSingleFingerStart(details, currentTool, drawDetails);
    } else if (_pointerCount == 2) {
      _handleTwoFingerStart(details, currentTool);
    }
  }

  void handleScaleUpdate(ScaleUpdateDetails details, PixelTool currentTool,
      PixelDrawDetails drawDetails) {
    _pointerCount = details.pointerCount;

    if (_pointerCount == 1) {
      _handleSingleFingerUpdate(details, currentTool, drawDetails);
    } else if (_pointerCount == 2) {
      _handleTwoFingerUpdate(details);
    }
  }

  void handleScaleEnd(ScaleEndDetails details, PixelTool currentTool,
      PixelDrawDetails drawDetails) {
    final wasUndoAttempt = _isTwoFingerPotentiallyUndo;
    final startTimeForUndo = _twoFingerStartTimeMs;
    final currentPointerCountAtEnd = _pointerCount;

    _resetTwoFingerState();

    if (wasUndoAttempt &&
        startTimeForUndo != null &&
        currentPointerCountAtEnd == 2) {
      if (_handleUndoGesture(startTimeForUndo)) {
        _pointerCount = 0;
        _isDrawingActive = false;
        return;
      }
    }

    if (_pointerCount == 1) {
      _handleSingleFingerEnd(currentTool, drawDetails);
    }

    _pointerCount = 0;
  }

  void handleTapDown(TapDownDetails details, PixelTool currentTool,
      PixelDrawDetails drawDetails) {
    if (_shouldHandleDirectTap(currentTool)) {
      onStartDrawing();
      toolManager.handleTap(currentTool, drawDetails);
      if (_shouldFinishImmediately(currentTool)) {
        _finishDrawing();
      }
    } else if (currentTool == PixelTool.pen) {
      _handlePenTap(drawDetails);
    } else if (currentTool == PixelTool.curve) {
      toolManager.handleCurveTap(drawDetails, controller);
      if (!toolManager.isCurveActive) {
        _finishDrawing();
      }
    } else if (_isUnbatchedTool(currentTool)) {
      toolManager.startDrawing(currentTool, drawDetails);
      _isDrawingActive = true;
    } else if (currentTool != PixelTool.drag) {
      _startDrawing(currentTool, drawDetails);
    }
  }

  void handleTapUp(TapUpDetails details, PixelTool currentTool,
      PixelDrawDetails drawDetails) {
    _flushPendingMove();
    if (currentTool == PixelTool.pen || currentTool == PixelTool.curve) {
      return;
    }
    if (!_shouldHandleDirectTap(currentTool) &&
        !_isUnbatchedTool(currentTool)) {
      _finishDrawing();
    } else if (_isUnbatchedTool(currentTool) && _isDrawingActive) {
      toolManager.endDrawing(currentTool, drawDetails);
      _isDrawingActive = false;
    }
  }

  void handleCurveTap(TapDownDetails details, PixelTool currentTool,
      PixelDrawDetails drawDetails) {
    if (currentTool == PixelTool.curve) {
      toolManager.handleCurveTap(drawDetails, controller);
    }
  }

  void handleCurveMove(
      Offset position, PixelTool currentTool, PixelDrawDetails drawDetails) {
    if (currentTool == PixelTool.curve) {
      toolManager.handleCurveMove(drawDetails, controller);
    }
  }

  void _handleSingleFingerStart(ScaleStartDetails details,
      PixelTool currentTool, PixelDrawDetails drawDetails) {
    if (currentTool == PixelTool.drag) {
      _panStartPosition = details.localFocalPoint;
      _pixelDragDelta = Offset.zero;
      onStartPixelDrag?.call(Offset.zero);
    } else if (_isUnbatchedTool(currentTool) && !_isDrawingActive) {
      toolManager.startDrawing(currentTool, drawDetails);
      _isDrawingActive = true;
    } else if (!_isDrawingActive) {
      onStartDrawing();
      toolManager.startDrawing(currentTool, drawDetails);
      _isDrawingActive = true;
    }
  }

  void _handleSingleFingerUpdate(ScaleUpdateDetails details,
      PixelTool currentTool, PixelDrawDetails drawDetails) {
    if (currentTool == PixelTool.drag) {
      _pixelDragDelta = (details.localFocalPoint - _panStartPosition!) / _pixelSize(drawDetails);
      onPixelDrag?.call(_pixelDragDelta);
    } else if (currentTool == PixelTool.curve) {
      if (toolManager.isCurveDefining) {
        toolManager.handleCurveMove(drawDetails, controller);
      }
    } else if (_isDrawingActive) {
      _scheduleDrawingMove(currentTool, drawDetails);
    }
  }

  void _handleSingleFingerEnd(
      PixelTool currentTool, PixelDrawDetails drawDetails) {
    _flushPendingMove();
    if (currentTool == PixelTool.drag) {
      onPixelDragEnd?.call(_pixelDragDelta);
    } else if (_isUnbatchedTool(currentTool) && _isDrawingActive) {
      toolManager.endDrawing(currentTool, drawDetails);
    } else if (_isDrawingActive) {
      toolManager.endDrawing(currentTool, drawDetails);
      _finishDrawing();
    }
    _isDrawingActive = false;
  }

  void _handleTwoFingerStart(ScaleStartDetails details, PixelTool currentTool) {
    if (_isUnbatchedTool(currentTool) && _isDrawingActive) {
      _cancelSelectionDrawing(currentTool);
    } else if (_isDrawingActive) {
      _discardPendingMove();
      controller.clearPreviewPixels();
      (onCancelDrawing ?? onFinishDrawing).call();
      _isDrawingActive = false;
    }
    _twoFingerStartFocalPoint = details.localFocalPoint;
    _twoFingerStartTimeMs = DateTime.now().millisecondsSinceEpoch;
    _initialTwoFingerScale = controller.zoomLevel;
    _isTwoFingerPotentiallyUndo = true;
    _normalizedOffset =
        (controller.offset - details.localFocalPoint) / controller.zoomLevel;
  }

  void _handleTwoFingerUpdate(ScaleUpdateDetails details) {
    if (_isTwoFingerPotentiallyUndo) {
      final distanceMoved =
          (details.localFocalPoint - _twoFingerStartFocalPoint!).distance;
      if (distanceMoved > 12.0 || (details.scale - 1.0).abs() > 0.05) {
        _isTwoFingerPotentiallyUndo = false;
      }
    }

    // Don't commit zoom/pan while we're still deciding if this is a tap-to-undo.
    // This prevents a visual canvas jump if undo fires.
    if (_isTwoFingerPotentiallyUndo) return;

    final newScale = (_initialTwoFingerScale! * details.scale).clamp(0.5, 10.0);
    final newOffset = details.localFocalPoint + _normalizedOffset * newScale;

    viewportController.setViewport(newScale, newOffset);
  }

  bool _handleUndoGesture(int startTimeForUndo) {
    if (!twoFingerUndoEnabled) return false;

    final endTimeMs = DateTime.now().millisecondsSinceEpoch;
    final durationMs = endTimeMs - startTimeForUndo;

    if (durationMs < 350) {
      debugPrint("Two-finger tap for UNDO detected. Duration: $durationMs ms");
      onUndo?.call();
      return true;
    }
    return false;
  }

  void _startDrawing(PixelTool currentTool, PixelDrawDetails drawDetails) {
    onStartDrawing();
    toolManager.startDrawing(currentTool, drawDetails);
    _isDrawingActive = true;
  }

  void _finishDrawing() {
    final previewPixels = List<PixelPoint<int>>.from(controller.previewPixels);
    if (previewPixels.isNotEmpty) {
      onDrawShape(previewPixels);
    }
    onFinishDrawing();
    _isDrawingActive = false;
  }

  void finishDrawing() {
    _flushPendingMove();
    if (_isRawPointerDrawing) {
      _finishRawPointerDrawing();
    } else {
      _finishDrawing();
    }
  }

  void _resetTwoFingerState() {
    _isTwoFingerPotentiallyUndo = false;
    _twoFingerStartFocalPoint = null;
    _twoFingerStartTimeMs = null;
    _initialTwoFingerScale = null;
    _initialTwoPointerDistance = 0.0;
  }

  /// Size of one canvas pixel in the canvas widget's local coordinates.
  double _pixelSize(PixelDrawDetails details) {
    final size = details.size.width / math.max(details.width, 1);
    return size <= 0 ? 1.0 : size;
  }

  bool _shouldHandleDirectTap(PixelTool tool) {
    return tool == PixelTool.fill || tool == PixelTool.eyedropper;
  }

  bool _shouldFinishImmediately(PixelTool tool) {
    return tool == PixelTool.fill || tool == PixelTool.eyedropper;
  }

  // ── Raw pointer handling (used by Listener, not GestureDetector) ──

  void handlePointerDown(PointerDownEvent event, PixelTool currentTool,
      PixelDrawDetails drawDetails) {
    // Touch contacts must not cancel a pen stroke or turn it into undo.
    if (currentTool == PixelTool.pencil || currentTool == PixelTool.eraser) {
      if (event.kind == PointerDeviceKind.touch &&
          _activePointers.values.any((p) => _isStylus(p.kind))) {
        return;
      }
      if (_isStylus(event.kind) &&
          _activePointers.isNotEmpty &&
          _activePointers.values.every((p) => p.kind == PointerDeviceKind.touch)) {
        _discardPendingMove();
        if (_isRawPointerDrawing) {
          controller.clearPreviewPixels();
          (onCancelDrawing ?? onFinishDrawing).call();
        }
        _activePointers.clear();
        _resetPointerState();
      }
    }
    _activePointers[event.pointer] = event;
    final pointerCount = _activePointers.length;

    if (pointerCount == 1) {
      _handleSinglePointerDown(event, currentTool, drawDetails);
    } else if (pointerCount == 2) {
      _handleTwoPointerDown(event, currentTool);
    }
  }

  void handlePointerMove(PointerMoveEvent event, PixelTool currentTool,
      PixelDrawDetails drawDetails) {
    if (!_activePointers.containsKey(event.pointer)) return;

    _activePointers[event.pointer] = event;
    final pointerCount = _activePointers.length;

    if (pointerCount == 1) {
      _handleSinglePointerMove(event, currentTool, drawDetails);
    } else if (pointerCount == 2) {
      _handleTwoPointerMove(event, currentTool);
    }
  }

  void handlePointerUp(PointerUpEvent event, PixelTool currentTool,
      PixelDrawDetails drawDetails) {
    if (_activePointers.remove(event.pointer) == null) return;
    final pointerCount = _activePointers.length;

    if (pointerCount == 0) {
      _handleAllPointersUp(event, currentTool, drawDetails);
    } else if (pointerCount == 1) {
      _handleMultiToSinglePointer(currentTool);
    }
  }

  void _handleSinglePointerDown(PointerDownEvent event, PixelTool currentTool,
      PixelDrawDetails drawDetails) {
    final pointerKind = event.kind;
    final canDraw = _canDrawWithPointer(pointerKind);
    final shouldNavigate = _shouldUseForNavigation(pointerKind);

    if (shouldNavigate || currentTool == PixelTool.drag) {
      _panStartPosition = event.position;
      if (currentTool == PixelTool.drag) {
        _pixelDragDelta = Offset.zero;
        onStartPixelDrag?.call(Offset.zero);
      }
      return;
    }

    if (!canDraw) return;

    if (_shouldHandleDirectTap(currentTool)) {
      onStartDrawing();
      toolManager.handleTap(currentTool, drawDetails);
      if (_shouldFinishImmediately(currentTool)) {
        _finishDrawing();
      }
    } else if (currentTool == PixelTool.pen) {
      _handlePenTap(drawDetails);
    } else if (_isUnbatchedTool(currentTool)) {
      // Selection tools and the gradient: no batch / undo capture here
      toolManager.startDrawing(currentTool, drawDetails);
      _isSelectionDrawingActive = true;
    } else {
      onStartDrawing();
      toolManager.startDrawing(currentTool, drawDetails);
      _isRawPointerDrawing = true;
    }
  }

  void _handleSinglePointerMove(PointerMoveEvent event, PixelTool currentTool,
      PixelDrawDetails drawDetails) {
    final pointerKind = event.kind;
    final shouldNavigate = _shouldUseForNavigation(pointerKind);

    if (shouldNavigate && _panStartPosition != null) {
      final newOffset = controller.offset + event.delta;
      viewportController.setViewport(controller.zoomLevel, newOffset);
      return;
    }

    if (currentTool == PixelTool.drag && _panStartPosition != null) {
      _pixelDragDelta += event.localDelta / _pixelSize(drawDetails);
      onPixelDrag?.call(_pixelDragDelta);
    } else if (currentTool == PixelTool.curve) {
      if (toolManager.isCurveDefining) {
        toolManager.handleCurveMove(drawDetails, controller);
      }
    } else if (_isSelectionDrawingActive) {
      _scheduleDrawingMove(currentTool, drawDetails);
    } else if (_isRawPointerDrawing) {
      _scheduleDrawingMove(currentTool, drawDetails);
    }
  }

  void _handleTwoPointerDown(PointerDownEvent event, PixelTool currentTool) {
    _discardPendingMove();
    if (_isRawPointerDrawing) {
      // A second finger landed — discard the in-progress single-finger stroke
      // (preview pixels and the undo snapshot saved at onStartDrawing) so
      // two-finger tap-to-undo doesn't leave stray state from the first finger.
      controller.clearPreviewPixels();
      (onCancelDrawing ?? onFinishDrawing).call();
      _isRawPointerDrawing = false;
    }
    if (_isSelectionDrawingActive) {
      // Cancel ongoing selection if user adds a second finger
      _cancelSelectionDrawing(currentTool);
    }

    final pointers = _activePointers.values.toList();
    if (pointers.length >= 2) {
      final pointer1 = pointers[0];
      final pointer2 = pointers[1];
      final focalPoint = Offset(
        (pointer1.localPosition.dx + pointer2.localPosition.dx) / 2,
        (pointer1.localPosition.dy + pointer2.localPosition.dy) / 2,
      );

      // Always capture undo-tracking state so two-finger tap-to-undo works
      // even when zoom/pan is delegated to a parent viewport.
      _twoFingerStartFocalPoint = focalPoint;
      _twoFingerStartTimeMs = DateTime.now().millisecondsSinceEpoch;
      _isTwoFingerPotentiallyUndo = true;
      _initialTwoPointerDistance = _getCurrentTwoPointerDistance();

      if (enableMultiTouchViewportNavigation) {
        _initialTwoFingerScale = controller.zoomLevel;
        _normalizedOffset =
            (controller.offset - focalPoint) / controller.zoomLevel;
      }
    }
  }

  void _handleTwoPointerMove(PointerMoveEvent event, PixelTool currentTool) {
    final pointers = _activePointers.values.toList();
    if (pointers.length < 2) return;

    final pointer1 = pointers[0];
    final pointer2 = pointers[1];

    final currentFocalPoint = Offset(
      (pointer1.localPosition.dx + pointer2.localPosition.dx) / 2,
      (pointer1.localPosition.dy + pointer2.localPosition.dy) / 2,
    );

    final currentDistance =
        (pointer1.localPosition - pointer2.localPosition).distance;
    // Use the distance captured when both fingers first touched (not current).
    final initialDistance = _initialTwoPointerDistance;

    if (_isTwoFingerPotentiallyUndo && _twoFingerStartFocalPoint != null) {
      final distanceMoved =
          (currentFocalPoint - _twoFingerStartFocalPoint!).distance;
      final scaleChange = initialDistance > 0
          ? (currentDistance / initialDistance - 1.0).abs()
          : 0.0;

      if (distanceMoved > 12.0 || scaleChange > 0.05) {
        _isTwoFingerPotentiallyUndo = false;
      }
    }

    if (!enableMultiTouchViewportNavigation) return;

    // Don't commit zoom/pan while we're still deciding if this is a tap-to-undo.
    if (_isTwoFingerPotentiallyUndo) return;

    if (initialDistance > 0 && _initialTwoFingerScale != null) {
      final scale = currentDistance / initialDistance;
      final newScale = (_initialTwoFingerScale! * scale).clamp(0.5, 10.0);
      final newOffset = currentFocalPoint + _normalizedOffset * newScale;

      viewportController.setViewport(newScale, newOffset);
    }
  }

  void _handleAllPointersUp(PointerUpEvent event, PixelTool currentTool,
      PixelDrawDetails drawDetails) {
    if (_isTwoFingerPotentiallyUndo && _twoFingerStartTimeMs != null) {
      if (_handleUndoGesture(_twoFingerStartTimeMs!)) {
        _discardPendingMove();
        _resetPointerState();
        return;
      }
    }

    _flushPendingMove();

    if (currentTool == PixelTool.drag) {
      onPixelDragEnd?.call(_pixelDragDelta);
    } else if (_isSelectionDrawingActive) {
      toolManager.endDrawing(currentTool, drawDetails);
      _isSelectionDrawingActive = false;
    } else if (_isRawPointerDrawing) {
      toolManager.endDrawing(currentTool, drawDetails);
      _finishRawPointerDrawing();
    }

    _resetPointerState();
  }

  void _handleMultiToSinglePointer(PixelTool currentTool) {
    if (!_isTwoFingerPotentiallyUndo) {
      // Gesture was confirmed as zoom/pan — safe to clear two-finger state.
      _resetTwoFingerState();
    }
    // If still potentially undo, preserve state so _handleAllPointersUp can
    // fire the undo when the last finger lifts.
  }

  void _finishRawPointerDrawing() {
    if (_isRawPointerDrawing) {
      final previewPixels =
          List<PixelPoint<int>>.from(controller.previewPixels);
      if (previewPixels.isNotEmpty) {
        onDrawShape(previewPixels);
      }
      onFinishDrawing();
      _isRawPointerDrawing = false;
    }
  }

  void _handlePenTap(PixelDrawDetails details) {
    if (!_isPenDrawingActive) {
      onStartDrawing();
      _isPenDrawingActive = true;
    }
    toolManager.handlePenTap(
      details,
      controller,
      onPathClosed: finishPenDrawing,
    );
  }

  /// True while all points of the current pen path share one drawing batch.
  bool get isPenDrawingActive => _isPenDrawingActive;
  bool _isPenDrawingActive = false;

  /// Commits the current pen preview as one undoable drawing operation.
  void finishPenDrawing() {
    if (!_isPenDrawingActive) return;
    _finishDrawing();
    _isPenDrawingActive = false;
  }

  /// Discards the current pen path and its pending drawing batch.
  void cancelPenDrawing() {
    if (!_isPenDrawingActive) return;
    controller.clearPreviewPixels();
    controller.setPenPoints([]);
    controller.setDrawingPenPath(false);
    (onCancelDrawing ?? onFinishDrawing).call();
    _isPenDrawingActive = false;
  }

  void _resetPointerState() {
    _isRawPointerDrawing = false;
    _isSelectionDrawingActive = false;
    _panStartPosition = null;
    _resetTwoFingerState();
  }

  void _cancelSelectionDrawing(PixelTool currentTool) {
    _discardPendingMove();
    if (currentTool == PixelTool.lasso) {
      toolManager.cancelLassoGesture();
    }
    if (currentTool == PixelTool.gradient) {
      toolManager.cancelGradientDrag();
    }
    toolManager.cancelSelectionGesture();
    _isSelectionDrawingActive = false;
    _isDrawingActive = false;
  }

  /// Returns the current distance between the two active pointers (local coords).
  /// Call this once when two fingers first land to capture the initial distance.
  double _getCurrentTwoPointerDistance() {
    if (_activePointers.length < 2) return 0.0;
    final pointers = _activePointers.values.toList();
    return (pointers[0].localPosition - pointers[1].localPosition).distance;
  }

  void handlePointerCancel(PointerCancelEvent event, PixelTool currentTool,
      PixelDrawDetails drawDetails) {
    if (_activePointers.remove(event.pointer) == null) return;
    _discardPendingMove();

    if (_activePointers.isEmpty) {
      if (currentTool == PixelTool.drag && _panStartPosition != null) {
        onPixelDragEnd?.call(_pixelDragDelta);
      }
      if (_isRawPointerDrawing) {
        controller.clearPreviewPixels();
        (onCancelDrawing ?? onFinishDrawing).call();
        _isRawPointerDrawing = false;
      }
      if (_isSelectionDrawingActive || _isDrawingActive) {
        _cancelSelectionDrawing(currentTool);
      } else if (currentTool == PixelTool.lasso && toolManager.isDrawingLasso) {
        // The gesture flag may already have been cleared by a multi-touch
        // transition, while the lasso tool still owns its one-point preview.
        _cancelSelectionDrawing(currentTool);
      }
      _resetPointerState();
    }
  }

  /// Begins a batched drawing for the curve tool. Called on the first tap of
  /// a curve so that the eventual commit goes through the normal batch path
  /// and produces a single undo entry.
  void beginCurveDrawing() {
    if (_isCurveDrawingActive) return;
    onStartDrawing();
    _isCurveDrawingActive = true;
  }

  /// True while a curve has been started but not yet committed or cancelled.
  bool get isCurveDrawingActive => _isCurveDrawingActive;
  bool _isCurveDrawingActive = false;

  /// Marks the curve batch as committed. Caller is responsible for invoking
  /// [finishDrawing] separately to actually flush the preview pixels.
  void markCurveDrawingFinished() {
    _isCurveDrawingActive = false;
  }

  void resetCurveTool({bool cancelBatch = true}) {
    toolManager.resetCurveTool();
    controller.clearCurvePoints();
    controller.clearPreviewPixels();
    if (cancelBatch && _isCurveDrawingActive) {
      _isCurveDrawingActive = false;
      (onCancelDrawing ?? onFinishDrawing).call();
    }
  }
}
