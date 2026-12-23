import 'dart:typed_data';
import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:picell/ui/widgets/pixel_canvas_shortcuts.dart';
import 'package:picell/ui/widgets/painter/pixel_viewport_gesture_layer.dart';
import 'package:picell/ui/widgets/painter/pixel_canvas_scene_host.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:picell/data.dart';
import 'package:picell/l10n/strings.dart';
import 'package:picell/ui/screens/editor_workspace_screen.dart';
import 'package:picell/ui/widgets/project_tabs_bar.dart';
import 'package:picell/ui/widgets/editor/editor_color_strip.dart';
import 'package:picell/ui/widgets/editor/editor_context_strip.dart';
import 'package:picell/ui/widgets/editor/editor_inspector.dart';
import 'package:picell/ui/widgets/editor/editor_tool_dock.dart';
import 'package:picell/ui/widgets/editor/editor_tool_rail.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _pumpEditor(WidgetTester tester, {int ink = 0}) async {
  final project = Project(
    id: 1,
    name: 'Layout test',
    width: 16,
    height: 16,
    createdAt: DateTime(2026),
    editedAt: DateTime(2026),
    frames: [
      AnimationFrame(
        id: 1,
        stateId: 0,
        name: 'Frame',
        duration: 100,
        layers: [Layer(layerId: 1, id: 'layer', name: 'Layer', order: 0, pixels: Uint32List(16 * 16)..[136] = ink)],
      ),
    ],
  );
  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(
        localizationsDelegates: Strings.localizationsDelegates,
        supportedLocales: Strings.supportedLocales,
        home: EditorWorkspaceScreen(initialProject: project),
      ),
    ),
  );
}

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await LocalStorage.init();
    dotenv.testLoad();
  });

  testWidgets('desktop Space pans the live editor without editing the project', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1280, 800);
    addTearDown(tester.view.reset);
    await _pumpEditor(tester, ink: 0xff225588);
    await tester.pump(const Duration(milliseconds: 100));
    final editor = tester.widget<PixelCanvasShortcutsWrapper>(find.byType(PixelCanvasShortcutsWrapper));
    final stage = tester.widget<PixelViewportGestureLayer>(find.byType(PixelViewportGestureLayer));
    final tool = editor.currentTool.value;
    final before = Uint32List.fromList(editor.state.currentLayer.pixels);
    final history = List.of(editor.notifier.undoStackSummary);
    final center = tester.getCenter(find.byType(PixelCanvasSceneHost));
    await tester.sendKeyDownEvent(LogicalKeyboardKey.space);
    await tester.pump();
    expect(stage.controller.handCursor.value, SystemMouseCursors.grab);
    final mouse = await tester.startGesture(center,kind:PointerDeviceKind.mouse);
    await tester.pump();
    expect(stage.controller.handCursor.value,SystemMouseCursors.grabbing);
    await mouse.moveBy(const Offset(54,33));
    await tester.pump();
    await mouse.up();
    await tester.sendKeyUpEvent(LogicalKeyboardKey.space);
    await tester.pump();
    expect(stage.controller.offset,const Offset(54,33));
    expect(tester.getCenter(find.byType(PixelCanvasSceneHost)),center+const Offset(54,33));
    expect(editor.currentTool.value,tool);
    expect(editor.notifier.undoStackSummary,history);
    expect(tester.widget<PixelCanvasShortcutsWrapper>(find.byType(PixelCanvasShortcutsWrapper)).state.currentLayer.pixels,before);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds:5));
  },variant:TargetPlatformVariant.only(TargetPlatform.macOS));

  // The real editor in each size class: wide gets the rail and side panel,
  // everything under 800 gets the color strip and the dock.
  for (final size in const [Size(390, 844), Size(700, 900), Size(800, 700), Size(1280, 800)]) {
    testWidgets('editor picks its chrome at ${size.width.toInt()}', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;
      addTearDown(tester.view.reset);

      await _pumpEditor(tester);
      await tester.pump(const Duration(milliseconds: 100));

      final wide = size.width >= 800;
      expect(find.byType(EditorToolRail), wide ? findsOneWidget : findsNothing);
      expect(find.byType(EditorInspectorPanel), wide ? findsOneWidget : findsNothing);
      expect(find.byType(ColorQuickStrip), wide ? findsNothing : findsOneWidget);
      expect(find.byType(EditorToolDock), wide ? findsNothing : findsOneWidget);
      expect(find.byType(EditorContextStrip), wide ? findsNothing : findsOneWidget);
      expect(find.byKey(const ValueKey('editor-options-bar')), wide ? findsOneWidget : findsNothing);
      // One top bar from the editor; the workspace strip is only for tilesets.
      expect(find.byKey(const ValueKey('editor-top-bar')), findsOneWidget);
      expect(find.byType(ProjectTabsBar), findsNothing);
      expect(find.byKey(const ValueKey('editor-tab-1')), wide ? findsOneWidget : findsNothing);
      expect(find.byKey(const ValueKey('editor-project-pill')), wide ? findsNothing : findsOneWidget);
      // Wide keeps the timeline under the stage; stacked opens it from the dock.
      expect(find.byKey(const ValueKey('editor-timeline')), wide ? findsOneWidget : findsNothing);
      expect(tester.takeException(), isNull);

      // Unmount and let the editor's debounced saves run out.
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 5));
    });
  }

  testWidgets('phone: Layers opens the inspector sheet in place of the timeline and color strip', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);
    await _pumpEditor(tester);
    await tester.pump(const Duration(milliseconds: 100));

    await tester.tap(find.byKey(const ValueKey('editor-dock-layers')));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byKey(const ValueKey('editor-inspector-sheet')), findsOneWidget);
    expect(find.byType(ColorQuickStrip), findsNothing);
    final sheet = tester.getRect(find.byKey(const ValueKey('editor-inspector-sheet')));
    expect(sheet.height, lessThanOrEqualTo(432));

    // Effects and Color tabs swap the content; the palette is the Color tab.
    await tester.tap(find.byKey(const ValueKey('editor-inspector-tab-effects')));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byKey(const ValueKey('editor-inspector-workspace-filters')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('editor-inspector-close')));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byKey(const ValueKey('editor-inspector-sheet')), findsNothing);

    // The active color opens the sheet straight on Color.
    await tester.tap(find.byKey(const ValueKey('editor-active-color')));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byKey(const ValueKey('editor-inspector-sheet')), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('wide: the inspector collapses to an icon column and back', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1280, 800);
    addTearDown(tester.view.reset);
    await _pumpEditor(tester);
    await tester.pump(const Duration(milliseconds: 100));

    final panel = find.byKey(const ValueKey('editor-inspector-panel'));
    expect(tester.getSize(panel).width, 280);
    await tester.tap(find.byKey(const ValueKey('editor-inspector-collapse')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.getSize(panel).width, 44);
    await tester.tap(find.byKey(const ValueKey('editor-inspector-rail-effects')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.getSize(panel).width, 280);
    expect(find.byKey(const ValueKey('editor-inspector-workspace-filters')), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('phone: the dock opens a 164 timeline sheet in place of the color strip', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);
    await _pumpEditor(tester);
    await tester.pump(const Duration(milliseconds: 100));

    await tester.tap(find.byKey(const ValueKey('editor-dock-timeline')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(tester.getSize(find.byKey(const ValueKey('editor-timeline'))).height, 164);
    expect(find.byType(ColorQuickStrip), findsNothing);
    expect(find.byKey(const ValueKey('timeline-state-pill')), findsOneWidget);

    // Layers swaps the sheet for the inspector; never more than two tiers.
    await tester.tap(find.byKey(const ValueKey('editor-dock-layers')));
    await tester.pump();
    expect(find.byKey(const ValueKey('editor-timeline')), findsNothing);
    expect(find.byKey(const ValueKey('editor-inspector-sheet')), findsOneWidget);

    // Timeline brings it back; its chevron closes it and the strip returns.
    await tester.tap(find.byKey(const ValueKey('editor-dock-timeline')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('timeline-expand')));
    await tester.pump();
    expect(find.byKey(const ValueKey('editor-timeline')), findsNothing);
    expect(find.byType(ColorQuickStrip), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('wide: the timeline is 136 open, 36 collapsed, and remembers it', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1280, 800);
    addTearDown(tester.view.reset);
    await _pumpEditor(tester);
    await tester.pump(const Duration(milliseconds: 100));

    final timeline = find.byKey(const ValueKey('editor-timeline'));
    expect(tester.getSize(timeline).height, 136);
    await tester.tap(find.byKey(const ValueKey('timeline-expand')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(tester.getSize(timeline).height, 36);
    expect(LocalStorage.instance.getBool(StorageKey.editorTimelineExpanded.name), isFalse);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
    await _pumpEditor(tester);
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.getSize(find.byKey(const ValueKey('editor-timeline'))).height, 36);

    LocalStorage.instance.setBool(StorageKey.editorTimelineExpanded.name, true);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('focus mode hides all chrome but the canvas, and the pill restores it', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1280, 800);
    addTearDown(tester.view.reset);
    await _pumpEditor(tester);
    await tester.pump(const Duration(milliseconds: 100));

    await tester.tap(find.byKey(const ValueKey('editor-top-focus')));
    await tester.pump();
    expect(find.byKey(const ValueKey('editor-top-bar')), findsNothing);
    expect(find.byType(EditorToolRail), findsNothing);
    expect(find.byKey(const ValueKey('editor-timeline')), findsNothing);
    expect(find.byKey(const ValueKey('editor-focus-restore')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('editor-focus-restore')));
    await tester.pump();
    expect(find.byKey(const ValueKey('editor-top-bar')), findsOneWidget);
    expect(find.byType(EditorToolRail), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });

  for (final size in const [Size(390, 844), Size(700, 900), Size(1280, 800)]) {
    // Touch layouts need 44 targets; wide windows are pointer-sized (32-36).
    testWidgets('every tap target is labelled${size.width < 800 ? ' and at least 44' : ''} at ${size.width.toInt()}',
        (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;
      addTearDown(tester.view.reset);
      final handle = tester.ensureSemantics();
      await _pumpEditor(tester);
      await tester.pump(const Duration(milliseconds: 100));

      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      if (size.width < 800) await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      handle.dispose();

      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 5));
    });
  }
}
