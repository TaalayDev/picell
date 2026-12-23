# Drawing feel and performance plan

Start with pencil and eraser in the Flutter pixel editor. A fast flick should follow the hand, a tap should land exactly where the brush outline indicates, and lifting the pen should leave the same pixels visible. Keep deliberate one-pixel steps crisp.

## 1. Establish a repeatable baseline

Add a profile-mode drawing benchmark under integration_test using the existing theme performance test as a harness reference. Replay timestamped pointer paths through the editor. Compare the same build mode, device, refresh rate and project before and after each change. Warm up first, then run each case five times.

| Workload | What to inspect |
| --- | --- |
| 64 × 64 at high zoom, taps, stair steps and tight zigzags | First mark, corner fidelity, brush alignment |
| 512 × 512, eight layers, 30-second scribble with 1 px and 16 px brushes | Early vs late frame times, allocation rate, release pause |
| 1024 × 1024, selection and mirror, effects off then on | Preview age, discarded image builds, cache rebuilds |
| Draw, pinch, resume, undo, redo | Accidental marks, viewport jumps, history integrity |

Record Flutter FrameTiming build and raster p95/p99 separately, missed frames, and time from input receipt to raster finish of the first frame containing that sample. Tag preview revisions so unrelated frames cannot count. This estimates feedback latency and excludes display scanout. Confirm feel manually with mouse, touch and stylus where available.

Proposed targets for normal drawing on reference hardware are under 1% missed frames, p95 build and raster each below one refresh interval (16.7 ms at 60 Hz, 8.3 ms at 120 Hz), and p95 feedback within two intervals. Report stress cases separately. Establish their budgets after profiling.

## 2. Preserve fast turns without increasing repaint frequency

CanvasGestureHandler._scheduleDrawingMove retains only the latest move per frame. PencilTool interpolates between retained points, so a turn within one frame can become a diagonal. Reproduce this with a right-angle path delivered within a single frame before changing code.

- Buffer ordered pencil and eraser samples, skipping consecutive identical cells when brush inputs are unchanged. Process each segment in order and publish one combined preview per frame. Keep immediate pointer-down feedback and existing endpoint behavior for shape tools.
- Flush through release before committing. Clear pending samples on cancellation or gesture takeover. Test a second finger arriving before the scheduled frame and a new stroke starting immediately after release.
- Compare final pixels against sequential tool replay across different frame groupings. Extend phase1_drawing_feel_test.dart for pixel-perfect pruning, mirror, clipping and erasing. Add gesture-level tests for scheduling and one undo entry per completed stroke.

## 3. Keep long strokes responsive

PencilTool publishes the accumulated stroke and PixelCanvasController.setPreviewPixels copies the filtered list on each update. Measure time and allocations here first.

- If cost grows with stroke length, pass added and removed cells to a controller-owned preview buffer. Include removals for pixel-perfect corner corrections. Apply selection filtering to changes and rebuild fully when selection or layer changes.
- Retain the full replacement path for tools that redraw their entire preview. Verify the last preview matches the committed layer, including transparent erasing and mirrored overlaps.
- Compare the first and last five seconds of the scribble. Require stable update cost for equal-sized changes and check memory after repeated strokes and undo.

## 4. Improve visual feedback and release

The controller schedules image rebuilds at 10 ms or 33 ms with effects and rejects stale revisions. Trace completed versus discarded builds before tuning these intervals.

- If effects lag, keep a consistent processed base and show current brush feedback separately while the next image builds. Test for flicker, double blending and stale images after undo. Preserve final effect quality.
- If release stalls, time history capture, layer image creation and repaint separately. Reuse unchanged layer caches and defer redundant thumbnail work only where traces show a benefit. Verify rapid successive strokes survive undo and redo.
- Check brush outline against actual stamps at fractional zoom, canvas edges and after panning. Verify pinch takeover leaves no stray dot. Consider optional stabilization only after a drawing trial shows remaining jitter. Keep it off by default and preserve endpoints.

## Delivery

Land the benchmark and failing-path reproduction first, then input batching with regression tests, then measured preview and release improvements in separate changes. Attach before-and-after timings and pixel comparisons to each change. Block rollout on lost endpoints, unintended pixels, stale previews or history mismatches.

## Implementation and verification

Pencil and eraser now process each sampled turn in order and send one update per move batch. The controller retains the unchanged prefix and filters the changed cells against the selection. The renderer groups completed batches of 4,096 cells into same-color horizontal runs and retains up to 131,072 quads per canvas. The unsorted tip stays responsive between batches. Effect layers show new cells immediately while the processed image catches up. The final layer still uses the original effects pipeline.

Run the macOS profile benchmark from the repository root with Flutter dependencies installed.

**Android device safety** — Flutter Drive can uninstall the source namespace during cleanup when the APK has not yet been built. A different application ID alone is insufficient. Use a disposable device or emulator without Picell or personal data. Before using a separate benchmark package, give it a unique namespace and application ID, update the activity package, prebuild the APK and verify its manifest. Never run the profile command against a device that contains the regular app.

```sh
flutter drive --no-pub --profile -d macos \
  --driver=test_driver/drawing_perf.dart \
  --target=integration_test/drawing_perf_test.dart \
  --dart-define=DRAW_FRAMES=450 --dart-define=DRAW_REPEATS=1
```

The driver writes raw build and raster samples, percentiles, GC counts and committed cell counts to `build/drawing_perf.json`. Omit the two defines for five runs of 1,800 steps each. Use `--dart-define=DRAW_FILTER=512_16` to isolate the wide brush. Each step sends four pointer moves and requests a 16 ms pump. The harness exercises the canvas host and captures the commit callback. It excludes project persistence, history capture, the rest of the editor UI and physical device input latency.

### Initial macOS profile results

One 450-step replay per case, with 20 warm-up steps. Times are p95 milliseconds from Flutter frame timings. The 1024 × 1024 run without blur paused while the app was in the background. Its figures cover reported frames only.

| Canvas | Brush | Build | Raster | Cells sent to commit |
| --- | --- | ---: | ---: | ---: |
| 64 × 64 | 1 px | 0.280 | 0.592 | 796 |
| 512 × 512, eight layers | 1 px | 0.549 | 0.774 | 4,991 |
| 512 × 512, eight layers | 16 px | 0.850 | 3.804 | 101,526 |
| 1024 × 1024, selection and mirror | 1 px | 0.622 | 1.572 | 19,862 |
| 1024 × 1024, selection, mirror and blur | 1 px | 0.180 | 0.321 | 19,862 |

The 16 px case was also measured after input batching and incremental previews, before the brush and geometry optimizations. That run produced the same 101,526 cells with 5.087 ms build and 3.618 ms raster p95. Young-generation collections fell from 554 to 42. This is a single comparison of two intermediate builds. Raster time rose slightly. Frame timings exclude asynchronous effect completion and cannot establish end-to-end latency or sustained mobile frame rates.

### Raster and mobile follow-up

For a 512 × 512 canvas with eight layers and a 16 px brush, the same 450-step path produced 101,526 cells in every run. The final implementation uses two counting passes with reusable buffers to order cells for rendering. Brush movement checks only the exposed edge of the next stamp.

| macOS profile comparison | p95 build (ms) | p95 raster (ms) |
| --- | ---: | ---: |
| Original cached quads, one run | 0.850 | 3.804 |
| Merged runs with comparison sort, one run | 1.770 | 0.854 |
| Merged runs with counting passes, three runs | 0.292–0.338 | 0.440–0.543 |

For iOS or Android functional checks, run the integration test with a selected simulator or device. Use a dedicated test installation so Flutter does not replace a production app.

```sh
flutter test --no-pub -d DEVICE_ID integration_test/drawing_perf_test.dart --dart-define=DRAW_SMOKE=true
```

The smoke test replays touch drawing, stylus input with a canceled palm contact, and a two-finger navigation gesture. The viewport ignores touch while a pen is down, then accepts new touches after release. These synthetic events verify handling and do not measure hardware latency.

### Redmi Note 7 profile results

Android 10, Impeller OpenGL ES, one 300-step run per case, 20 warm-up steps and four synthetic pointer moves per step. The benchmark APK used a separate application ID. During the first test, Flutter Drive used the original namespace for cleanup and uninstalled the existing Picell app. Android confirmed removal at 14:10:42 local time. No reinstall was performed during testing. Flutter recorded zero build and raster budget overruns across 1,498 reported frames. The 16 ms test pump can wait an additional refresh interval, so these stage durations do not establish sustained FPS or input-to-display latency.

| Canvas | Brush | Frames | Build p95 / p99 (ms) | Raster p95 / p99 (ms) |
| --- | --- | ---: | ---: | ---: |
| 64 × 64 | 1 px | 300 | 0.847 / 0.946 | 2.948 / 3.355 |
| 512 × 512, eight layers | 1 px | 300 | 1.641 / 3.363 | 3.710 / 5.075 |
| 512 × 512, eight layers | 16 px | 300 | 2.066 / 3.510 | 3.915 / 4.496 |
| 1024 × 1024, selection and mirror | 1 px | 300 | 2.067 / 2.206 | 5.225 / 6.073 |
| 1024 × 1024, selection, mirror and blur | 1 px | 298 | 1.413 / 4.491 | 4.583 / 6.190 |

The same wide-brush replay using per-cell geometry produced 73,832 cells, identical to the merged-run count. Raster p95 fell from 12.531 to 3.915 ms and build p95 from 2.226 to 2.066 ms. The comparison kept the optimized brush path in both builds and changed only the geometry construction. Each configuration ran once.

For this Flutter version on Android, add `--no-dds` to the profile command so the test can reach the VM timing service. On the iPhone and iPad simulators all five smoke cases passed using an isolated copy with freshly resolved pods. The repository lockfile still pins Google Mobile Ads SDK 11.13.0 while the Flutter plugin requests 13.11 or a compatible later 13.x release.
