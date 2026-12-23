import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:picell/data/models/layer.dart';
import 'package:picell/data/models/selection_region.dart';
import 'package:picell/data/models/selection_state.dart';
import 'package:picell/l10n/strings.dart';
import 'package:picell/pixel/canvas/canvas_gesture_handler.dart';
import 'package:picell/pixel/canvas/canvas_host_runtime.dart';
import 'package:picell/pixel/canvas/canvas_render_host.dart';
import 'package:picell/pixel/canvas/canvas_surface_image_resolver.dart';
import 'package:picell/pixel/canvas/pixel_viewport_controller.dart';
import 'package:picell/pixel/pixel_canvas_state.dart';
import 'package:picell/pixel/providers/pixel_canvas_provider.dart';
import 'package:picell/pixel/tools.dart';
import 'package:picell/ui/widgets/painter/pixel_rotation_controls.dart';
import 'package:picell/ui/widgets/painter/pixel_viewport_gesture_layer.dart';
import 'package:picell/ui/widgets/painter/pixel_viewport_transform.dart';
import 'package:picell/ui/widgets/pixel_canvas_shortcuts.dart';

class _EditorState extends Fake implements PixelCanvasState {
  _EditorState(this.layers);
  @override
  final List<Layer> layers;
  @override
  bool get canUndo => false;
  @override
  bool get canRedo => false;
}

void main() {
  const desktop =
      TargetPlatformVariant(<TargetPlatform>{TargetPlatform.macOS, TargetPlatform.windows, TargetPlatform.linux});
  const space = LogicalKeyboardKey.space;
  late PixelViewportController view;
  late ValueNotifier<PixelTool> tool;
  late PixelCanvasHostRuntime runtime;
  late List<String> changes;
  late int undos;
  late List<(int, int)> lastCells;

  Future<void> mount(WidgetTester tester, PixelTool initial, {bool selection = false}) async {
    final layer = Layer(layerId: 1, id: 'one', name: 'Ink', pixels: Uint32List(16 * 16)..[136] = 0xff112233);
    final resolver = PixelCanvasSurfaceImageResolver();
    final focus = FocusNode();
    tool = ValueNotifier(initial);
    view = PixelViewportController();
    view.layout(stage: const Size(800, 600), canvas: const Size.square(320), rows: 16, devicePixelRatio: 1, padding: 0);
    changes = [];
    lastCells = [];
    undos = 0;
    const bounds = Rect.fromLTWH(3, 3, 10, 10);
    final selected = selection
        ? SelectionState(
            region: SelectionRegion(path: Path()..addRect(bounds), bounds: bounds, shape: SelectionShape.rectangle))
        : null;
    runtime = PixelCanvasHostRuntime.create(
      width: 16,
      height: 16,
      layers: [layer],
      currentLayerIndex: 0,
      currentTool: initial,
      viewportController: view,
      inputMode: GestureInputMode.standard,
      twoFingerUndoEnabled: true,
      enableMultiTouchViewportNavigation: false,
      selectionState: selected,
      callbacks: PixelCanvasHostCallbacks(
        getCurrentTool: () => tool.value,
        onStartDrawing: () => changes.add('start'),
        onFinishDrawing: () => changes.add('finish'),
        onCancelDrawing: () => changes.add('cancel'),
        onDrawShape: (cells) {
          lastCells = cells.map((p) => (p.x, p.y)).toList();
          changes.add('pixels');
        },
        onStartPixelDrag: (_) => changes.add('move'),
        onPixelDrag: (_) => changes.add('drag'),
        onPixelDragEnd: (_) => changes.add('drop'),
        onUndo: () => undos++,
      ),
    );
    addTearDown(view.dispose);
    addTearDown(runtime.dispose);
    addTearDown(resolver.dispose);
    addTearDown(focus.dispose);
    await tester.pumpWidget(ProviderScope(
        child: MaterialApp(
      localizationsDelegates: Strings.localizationsDelegates,
      home: Scaffold(
          body: PixelCanvasShortcutsWrapper(
        shortcutsFocusNode: focus,
        currentTool: tool,
        brushSize: ValueNotifier(1),
        viewportController: view,
        state: _EditorState([layer]),
        notifier: PixelCanvasNotifier(),
        handleExport: (_, __, ___) {},
        setZoomFit: (v) => v.fit(),
        setZoom100: (v) => v.actualSize(),
        showImportDialog: (_) async => null,
        showColorPicker: (_, __) {},
        toggleUI: () {},
        onCopySelection: () {},
        onCutSelection: () {},
        onPasteSelection: () {},
        child: Stack(children: [
          Positioned.fill(
              child: PixelViewportGestureLayer(
            controller: view,
            onTwoFingerTap: () => undos++,
            child: Center(
                child: PixelViewportTransform(
              controller: view,
              child: SizedBox.square(
                  dimension: 320,
                  child: PixelCanvasRenderHost(
                    runtime: runtime,
                    width: 16,
                    height: 16,
                    currentLayer: layer,
                    currentTool: initial,
                    currentColor: Colors.black,
                    brushSize: 1,
                    sprayIntensity: 1,
                    modifier: PixelModifier.none,
                    mirrorAxis: MirrorAxis.vertical,
                    selectionState: selected,
                    selectionAnimation: const AlwaysStoppedAnimation(0),
                    gridWidth: 0,
                    gridHeight: 0,
                    imageResolver: resolver,
                    useCustomCursors: false,
                    onMoveSelection: (_) => changes.add('selection'),
                  )),
            )),
          )),
          Positioned(left: 0, top: 0, child: PixelRotationControls(controller: view)),
          const Positioned(right: 0, top: 0, width: 120, child: TextField()),
        ]),
      )),
    )));
    await tester.pump();
  }

  for (final initial in [PixelTool.pencil, PixelTool.eraser, PixelTool.fill, PixelTool.drag, PixelTool.select]) {
    testWidgets('Space captures a drag before $initial can edit', (tester) async {
      await mount(tester, initial, selection: true);
      view.rotateTo(.37);
      view.zoomAt(view.center, 2);
      await tester.pump();
      final before = view.offset;
      final region = runtime.controller.currentSelectionRegion;
      final bytes = Uint32List.fromList(runtime.controller.currentLayer.pixels);
      await tester.sendKeyDownEvent(space);
      expect(view.handActive, isTrue);
      expect(tool.value, initial);
      final mouse = await tester.startGesture(view.center, kind: PointerDeviceKind.mouse);
      await mouse.moveBy(const Offset(50, -20));
      await tester.sendKeyUpEvent(space);
      expect(view.handActive, isTrue);
      await mouse.moveBy(const Offset(50, 10));
      await mouse.up();
      await tester.pump();
      expect(view.handActive, isFalse);
      expect((view.offset - before - const Offset(100, -10)).distance, lessThan(.001));
      expect(tool.value, initial);
      expect(changes, isEmpty);
      expect(undos, 0);
      expect(runtime.controller.currentLayer.pixels, bytes);
      expect(runtime.controller.currentSelectionRegion, same(region));
      expect(runtime.controller.previewPixels, isEmpty);
    }, variant: desktop);
  }

  testWidgets('space in a text field, focus loss and repeated margin pans', (tester) async {
    await mount(tester, PixelTool.pencil);
    await tester.sendKeyDownEvent(space);
    await tester.sendKeyRepeatEvent(space);
    for (var i = 0; i < 2; i++) {
      final mouse = await tester.startGesture(const Offset(80, 80), kind: PointerDeviceKind.mouse);
      await mouse.moveBy(const Offset(20, 30));
      await mouse.up();
    }
    expect(view.offset, const Offset(40, 60));
    await tester.tap(find.byType(TextField));
    await tester.pump();
    expect(view.handActive, isFalse);
    await tester.sendKeyUpEvent(space);
    await tester.sendKeyDownEvent(space);
    expect(view.handActive, isFalse);
    await tester.sendKeyUpEvent(space);
    expect(changes, isEmpty);
  }, variant: desktop);

  testWidgets('Space during a stroke keeps its owner, and Move still edits without Space', (tester) async {
    await mount(tester, PixelTool.pencil);
    final mouse = await tester.startGesture(view.center, kind: PointerDeviceKind.mouse);
    await tester.sendKeyDownEvent(space);
    await mouse.moveBy(const Offset(40, 0));
    await mouse.up();
    expect(view.offset, Offset.zero);
    expect(lastCells, [(8, 8), (9, 8), (10, 8)]);
    await tester.sendKeyUpEvent(space);
    await tester.pumpWidget(const SizedBox());
    await mount(tester, PixelTool.drag);
    final drag = await tester.startGesture(view.center, kind: PointerDeviceKind.mouse);
    await drag.moveBy(const Offset(20, 0));
    await drag.up();
    expect(changes, ['move', 'drag', 'drop']);
  }, variant: desktop);

  testWidgets('tap undo and multi-touch navigation are mutually exclusive', (tester) async {
    await mount(tester, PixelTool.pencil);
    for (final pan in [false, true]) {
      final first = await tester.startGesture(const Offset(320, 300));
      final second = await tester.startGesture(const Offset(480, 300));
      final delta = Offset(pan ? 40 : 1, 0);
      await first.moveBy(delta);
      await second.moveBy(delta);
      await first.up();
      await second.up();
      await tester.pump();
      expect(undos, 1);
      expect(view.offset, pan ? const Offset(40, 0) : Offset.zero);
      expect(lastCells, isEmpty);
    }
    expect(changes, ['start', 'cancel', 'start', 'cancel']);
  });

  testWidgets('rotated canvas hit tests reach the correct artwork pixel', (tester) async {
    await mount(tester, PixelTool.pencil);
    for (final degrees in [0, 37, 90, 180]) {
      view.rotateTo(degrees * math.pi / 180);
      await tester.pump();
      final screen = view.toStage(const Offset(110, 170));
      await tester.tapAt(screen);
      await tester.pump();
      expect(lastCells, [(5, 8)]);
    }
    await tester.tap(find.byKey(const ValueKey('canvas-reset-angle')));
    await tester.pump();
    expect(view.rotation, 0);
  });

  for (final initial in [PixelTool.fill, PixelTool.drag, PixelTool.select, PixelTool.pencil]) {
    testWidgets('pinch from the canvas into the margin leaves $initial untouched', (tester) async {
      await mount(tester, initial, selection: true);
      final first = await tester.startGesture(const Offset(400, 300));
      final second = await tester.startGesture(const Offset(650, 300));
      await second.moveBy(const Offset(60, 0));
      await tester.pump();
      await second.up();
      await first.up();
      expect(view.scale, greaterThan(1));
      expect(undos, 0);
      expect(runtime.controller.previewPixels, isEmpty);
      expect(runtime.controller.currentSelectionRegion, isNotNull);
      expect(changes.where((v) => !['start', 'cancel'].contains(v)), isEmpty);
    });
  }

  testWidgets('touch twist snaps, stays anchored, and supports rotation lock', (tester) async {
    await mount(tester, PixelTool.pencil);
    final a = await tester.startGesture(const Offset(320, 300));
    final b = await tester.startGesture(const Offset(480, 300));
    await a.moveTo(const Offset(430, 220));
    await b.moveTo(const Offset(430, 380));
    await tester.pump();
    expect(view.rotation, closeTo(math.pi / 2, 1e-8));
    expect((view.toStage(const Offset(160, 160)) - const Offset(430, 300)).distance, lessThan(.01));
    final third = await tester.startGesture(const Offset(500, 400));
    final before = view.offset;
    await a.moveBy(const Offset(0, 10));
    await third.up();
    expect(view.offset, before);
    await a.up();
    await b.up();
    expect(undos, 0);
    view.toggleRotationLock();
    final c = await tester.startGesture(const Offset(320, 300));
    final d = await tester.startGesture(const Offset(480, 300));
    await c.moveTo(const Offset(400, 180));
    await d.moveTo(const Offset(400, 420));
    expect(view.rotation, closeTo(math.pi / 2, 1e-8));
    expect(view.scale, greaterThan(1));
    await d.up();
    await c.up();
    expect(undos, 0);
  });

  testWidgets('trackpad rotation handles hysteresis and crossing the angle wrap', (tester) async {
    await mount(tester, PixelTool.pencil);
    const focal = Offset(338, 274);
    final anchor = view.toCanvas(focal);
    final pointer = TestPointer(34, PointerDeviceKind.trackpad);
    await tester.sendEventToBinding(pointer.panZoomStart(focal));
    Future<void> twist(double degrees) async {
      await tester.sendEventToBinding(
          pointer.panZoomUpdate(focal, rotation: degrees * math.pi / 180, scale: 1.35, pan: const Offset(9, 7)));
      await tester.pump();
      expect((view.toStage(anchor) - focal - const Offset(9, 7)).distance, lessThan(.001));
    }

    await twist(3);
    expect(view.rotation, 0);
    await twist(88);
    expect(view.rotation, closeTo(math.pi / 2, .00001));
    await twist(95);
    expect(view.rotation, closeTo(math.pi / 2, .00001));
    await twist(100);
    expect(view.rotation, closeTo(100 * math.pi / 180, .00001));
    await twist(178);
    await twist(-178);
    expect(view.rotation.abs(), closeTo(math.pi, .00001));
    await twist(-168);
    expect(view.rotation, closeTo(-168 * math.pi / 180, .00001));
    await tester.sendEventToBinding(pointer.panZoomEnd());
  });

  testWidgets('wheel precision, viewport limits, rotated fit and physical 1:1', (tester) async {
    await mount(tester, PixelTool.pencil);
    view.setLimits(.1, 15);
    view.layout(stage: const Size(800, 600), canvas: const Size(800, 416), rows: 400, devicePixelRatio: 2, padding: 8);
    view.rotateTo(math.pi / 2);
    view.fit();
    expect(view.scale, .75);
    expect((view.toStage(const Offset(400, 208)) - view.center).distance, lessThan(.001));
    view.actualSize();
    expect(view.scale, .5);
    expect(view.zoomRatio, 1);
    final pointer = TestPointer(47, PointerDeviceKind.mouse);
    const focal = Offset(500, 360);
    final anchor = view.toCanvas(focal);
    await tester.sendEventToBinding(pointer.hover(focal));
    await tester.sendEventToBinding(pointer.scroll(const Offset(0, -1)));
    expect(view.scale, inExclusiveRange(.5, .51));
    expect((view.toStage(anchor) - focal).distance, lessThan(.001));
    view.zoomAt(focal, 100);
    expect(view.scale, 15);
    final offset = view.offset;
    view.zoomAt(focal, 20);
    expect(view.offset, offset);
    view.zoomAt(focal, .01);
    expect(view.scale, .1);
    expect((view.toStage(anchor) - focal).distance, lessThan(.001));
    view.reset();
    expect(view.offset, Offset.zero);
    expect(view.rotation, 0);
    expect(view.scale, 1);
    await tester.pump();
  });

  testWidgets('resizing preserves the center point in padded artwork coordinates', (tester) async {
    await mount(tester, PixelTool.pencil);
    view.layout(
        stage: const Size(800, 600), canvas: const Size.square(416), rows: 200, devicePixelRatio: 1, padding: 8);
    view.rotateTo(.68);
    view.anchor(const Offset(108, 308), view.center, 1.7, view.rotation);
    view.layout(
        stage: const Size(400, 700), canvas: const Size.square(216), rows: 200, devicePixelRatio: 1, padding: 8);
    expect((view.toCanvas(view.center) - const Offset(58, 158)).distance, lessThan(.001));
    await tester.pump();
  });

  testWidgets('view menu rotates, locks gestures and resets the centered view', (tester) async {
    await mount(tester, PixelTool.pencil);
    Future<void> choose(String label) async {
      await tester.tap(find.byKey(const ValueKey('canvas-view-rotation')));
      await tester.pumpAndSettle();
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
    }

    await choose('+90°');
    expect(view.rotation, closeTo(math.pi / 2, .0001));
    await choose('Lock · Rotation');
    expect(view.rotationLocked, true);
    await choose('−90°');
    expect(view.rotation, 0);
    expect(changes, isEmpty);
  });

  testWidgets('rapid draw, navigate, draw does not undo or join strokes', (tester) async {
    await mount(tester, PixelTool.pencil);
    final finger = await tester.startGesture(view.center);
    await finger.moveBy(const Offset(40, 0));
    final other = await tester.startGesture(const Offset(620, 300));
    await other.up();
    await finger.up();
    expect(undos, 0);
    expect(changes, ['start', 'cancel']);
    for (var i = 0; i < 12; i++) {
      final a = await tester.startGesture(const Offset(330, 300));
      final b = await tester.startGesture(const Offset(470, 300));
      await a.moveBy(Offset(-6, i.isEven ? 12 : -12));
      await b.moveBy(Offset(6, i.isEven ? -12 : 12));
      await tester.pump();
      await a.up();
      await b.up();
    }
    await tester.tapAt(view.toStage(const Offset(150, 150)));
    await tester.pump();
    expect(lastCells, [(7, 7)]);
    expect(undos, 0);
    expect(changes.where((event) => event == 'pixels'), hasLength(1));
  });

  testWidgets('a touch fill waits for release and commits once', (tester) async {
    await mount(tester, PixelTool.fill);
    final finger = await tester.startGesture(view.center);
    expect(changes, isEmpty);
    await finger.up();
    await tester.pump();
    expect(changes.where((event) => event == 'pixels'), hasLength(1));
  });

  testWidgets('Alt and Space do not overwrite the active tool', (tester) async {
    await mount(tester, PixelTool.eraser);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
    expect(tool.value, PixelTool.eyedropper);
    await tester.sendKeyDownEvent(space);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
    expect(tool.value, PixelTool.eraser);
    expect(view.handActive, isTrue);
    await tester.sendKeyUpEvent(space);
    expect(tool.value, PixelTool.eraser);
    expect(view.handActive, isFalse);
  }, variant: desktop);
}
