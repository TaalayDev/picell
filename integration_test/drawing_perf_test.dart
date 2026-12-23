import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:picell/data/models/layer.dart';
import 'package:picell/data/models/selection_region.dart';
import 'package:picell/data/models/selection_state.dart';
import 'package:picell/pixel/canvas/canvas_gesture_handler.dart';
import 'package:picell/pixel/canvas/canvas_host_runtime.dart';
import 'package:picell/pixel/canvas/canvas_render_host.dart';
import 'package:picell/pixel/canvas/canvas_surface_image_resolver.dart';
import 'package:picell/pixel/canvas/pixel_viewport_controller.dart';
import 'package:picell/pixel/effects/effects.dart';
import 'package:picell/pixel/tools.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.onlyPumps;
  const frames = int.fromEnvironment('DRAW_FRAMES', defaultValue: 1800);
  const repeats = int.fromEnvironment('DRAW_REPEATS', defaultValue: 5);
  const filter = String.fromEnvironment('DRAW_FILTER');
  for (final (size, count, brush, blur) in [
    (64, 1, 1, false),
    (512, 8, 1, false),
    (512, 8, 16, false),
    (1024, 1, 1, false),
    (1024, 1, 1, true),
  ]) {
    final name = 'draw_${size}_${brush}px${blur ? "_blur" : ""}';
    if (!name.contains(filter)) continue;
    testWidgets(name, (tester) async {
      final layers = List.generate(
          count,
          (i) => Layer(
                layerId: i + 1,
                id: 'layer-$i',
                name: 'Layer $i',
                pixels: Uint32List(size * size)..[i] = 0xff888888,
                effects: blur ? [BlurEffect()] : const [],
              ));
      final viewport = PixelViewportController();
      final resolver = PixelCanvasSurfaceImageResolver();
      const bounds = Rect.fromLTWH(32, 32, 960, 960);
      final selection = size == 1024
          ? SelectionState(
              region: SelectionRegion(
              path: Path()..addRect(bounds),
              bounds: bounds,
              shape: SelectionShape.rectangle,
            ))
          : null;
      var committed = 0;
      final runtime = PixelCanvasHostRuntime.create(
        width: size,
        height: size,
        layers: layers,
        currentLayerIndex: count - 1,
        currentTool: PixelTool.pencil,
        viewportController: viewport,
        inputMode: GestureInputMode.standard,
        twoFingerUndoEnabled: true,
        enableMultiTouchViewportNavigation: true,
        selectionState: selection,
        callbacks: PixelCanvasHostCallbacks(
          getCurrentTool: () => PixelTool.pencil,
          onStartDrawing: () {},
          onFinishDrawing: () {},
          onDrawShape: (pixels) => committed = pixels.length,
        ),
      );
      addTearDown(runtime.dispose);
      addTearDown(viewport.dispose);
      addTearDown(resolver.dispose);
      await tester.pumpWidget(Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
              child: SizedBox.square(
            dimension: 320,
            child: PixelCanvasRenderHost(
              runtime: runtime,
              width: size,
              height: size,
              currentLayer: layers.last,
              currentTool: PixelTool.pencil,
              currentColor: const Color(0xff000000),
              brushSize: brush,
              sprayIntensity: 1,
              useCustomCursors: false,
              modifier: selection == null ? PixelModifier.none : PixelModifier.mirror,
              mirrorAxis: MirrorAxis.vertical,
              selectionState: selection,
              selectionAnimation: const AlwaysStoppedAnimation(0.0),
              gridWidth: 0,
              gridHeight: 0,
              imageResolver: resolver,
            ),
          ))));
      final rect = tester.getRect(find.byType(PixelCanvasRenderHost));
      Offset point(int i) =>
          rect.center +
          Offset(
            rect.width * .44 * math.sin(i * .017),
            rect.height * .44 * math.sin(i * .0131),
          );
      Future<void> replay(int length) async {
        committed = 0;
        final gesture = await tester.startGesture(point(0));
        for (var i = 1; i <= length; i++) {
          for (var sub = 3; sub >= 0; sub--) {
            await gesture.moveTo(point(4 * i - sub));
          }
          await tester.pump(const Duration(milliseconds: 16));
        }
        await gesture.up();
        expect(committed, greaterThan(0));
        expect(runtime.controller.previewPixels.length, committed);
        runtime.controller.clearPreviewPixels();
        await tester.pump();
      }

      await replay(20);
      if (const bool.fromEnvironment('DRAW_SMOKE')) {
        // Exercise the real input adapter without collecting debug-mode timings.
        committed = 0;
        final pen = await tester.startGesture(rect.center, kind: PointerDeviceKind.stylus);
        await pen.moveBy(const Offset(12, 0));
        final palm = await tester.startGesture(rect.center + const Offset(50, 50));
        await palm.cancel();
        await pen.moveBy(const Offset(0, 12));
        await tester.pump();
        await pen.up();
        expect(committed, greaterThan(0));
        runtime.controller.clearPreviewPixels();
        committed = 0;
        final first = await tester.startGesture(rect.center);
        final second = await tester.startGesture(rect.center + const Offset(40, 0));
        await second.moveBy(const Offset(20, 0));
        await second.up();
        await first.up();
        await tester.pump();
        expect(committed, 0);
        expect(runtime.controller.previewPixels, isEmpty);
        await tester.pumpWidget(const SizedBox.shrink());
        return;
      }
      for (var run = 1; run <= repeats; run++) {
        final key = '${name}_$run';
        await binding.watchPerformance(() => replay(frames), reportKey: key);
        final data = Map<String, dynamic>.from(binding.reportData![key] as Map);
        for (final stage in ['build', 'rasterizer']) {
          final times = List<int>.from(data['frame_${stage}_times'] as List)..sort();
          expect(times, isNotEmpty);
          data['95th_percentile_frame_${stage}_time_millis'] = times[((times.length - 1) * .95).round()] / 1000;
        }
        data['committed_cells'] = committed;
        binding.reportData![key] = data;
      }
      await tester.pumpWidget(const SizedBox.shrink());
    }, timeout: Timeout.none);
  }
}
