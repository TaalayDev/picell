import 'dart:typed_data';
import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:picell/data/models/layer.dart';
import 'package:picell/data/models/selection_region.dart';
import 'package:picell/pixel/canvas/canvas_controller.dart';
import 'package:picell/pixel/canvas/canvas_gesture_handler.dart';
import 'package:picell/pixel/canvas/layer_cache_manager.dart';
import 'package:picell/pixel/canvas/pixel_viewport_controller.dart';
import 'package:picell/pixel/canvas/tool_drawing_manager.dart';
import 'package:picell/pixel/effects/effects.dart';
import 'package:picell/pixel/pixel_point.dart';
import 'package:picell/pixel/tools.dart';
import 'package:picell/pixel/tools/mirror_modifier.dart';

void main() {
  late PixelCanvasController canvas;
  late CanvasGestureHandler handler;
  late Layer layer;
  late List<List<PixelPoint<int>>> commits;
  late int updates;
  late int finishes;
  late PixelTool tool;
  late bool perfect;
  Modifier? modifier;

  PixelDrawDetails at(int x, int y) => PixelDrawDetails(
        position: Offset(x + .5, y + .5),
        size: const Size.square(16),
        width: 16,
        height: 16,
        currentLayer: layer,
        color: const Color(0xff000000),
        modifier: modifier,
        pixelPerfect: perfect,
        onPixelsUpdated: canvas.setPreviewPixels,
        onStrokeUpdated: canvas.setStrokePreview,
      );
  void down(int x, int y) => handler.handlePointerDown(const PointerDownEvent(pointer: 1), tool, at(x, y));
  void move(int x, int y) => handler.handlePointerMove(const PointerMoveEvent(pointer: 1), tool, at(x, y));
  void up(int x, int y) => handler.handlePointerUp(const PointerUpEvent(pointer: 1), tool, at(x, y));

  setUp(() {
    layer = Layer(layerId: 1, id: 'a', name: 'Test', pixels: Uint32List(256));
    final cache = LayerCacheManager(width: 16, height: 16);
    final viewport = PixelViewportController();
    canvas = PixelCanvasController(width: 16, height: 16, layers: [layer], currentLayerIndex: 0, cacheManager: cache);
    addTearDown(cache.dispose);
    addTearDown(viewport.dispose);
    addTearDown(canvas.dispose);
    commits = [];
    updates = finishes = 0;
    tool = PixelTool.pencil;
    perfect = false;
    modifier = null;
    canvas.addListener(() => updates++);
    handler = CanvasGestureHandler(
        controller: canvas,
        toolManager: ToolDrawingManager(width: 16, height: 16),
        viewportController: viewport,
        onStartDrawing: () {},
        onFinishDrawing: () => finishes++,
        onDrawShape: commits.add);
  });

  for (final type in [PixelTool.pencil, PixelTool.eraser]) {
    testWidgets('$type keeps both turns and publishes once per frame', (tester) async {
      tool = type;
      down(1, 1);
      expect(updates, 1);
      final preview = canvas.previewPixels;
      move(3, 1);
      move(3, 1);
      move(3, 3);
      move(5, 3);
      await tester.pump();
      expect(updates, 2);
      expect(identical(preview, canvas.previewPixels), isTrue);
      expect(preview.map((p) => (p.x, p.y)), [(1, 1), (2, 1), (3, 1), (3, 2), (3, 3), (4, 3), (5, 3)]);
      move(5, 5);
      up(6, 5);
      await tester.pump();
      expect(finishes, 1);
      expect(commits.single, canvas.previewPixels);
      expect(commits.single.map((p) => (p.x, p.y)).toList().sublist(7), [(5, 4), (5, 5), (6, 5)]);
      expect(commits.single.map((p) => p.color), everyElement(type == PixelTool.pencil ? 0xff000000 : 0));
    });
  }

  testWidgets('clipped mirrored corner rolls back only its last stamp', (tester) async {
    perfect = true;
    modifier = const MirrorModifier(MirrorAxis.vertical);
    const bounds = Rect.fromLTWH(8, 0, 8, 16);
    canvas
        .setSelection(SelectionRegion(path: Path()..addRect(bounds), bounds: bounds, shape: SelectionShape.rectangle));
    down(1, 1);
    move(2, 1);
    await tester.pump();
    expect(canvas.previewPixels.map((p) => p.x), [14, 13]);
    move(2, 2);
    await tester.pump();
    expect(canvas.previewPixels.map((p) => (p.x, p.y)), [(14, 1), (13, 2)]);
    canvas.clearSelection();
    move(2, 3);
    up(2, 3);
    expect(commits.single.map((p) => (p.x, p.y)), [(1, 1), (14, 1), (2, 2), (13, 2), (2, 3), (13, 3)]);
    await tester.pump();
  });

  testWidgets('cancellation discards queued turns before another stroke', (tester) async {
    down(0, 0);
    move(5, 5);
    handler.handlePointerCancel(const PointerCancelEvent(pointer: 1), tool, at(5, 5));
    down(8, 8);
    move(8, 9);
    await tester.pump();
    up(8, 9);
    expect(commits.single.map((p) => (p.x, p.y)), [(8, 8), (8, 9)]);
  });

  testWidgets('pinch takeover leaves no stray mark', (tester) async {
    down(0, 0);
    move(5, 5);
    handler.handlePointerDown(const PointerDownEvent(pointer: 2), tool, at(4, 4));
    await tester.pump();
    expect(canvas.previewPixels, isEmpty);
    expect(commits, isEmpty);
  });

  testWidgets('frame grouping cannot change mirrored pixel-perfect output', (tester) async {
    perfect = true;
    modifier = const MirrorModifier(MirrorAxis.both);
    const path = [(1, 0), (1, 1), (5, 1), (5, 2), (9, 2), (8, 2), (8, 3), (9, 3), (9, 2), (1, 2), (1, 1)];
    for (final batch in [1, 2, 4, 20]) {
      down(0, 0);
      for (var i = 0; i < path.length; i++) {
        move(path[i].$1, path[i].$2);
        if ((i + 1) % batch == 0) await tester.pump();
      }
      up(1, 1);
      expect(commits.last, commits.first);
    }
    await tester.pump();
    expect(finishes, 4);
  });

  test('effect feedback draws only the unprocessed suffix and invalidates corrections', () async {
    final effectLayer = layer.copyWith(effects: [
      BrightnessEffect({'value': 0.2})
    ]);
    final controller = PixelCanvasController(
        width: 16, height: 16, layers: [effectLayer], currentLayerIndex: 0, cacheManager: canvas.cacheManager);
    addTearDown(controller.dispose);
    final pixels = [PixelPoint(1, 1, color: 0xff304050)];
    controller.setStrokePreview(pixels, 0);
    expect(controller.pendingPreviewStart, 0);
    for (var i = 0; i < 100 && !controller.hasFreshLivePreviewImage; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
    expect(controller.hasFreshLivePreviewImage, isTrue);
    pixels.add(PixelPoint(2, 1, color: 0xff304050));
    controller.setStrokePreview(pixels, 1);
    expect(controller.pendingPreviewStart, 1);
    expect(controller.hasLivePreviewImage, isTrue);
    pixels[0] = PixelPoint(1, 2, color: 0xff304050);
    controller.setStrokePreview(pixels, 0);
    expect(controller.pendingPreviewStart, 0);
    expect(controller.hasLivePreviewImage, isFalse);
    controller.clearPreviewPixels();
    expect(controller.previewPixels, isEmpty);
  });

  testWidgets('scale gesture takeover cancels the pending stroke', (tester) async {
    handler.handleScaleStart(ScaleStartDetails(pointerCount: 1), tool, at(0, 0));
    handler.handleScaleUpdate(ScaleUpdateDetails(pointerCount: 1), tool, at(2, 2));
    handler.handleScaleStart(ScaleStartDetails(pointerCount: 2), tool, at(2, 2));
    await tester.pump();
    expect(canvas.previewPixels, isEmpty);
    expect(commits, isEmpty);
    expect(finishes, 1);
  });

  test('a queued layer refresh cannot clear the next stroke', () async {
    down(0, 0);
    up(0, 0);
    layer = layer.copyWith(pixels: Uint32List(256)..[0] = 0xff000000);
    canvas.updateLayers([layer]);
    down(4, 4);
    await Future<void>.delayed(Duration.zero);
    expect(canvas.previewPixels.single.x, 4);
    up(4, 4);
    expect(commits.map((points) => points.single.x), [0, 4]);
  });

  for (final kind in [PointerDeviceKind.stylus, PointerDeviceKind.invertedStylus]) {
    testWidgets('$kind survives touch down, cancel and release', (tester) async {
      handler.inputMode = GestureInputMode.stylusOnly;
      down(0, 0);
      handler.handlePointerDown(PointerDownEvent(pointer: 2, kind: kind), tool, at(1, 1));
      handler.handlePointerMove(PointerMoveEvent(pointer: 2, kind: kind), tool, at(3, 1));
      up(0, 0);
      down(9, 9);
      handler.handlePointerCancel(const PointerCancelEvent(pointer: 1), tool, at(9, 9));
      await tester.pump();
      expect(handler.activePointerCount, 1);
      handler.handlePointerUp(PointerUpEvent(pointer: 2, kind: kind), tool, at(3, 2));
      expect(commits.single.map((p) => (p.x, p.y)), [(1, 1), (2, 1), (3, 1), (3, 2)]);
      expect(finishes, 1);
    });
  }
}
