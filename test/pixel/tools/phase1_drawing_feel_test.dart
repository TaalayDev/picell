import 'dart:typed_data';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:picell/data/models/layer.dart';
import 'package:picell/pixel/canvas/pixel_viewport_controller.dart';
import 'package:picell/pixel/pixel_point.dart';
import 'package:picell/pixel/tools.dart';
import 'package:picell/pixel/tools/brush_stamp.dart';
import 'package:picell/pixel/tools/eraser_tool.dart';
import 'package:picell/pixel/tools/mirror_modifier.dart';
import 'package:picell/pixel/tools/pencil_tool.dart';
import 'package:picell/providers/editor_settings_provider.dart';
import 'package:picell/ui/widgets/painter/pixel_viewport_gesture_layer.dart';
import 'package:picell/ui/widgets/painter/pixel_viewport_transform.dart';

Layer _emptyLayer(int w, int h) => Layer(
      layerId: 1,
      id: 'layer-1',
      name: 'Layer 1',
      pixels: Uint32List(w * h),
    );

PixelDrawDetails _details({
  required int x,
  required int y,
  required void Function(List<PixelPoint<int>>) onUpdated,
  int width = 16,
  int height = 16,
  int strokeWidth = 1,
  BrushShape brushShape = BrushShape.square,
  bool pixelPerfect = false,
  Modifier? modifier,
}) {
  return PixelDrawDetails(
    position: Offset(x + 0.5, y + 0.5),
    size: Size(width.toDouble(), height.toDouble()),
    width: width,
    height: height,
    currentLayer: _emptyLayer(width, height),
    color: const Color(0xFF000000),
    strokeWidth: strokeWidth,
    brushShape: brushShape,
    pixelPerfect: pixelPerfect,
    modifier: modifier,
    onPixelsUpdated: onUpdated,
  );
}

void main() {
  test('wide brush edges match full stamps for every direction, shape and clipped edge', () {
    for (final shape in BrushShape.values) {
      for (final width in [2, 5, 8]) {
        for (final tool in [PencilTool(), EraserTool()]) {
          final expected = <PixelPoint<int>>{};
          List<PixelPoint<int>> actual = [];
          const path = [(0, 0), (1, 0), (2, 1), (2, 2), (1, 3), (0, 3), (1, 2), (1, 1), (0, 0)];
          for (final (x, y) in path) {
            final details = _details(x: x, y: y, strokeWidth: width, brushShape: shape, onUpdated: (p) => actual = p);
            if (expected.isEmpty) {
              tool.onStart(details);
            } else {
              tool.onMove(details);
            }
            expected.addAll(stampPixels(
                center: PixelPoint(x, y),
                strokeWidth: width,
                shape: shape,
                width: 16,
                height: 16,
                color: tool.isEraser ? 0 : 0xff000000));
            expect(actual, orderedEquals(expected));
          }
        }
      }
    }
  });

  group('brushStampOffsets', () {
    test('returns single pixel for strokeWidth 1 across all shapes', () {
      for (final shape in BrushShape.values) {
        expect(brushStampOffsets(1, shape), const [(0, 0)]);
      }
    });

    test('square, circle, and diamond produce distinct footprints at size 3', () {
      final square = brushStampOffsets(3, BrushShape.square);
      final circle = brushStampOffsets(3, BrushShape.circle);
      final diamond = brushStampOffsets(3, BrushShape.diamond);

      expect(square.length, 9);
      expect(circle.length, 5);
      expect(diamond.length, 5);
      expect(circle, isNot(contains((-1, -1))));
      expect(diamond, isNot(contains((-1, -1))));
      expect(circle, contains((0, 0)));
      expect(circle, contains((1, 0)));
      expect(circle, contains((0, 1)));
    });
  });

  group('PencilTool pixel-perfect & brush shapes', () {
    test('removes L-corner doubles when pixelPerfect is enabled', () {
      final tool = PencilTool();
      var latest = <PixelPoint<int>>[];

      tool.onStart(_details(x: 2, y: 2, pixelPerfect: true, onUpdated: (p) => latest = List.of(p)));
      tool.onMove(_details(x: 3, y: 2, pixelPerfect: true, onUpdated: (p) => latest = List.of(p)));
      tool.onMove(_details(x: 3, y: 3, pixelPerfect: true, onUpdated: (p) => latest = List.of(p)));

      final coords = latest.map((p) => (p.x, p.y)).toList();
      expect(coords, const [(2, 2), (3, 3)]);
    });

    test('keeps L-corner pixels when pixelPerfect is disabled', () {
      final tool = PencilTool();
      var latest = <PixelPoint<int>>[];

      tool.onStart(_details(x: 2, y: 2, pixelPerfect: false, onUpdated: (p) => latest = List.of(p)));
      tool.onMove(_details(x: 3, y: 2, pixelPerfect: false, onUpdated: (p) => latest = List.of(p)));
      tool.onMove(_details(x: 3, y: 3, pixelPerfect: false, onUpdated: (p) => latest = List.of(p)));

      final coords = latest.map((p) => (p.x, p.y)).toList();
      expect(coords, const [(2, 2), (3, 2), (3, 3)]);
    });

    test('pixel-perfect works with vertical mirror modifier', () {
      final tool = PencilTool();
      var latest = <PixelPoint<int>>[];
      final mirror = MirrorModifier(MirrorAxis.vertical);

      tool.onStart(_details(x: 2, y: 2, pixelPerfect: true, modifier: mirror, onUpdated: (p) => latest = List.of(p)));
      tool.onMove(_details(x: 3, y: 2, pixelPerfect: true, modifier: mirror, onUpdated: (p) => latest = List.of(p)));
      tool.onMove(_details(x: 3, y: 3, pixelPerfect: true, modifier: mirror, onUpdated: (p) => latest = List.of(p)));

      final coords = latest.map((p) => (p.x, p.y)).toSet();
      expect(coords, isNot(contains((3, 2))));
      expect(coords, isNot(contains((12, 2))));
      expect(coords, containsAll(const [(2, 2), (13, 2), (3, 3), (12, 3)]));
    });

    test('single click stamps full brush shape for PencilTool and EraserTool', () {
      final pencil = PencilTool();
      var painted = <PixelPoint<int>>[];
      pencil.onStart(_details(
        x: 8,
        y: 8,
        strokeWidth: 3,
        brushShape: BrushShape.diamond,
        onUpdated: (p) => painted = List.of(p),
      ));
      expect(painted.length, 5);

      final eraser = EraserTool();
      var erased = <PixelPoint<int>>[];
      eraser.onStart(_details(
        x: 8,
        y: 8,
        strokeWidth: 3,
        brushShape: BrushShape.circle,
        onUpdated: (p) => erased = List.of(p),
      ));
      expect(erased.length, 5);
      expect(erased.every((p) => p.color == 0), isTrue);
    });
  });

  group('PixelViewportGestureLayer scroll wheel', () {
    testWidgets('scroll wheel zooms anchored on cursor and pans in pan mode', (tester) async {
      final controller = PixelViewportController(initialScale: 1.0)..origin = const Offset(300, 200);
      await tester.binding.setSurfaceSize(const Size(1000, 800));

      Future<void> pumpMode(ScrollWheelMode mode, {bool invert = false}) async {
        await tester.pumpWidget(MaterialApp(
          home: Scaffold(
            body: PixelViewportGestureLayer(
              controller: controller,
              scrollWheelMode: mode,
              invertScrollZoom: invert,
              child: ListenableBuilder(
                listenable: controller,
                builder: (_, __) => Center(
                  child: OverflowBox(
                    minWidth: 0,
                    minHeight: 0,
                    maxWidth: double.infinity,
                    maxHeight: double.infinity,
                    child: PixelViewportTransform(
                      controller: controller,
                      child: const SizedBox(key: ValueKey('canvas'), width: 400, height: 400),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ));
      }

      await pumpMode(ScrollWheelMode.zoom);
      final pointer = TestPointer(10, PointerDeviceKind.mouse);
      await tester.sendEventToBinding(pointer.hover(const Offset(500, 400)));
      await tester.sendEventToBinding(pointer.scroll(const Offset(0, -100)));
      await tester.pump();
      expect(controller.scale, greaterThan(1.0));

      final zoomedScale = controller.scale;
      final beforePan = controller.offset;
      await pumpMode(ScrollWheelMode.pan);
      await tester.sendEventToBinding(pointer.scroll(const Offset(15, 25)));
      await tester.pump();
      expect(controller.scale, zoomedScale);
      expect(controller.offset, beforePan - const Offset(15, 25));
    });
  });
}
