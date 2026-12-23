# Canvas navigation plan

Ship the desktop Space fix first, independently of rotation. Navigation changes only the view. It must never edit pixels, move a selection, create an undo entry, mark a project dirty, or change an export.

## 1. Fix Space + drag on desktop and web

**Cause.** In `lib/ui/widgets/pixel_canvas_shortcuts.dart`, Space selects `PixelTool.drag`. The scene host routes that tool to `startDrag`, `dragPixels` and `endDrag`. That is the artwork Move tool. The temporary shortcut must have its own input path.

1. Write a failing editor test with a nonempty layer and a selection. Hold Space and drag from a painted pixel. Verify that the viewport moves by the screen delta, with zero drawing, selection or pixel-drag callbacks. Repeat with the Move tool selected.
2. In `shortcuts_wrapper.dart` and `pixel_canvas_shortcuts.dart`, set a temporary navigation flag on the active viewport controller. Keep the selected tool and Alt eyedropper state independent. Handle repeats, consume Space only when the editor owns the shortcut, and leave text fields, dialogs and focused buttons alone.
3. In `pixel_canvas_screen.dart`, place the navigation hit target over the drawing surface and surrounding stage, below floating controls. The existing gesture layer wraps the whole stack. An ancestor listener alone cannot prevent the child from receiving pointer-down. Exclude the drawing surface from the hit path for a navigation press, including selection handles and fill. Check the current flag synchronously to cover Space and pointer-down in the same frame.
4. Capture the primary mouse pointer on down. Use stage-local displacement from the starting pointer and starting offset. A 100 logical pixel drag must move the view 100 logical pixels at every scale and rotation. Show an open hand while armed and a grabbing hand during drag. Hide the brush outline until navigation ends.
5. Keep ownership until pointer-up or cancel, even outside the canvas. Clear held keys and pointer state on focus loss, window deactivation, tab switch and disposal. Never synthesize a drawing down event when leaving pan mode.

| Input sequence | Expected behavior |
| --- | --- |
| Space + click with no movement | No mark, fill, selection change or history entry |
| Release Space before mouse-up | Finish panning through mouse-up. Next press uses the selected tool |
| Release mouse before Space | Stay ready to pan again |
| Press Space during a drawing stroke | Finish that stroke normally. Pan starts with the next press |
| Drag without Space using Move | Existing pixel movement continues to work |
| Type a space in a project name | Insert a space without moving the viewport |

**Release gate.** Exercise the real shortcut wrapper, viewport and canvas together. Cover pencil, eraser, fill, Move, selection, editable text, repeated keys, Alt, focus loss, and a drag starting in the margin. Compare layer bytes, selection geometry, current tool, undo depth and dirty state before and after navigation.

## 2. Unify pan and zoom

Keep `PixelViewportController` as the source of truth for scale, translation, rotation and zoom limits. Use one transform in `pixel_viewport_transform.dart` for painting and hit testing. Keep screen controls upright.

- Route wheel, trackpad, two-finger gestures, toolbar and shortcuts through shared pan and focal zoom operations. Honor the configured minimum, maximum, sensitivity and wheel direction everywhere. Remove the second hard-coded clamp in the controller. Preserve trackpad pan deltas and existing wheel pan mode.
- At gesture start, map the focal point into canvas coordinates using the inverse transform. At each update, clamp the requested scale, apply rotation, then solve translation so the same canvas point stays under the moving focal point. Account for layout origin, padding, pixel aspect ratio and tile mode exactly once.
- Anchor mouse zoom at the cursor, pinch at the centroid, and keyboard or toolbar zoom at the stage center. Respect fine wheel deltas. Zooming against a limit must not drift.
- Calculate Fit from the usable stage and rotated canvas bounds, accounting for panels. The current layout already fits the canvas before scaling. Define 100% as one physical display pixel per artwork pixel at square aspect, accounting for device pixel ratio. Keep Reset View as a separate upright, centered fit.
- Preserve the canvas point at the stage center when resizing a window, opening a panel or changing device orientation.

**Release gate.** Extend `test/ui/widgets/viewport_gesture_layer_test.dart` with combined pan and zoom, min/max clamps, off-center layouts and resize. Require focal drift below one logical pixel and identical pixel hits after zooming in and out.

## 3. Add view rotation

| Device | Proposed controls |
| --- | --- |
| Touch | Two fingers pan, pinch and twist in one continuous gesture |
| Trackpad | Use reported pan, scale and rotation together where supported |
| Mouse and keyboard | Rotate left or right 90° from the view menu. Offer a draggable angle control for free rotation |
| All | Show the angle while rotating or off-axis. Tap it to reset rotation while keeping zoom and center |

- Store rotation per editor tab. Keep it out of document and selection transforms. Rotate the canvas, grid, guides, brush footprint and selection together. Validate hit tests for the eyedropper, selection handles, Move and mirrored drawing. Avoid applying the inverse twice when Flutter already supplies transformed local positions.
- Start with a proposed 4° twist threshold. Subtract the threshold on activation to prevent a jump. Snap within 3° of quarter turns and release beyond 6°. Normalize angle differences across ±180°. Provide a rotation lock for artists who only want pan and pinch. Tune these values on hardware.
- When fingers change, rebase from the current view and remaining contacts. Ignore near-zero separation. After navigation, require a fresh pointer-down before drawing resumes. Keep the existing active-pen protection.

**Release gate.** Rotate through all quadrants, reset, and draw at known pixel centers at 0°, 37°, 90° and 180°. Verify unchanged project data and identical exported pixels. Check that small pinch wobble never rotates a locked view.

## 4. Resolve gesture conflicts and measure smoothness

The outer viewport handles navigation while `CanvasGestureHandler` also tracks two-finger undo. Share one gesture decision so both layers agree when movement becomes navigation.

- A second touch cancels the pending single-finger stroke and its provisional undo snapshot. A stationary two-finger tap may undo once. Once translation, pinch or twist crosses its threshold, disqualify undo for the entire gesture. Do not move the viewport during a tap.
- Update scale, angle and offset atomically. Restrict rebuilds to the transform, zoom readout and overlays that depend on it. The current screen listens to the entire viewport. Keep cached artwork intact during view changes and avoid inertial movement while drawing.
- Replay Space-drag, wheel zoom, combined pinch and twist, and rapid draw–navigate–draw sequences on 64², layered 512² and 1024² projects. Measure p95/p99 build and raster times, missed frames and focal drift separately from stroke benchmarks. Target fewer than 1% missed frames and p95 build and raster each below one refresh interval on reference hardware.
- Run widget tests first. Use disposable test targets for device automation. Flutter Drive may uninstall an app during cleanup. Never run against an installation containing personal projects. Verify physical mouse, touch, trackpad and pen behavior separately from synthetic replay.

**Delivery order.** Release Space-drag with regression tests, then shared zoom and Fit, then rotation and gesture arbitration, then device profiling and threshold tuning. The proposed rotation gestures and thresholds are design defaults to validate.
