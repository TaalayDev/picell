import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:picell/app/theme/theme.dart';
import 'package:picell/pixel/tools.dart';
import 'package:picell/ui/screens/editor/edit_session.dart';
import 'package:picell/ui/screens/editor/editor_layout.dart';
import 'package:picell/ui/screens/editor/editor_scaffold.dart';
import 'package:picell/ui/widgets/editor/editor_atoms.dart';

/// Sizes from the editor spec: phone, compact fold, compact landscape fold,
/// the first wide width, and desktop.
const _sizes = [Size(390, 844), Size(466, 678), Size(700, 900), Size(800, 600), Size(1280, 800)];

Widget _slot(String name, {double? width, double? height}) => SizedBox(
      key: ValueKey(name),
      width: width ?? double.infinity,
      height: height ?? double.infinity,
      child: Text(name),
    );

Future<void> _pumpScaffold(WidgetTester tester, Size size, ThemeType theme) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.fromType(theme).themeData,
      home: Scaffold(
        body: EditorScaffold(
          builder: (context, editorClass) {
            final m = editorClass.metrics;
            return EditorSlots(
              topBar: _slot('top', height: m.topBar),
              stage: _slot('stage'),
              timeline: _slot('timeline', height: m.timelineExpanded),
              toolRail: _slot('rail', width: m.toolRail),
              inspector: _slot('inspector', width: m.inspector),
              colorStrip: _slot('strip', height: m.colorStrip),
              toolDock: _slot('dock', height: m.toolDock),
            );
          },
        ),
      ),
    ),
  );
}

void main() {
  setUpAll(() => PvTokens.useDesignFonts = false);

  group('EditorClass', () {
    test('splits at 600 and 800', () {
      expect(EditorClass.forWidth(320), EditorClass.phone);
      expect(EditorClass.forWidth(599.9), EditorClass.phone);
      expect(EditorClass.forWidth(600), EditorClass.compact);
      expect(EditorClass.forWidth(799.9), EditorClass.compact);
      expect(EditorClass.forWidth(800), EditorClass.wide);
      expect(EditorClass.forWidth(1920), EditorClass.wide);
    });

    test('metrics follow the spec', () {
      expect(EditorClass.phone.metrics.topBar, 48);
      expect(EditorClass.phone.metrics.colorStrip, 52);
      expect(EditorClass.compact.metrics.topBar, 44);
      expect(EditorClass.compact.metrics.toolDock, 52);
      expect(EditorClass.wide.metrics.toolRail, 56);
      expect(EditorClass.wide.metrics.inspector, 280);
      expect(EditorClass.wide.metrics.timelineCollapsed, 36);
    });
  });

  group('EditSession.resolve', () {
    test('nothing open on a plain tool with no selection', () {
      expect(EditSession.resolve(tool: PixelTool.pencil, hasSelection: false, hasTransformSession: false), isNull);
    });

    test('a transform outranks everything', () {
      expect(
        EditSession.resolve(tool: PixelTool.pen, hasSelection: true, hasTransformSession: true),
        const TransformSession(),
      );
    });

    test('pen and gradient tools own their sessions', () {
      expect(EditSession.resolve(tool: PixelTool.pen, hasSelection: true, hasTransformSession: false),
          const PenPathSession());
      expect(EditSession.resolve(tool: PixelTool.gradient, hasSelection: false, hasTransformSession: false),
          const GradientSession());
    });

    test('a selection opens a session with any other tool', () {
      expect(EditSession.resolve(tool: PixelTool.pencil, hasSelection: true, hasTransformSession: false),
          const SelectionSession());
    });
  });

  group('EditorScaffold', () {
    for (final theme in const [ThemeType.darkMode, ThemeType.lightMode]) {
      for (final size in _sizes) {
        testWidgets('places the slots at ${size.width.toInt()}×${size.height.toInt()} (${theme.name})', (tester) async {
          await _pumpScaffold(tester, size, theme);
          final wide = size.width >= 800;

          expect(find.byKey(const ValueKey('rail')), wide ? findsOneWidget : findsNothing);
          expect(find.byKey(const ValueKey('inspector')), wide ? findsOneWidget : findsNothing);
          expect(find.byKey(const ValueKey('strip')), wide ? findsNothing : findsOneWidget);
          expect(find.byKey(const ValueKey('dock')), wide ? findsNothing : findsOneWidget);

          final stage = tester.getRect(find.byKey(const ValueKey('stage')));
          final top = tester.getRect(find.byKey(const ValueKey('top')));
          final timeline = tester.getRect(find.byKey(const ValueKey('timeline')));
          expect(stage.top, top.bottom);
          expect(timeline.top, stage.bottom);
          if (wide) {
            expect(stage.left, tester.getRect(find.byKey(const ValueKey('rail'))).right);
            expect(stage.right, tester.getRect(find.byKey(const ValueKey('inspector'))).left);
            expect(timeline.bottom, size.height);
          } else {
            expect(stage.width, size.width);
            expect(tester.getRect(find.byKey(const ValueKey('dock'))).bottom, size.height);
          }
          expect(tester.takeException(), isNull);
        });
      }
    }

    testWidgets('picks the layout from its own width, not the window', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(1280, 800);
      addTearDown(tester.view.reset);
      EditorClass? seen;
      await tester.pumpWidget(
        MaterialApp(
          home: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 500,
              child: EditorScaffold(builder: (context, editorClass) {
                seen = editorClass;
                return EditorSlots(topBar: const SizedBox(), stage: const SizedBox(), timeline: const SizedBox());
              }),
            ),
          ),
        ),
      );
      expect(seen, EditorClass.phone);
    });
  });

  group('EditorIconButton', () {
    Future<void> pumpButton(WidgetTester tester, Widget button) => tester.pumpWidget(
          MaterialApp(
              theme: AppTheme.fromType(ThemeType.darkMode).themeData, home: Scaffold(body: Center(child: button))),
        );

    testWidgets('keeps a 44 target around a smaller tile and taps', (tester) async {
      var taps = 0;
      await pumpButton(
        tester,
        EditorIconButton(icon: Icons.edit, label: 'Pencil', shortcut: 'B', onPressed: () => taps++, tileSize: 40),
      );
      expect(tester.getSize(find.byType(EditorIconButton)), const Size.square(44));
      await tester.tap(find.byType(EditorIconButton));
      expect(taps, 1);
    });

    testWidgets('names itself and its state for screen readers', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpButton(
        tester,
        EditorIconButton(icon: Icons.edit, label: 'Pencil', onPressed: () {}, selected: true),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Pencil')),
        matchesSemantics(
            label: 'Pencil',
            isButton: true,
            isSelected: true,
            isEnabled: true,
            hasEnabledState: true,
            hasTapAction: true,
            hasSelectedState: true),
      );
      handle.dispose();
    });

    testWidgets('shows the shortcut in the tooltip and a layer badge', (tester) async {
      await pumpButton(
        tester,
        EditorIconButton(icon: Icons.layers, label: 'Layers', shortcut: 'L', onPressed: () {}, badge: '4'),
      );
      expect(find.text('4'), findsOneWidget);
      final tooltip = tester.widget<Tooltip>(find.byType(Tooltip));
      expect(tooltip.message, 'Layers  L');
    });
  });

  testWidgets('EditorFloatingPill is 52 high', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.fromType(ThemeType.darkMode).themeData,
        home: const Scaffold(body: Center(child: EditorFloatingPill(child: SizedBox(width: 200)))),
      ),
    );
    expect(tester.getSize(find.byType(EditorFloatingPill)).height, 52);
  });
}
