import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:picell/data/models/layer.dart';
import 'package:picell/pixel/canvas/canvas_controller.dart';
import 'package:picell/pixel/canvas/canvas_painter.dart';
import 'package:picell/pixel/canvas/canvas_quad_vertices_buffer.dart';
import 'package:picell/pixel/canvas/canvas_runtime_config.dart';
import 'package:picell/pixel/canvas/layer_cache_manager.dart';
import 'package:picell/pixel/canvas/stroke_cell_order.dart';
import 'package:picell/pixel/pixel_point.dart';
import 'package:picell/pixel/tools.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('row ordering reuses buffers across non-square sizes and chunk offsets', () {
    final order = StrokeCellOrder(4096);
    for (final (w, h) in [(128, 32), (256, 128), (32, 128), (64, 64)]) {
      final points = List.generate(8192, (i) {
        final pos = i * 173 % (w * h);
        return PixelPoint(pos % w, pos ~/ w);
      });
      final indices = order.rowMajor(points, 4096, w, h);
      final actual = indices.map((i) => points[i + 4096].y * w + points[i + 4096].x);
      final expected = points.skip(4096).map((p) => p.y * w + p.x).toList()..sort();
      expect(actual, orderedEquals(expected));
    }
  });

  for (final tool in [PixelTool.pencil, PixelTool.eraser]) {
    test('$tool cached geometry matches full rendering after edits and resize', () async {
      const size = 80;
      final layer = Layer(
          layerId: 1, id: 'a', name: 'Test', pixels: Uint32List(size * size)..fillRange(0, size * size, 0xff336699));
      final cache = LayerCacheManager(width: size, height: size);
      final controller =
          PixelCanvasController(width: size, height: size, layers: [layer], currentLayerIndex: 0, cacheManager: cache)
            ..setCurrentTool(tool);
      final painter = PixelCanvasPaintDelegate(
          controller: controller,
          cacheManager: cache,
          quadVerticesBuffer: PixelCanvasQuadVerticesBuffer(),
          config: PixelCanvasRuntimeConfig(
              width: size,
              height: size,
              currentTool: tool,
              currentLayer: layer,
              currentColor: const Color(0x80ffffff),
              brushSize: 1,
              sprayIntensity: 1,
              modifier: null,
              selectionState: null,
              showSelectionMoveHandle: false,
              showSelectionTransformHandles: false,
              showSelectionAnchorHandle: false));
      addTearDown(cache.dispose);
      addTearDown(controller.dispose);
      addTearDown(painter.clearStrokeGeometry);
      Future<Uint8List> render(int side) async {
        final recorder = PictureRecorder();
        painter.paint(Canvas(recorder), Size.square(side.toDouble()));
        final picture = recorder.endRecording();
        final image = await picture.toImage(side, side);
        final data = await image.toByteData(format: ImageByteFormat.rawRgba);
        image.dispose();
        picture.dispose();
        return data!.buffer.asUint8List();
      }

      PixelPoint<int> point(int i) => PixelPoint(i % size, i ~/ size, color: tool == PixelTool.eraser ? 0 : 0x80ffffff);
      final cells = List.generate(4096, point);
      controller.setStrokePreview(cells, 0);
      final initial = await render(size);
      cells.add(point(4096));
      controller.setStrokePreview(cells, 4096);
      final appended = await render(size);
      expect(appended[4096 * 4], isNot(initial[4096 * 4]));
      cells[4095] = point(5000);
      controller.setStrokePreview(cells, 4095);
      final corrected = await render(size);
      final resized = await render(133);
      controller.setPreviewPixels(cells);
      expect(await render(size), corrected);
      expect(await render(133), resized);
      final mixed = List.generate(5000, (i) {
        final pos = i * 173 % (size * size);
        return PixelPoint(pos % size, pos ~/ size,
            color: tool == PixelTool.eraser ? 0 : [0x80447799, 0xff885522, 0, 0xff885522][pos % 4]);
      });
      final original = List.of(mixed);
      controller.setStrokePreview(mixed, 0);
      final compact = await render(133);
      expect(mixed, orderedEquals(original));
      controller.setPreviewPixels(mixed);
      expect(await render(133), compact);
      controller.clearPreviewPixels();
      expect((await render(size))[0], 0x33);
    });
  }
}
