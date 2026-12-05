import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:picell/app/theme/theme.dart';
import 'package:picell/core/utils/ios_duo_layout.dart';
import 'package:picell/data/models/project_model.dart';
import 'package:picell/l10n/strings.dart';
import 'package:picell/providers/editor_workspace_provider.dart';
import 'package:picell/ui/screens/editor/editor_layout.dart';
import 'package:picell/ui/screens/editor/editor_workspace_scope.dart';
import 'package:picell/ui/widgets/editor/editor_atoms.dart';
import 'package:picell/ui/widgets/editor/editor_top_bar.dart';
import 'package:picell/ui/widgets/home/home_pill_button.dart';

Project _project(int id, String name, {int size = 32}) => Project(
      id: id,
      name: name,
      width: size,
      height: size,
      createdAt: DateTime(2026),
      editedAt: DateTime(2026),
    );

class _Calls {
  final activated = <int>[];
  final closed = <int>[];
  var opened = 0;
  var exited = 0;
  var exported = 0;
  var undone = 0;
  var gridToggles = 0;
}

Future<_Calls> _pump(
  WidgetTester tester,
  Size size, {
  bool sessionOpen = false,
  bool withScope = true,
  Locale? locale,
  DuoTopBarMetrics? duo,
  String title = 'Frog Knight',
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);
  final calls = _Calls();

  final state = EditorWorkspaceState(
    tabs: [
      ProjectEditorTab(project: _project(1, title)),
      ProjectEditorTab(project: _project(2, 'Cave Tiles', size: 128), hasUnsavedChanges: true),
    ],
    activeProjectId: 1,
  );

  Widget bar = Builder(
    builder: (context) {
      final editorClass = EditorClass.of(context);
      return EditorTopBar(
        editorClass: editorClass,
        projectId: 1,
        title: title,
        sizeLabel: '32×32',
        onUndo: () => calls.undone++,
        onShowHistory: () {},
        onExport: () => calls.exported++,
        sessionOpen: sessionOpen,
        viewToggles: [
          (
            key: const ValueKey('grid'),
            icon: Icons.grid_on_rounded,
            label: 'Show Grid',
            shortcut: null,
            active: true,
            onToggle: () => calls.gridToggles++,
          ),
        ],
        moreMenu: EditorIconButton(
          key: const ValueKey('editor-top-more'),
          icon: Icons.more_horiz,
          label: 'More',
          onPressed: () {},
          tileSize: 36,
        ),
      );
    },
  );
  if (withScope) {
    bar = EditorWorkspaceScope(
      state: state,
      onActivate: calls.activated.add,
      onClose: calls.closed.add,
      onReorder: (_, __) {},
      onOpenProject: () => calls.opened++,
      onExit: () => calls.exited++,
      child: bar,
    );
  }
  if (duo != null) bar = DuoLayoutScope(topBarMetrics: duo, child: bar);

  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.fromType(ThemeType.darkMode).themeData,
      locale: locale,
      localizationsDelegates: Strings.localizationsDelegates,
      supportedLocales: Strings.supportedLocales,
      home: Scaffold(body: Column(children: [bar, const Expanded(child: SizedBox())])),
    ),
  );
  await tester.pumpAndSettle();
  return calls;
}

void main() {
  setUpAll(() => PvTokens.useDesignFonts = false);

  for (final size in const [
    Size(320, 640),
    Size(390, 844),
    Size(466, 678),
    Size(700, 900),
    Size(800, 600),
    Size(1280, 800)
  ]) {
    for (final locale in const [Locale('en'), Locale('ru')]) {
      testWidgets('fits at ${size.width.toInt()} (${locale.languageCode})', (tester) async {
        await _pump(tester, size, locale: locale, title: 'A very long project name that keeps going');
        final cls = EditorClass.forWidth(size.width);
        expect(tester.getSize(find.byKey(const ValueKey('editor-top-bar'))).height, cls.metrics.topBar);
        expect(find.byKey(const ValueKey('editor-top-export')), findsOneWidget);
        expect(find.byKey(const ValueKey('editor-top-home')), cls.isWide ? findsOneWidget : findsNothing);
        expect(find.byKey(const ValueKey('editor-top-back')), cls.isWide ? findsNothing : findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('wide shows tabs, history and view toggles, and they act', (tester) async {
    final calls = await _pump(tester, const Size(1280, 800));

    expect(find.byKey(const ValueKey('editor-tab-1')), findsOneWidget);
    expect(find.byKey(const ValueKey('editor-tab-2')), findsOneWidget);
    expect(find.byKey(const ValueKey('editor-unsaved-dot')), findsOneWidget);
    expect(find.text('128×128'), findsOneWidget);

    await tester.tap(find.text('Cave Tiles'));
    await tester.tap(find.byKey(const ValueKey('editor-top-add-tab')));
    await tester.tap(find.byKey(const ValueKey('editor-top-home')));
    await tester.tap(find.byKey(const ValueKey('editor-top-undo')));
    await tester.tap(find.byKey(const ValueKey('grid')));
    await tester.tap(find.byKey(const ValueKey('editor-top-export')));
    expect(calls.activated, [2]);
    expect(calls.opened, 1);
    expect(calls.exited, 1);
    expect(calls.undone, 1);
    expect(calls.gridToggles, 1);
    expect(calls.exported, 1);

    // Redo has no handler here, so it is disabled.
    final redo = tester.widget<EditorIconButton>(find.byKey(const ValueKey('editor-top-redo')));
    expect(redo.onPressed, isNull);
    expect(tester.widget<EditorIconButton>(find.byKey(const ValueKey('grid'))).selected, isTrue);
  });

  testWidgets('very narrow phones keep Export as an icon button', (tester) async {
    final calls = await _pump(tester, const Size(320, 640));
    expect(find.byType(HomePillButton), findsNothing);
    expect(find.bySemanticsLabel('Export'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('editor-top-export')));
    expect(calls.exported, 1);
  });

  testWidgets('Export is the filled accent until a session opens', (tester) async {
    await _pump(tester, const Size(390, 844));
    expect(tester.widget<HomePillButton>(find.byKey(const ValueKey('editor-top-export'))).filled, isTrue);

    await _pump(tester, const Size(390, 844), sessionOpen: true);
    expect(tester.widget<HomePillButton>(find.byKey(const ValueKey('editor-top-export'))).filled, isFalse);
  });

  testWidgets('phone project pill shows the project and switches tabs', (tester) async {
    final calls = await _pump(tester, const Size(390, 844));

    expect(find.byKey(const ValueKey('editor-tab-1')), findsNothing);
    expect(find.byKey(const ValueKey('editor-top-undo')), findsNothing);
    expect(find.text('Frog Knight'), findsOneWidget);
    expect(find.text('32×32'), findsOneWidget);
    expect(find.byKey(const ValueKey('editor-saved-dot')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('editor-project-pill')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('editor-project-switcher')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('editor-switcher-2')));
    await tester.pumpAndSettle();
    expect(calls.activated, [2]);

    await tester.tap(find.byKey(const ValueKey('editor-project-pill')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('editor-switcher-open')));
    await tester.pumpAndSettle();
    expect(calls.opened, 1);

    await tester.tap(find.byKey(const ValueKey('editor-top-back')));
    expect(calls.exited, 1);
  });

  testWidgets('without a workspace the pill does not open a switcher', (tester) async {
    await _pump(tester, const Size(390, 844), withScope: false);
    await tester.tap(find.byKey(const ValueKey('editor-project-pill')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('editor-project-switcher')), findsNothing);
    expect(find.byIcon(Icons.expand_more_rounded), findsNothing);
  });

  testWidgets('keeps clear of the Duo status cluster', (tester) async {
    await _pump(
      tester,
      const Size(466, 678),
      duo: const DuoTopBarMetrics(topOffset: 12, bottomPadding: 4, trailingClearance: 72),
    );
    final export = tester.getRect(find.byKey(const ValueKey('editor-top-export')));
    expect(export.right, lessThanOrEqualTo(466 - 72));
    expect(tester.getRect(find.byKey(const ValueKey('editor-top-bar'))).top, 12);
  });

  testWidgets('phone project pill stays aligned next to the back button', (tester) async {
    await _pump(tester, const Size(390, 844), title: 'as');
    final back = tester.getRect(find.byKey(const ValueKey('editor-top-back')));
    final pill = tester.getRect(find.byKey(const ValueKey('editor-project-pill')));
    expect(pill.left - back.right, lessThanOrEqualTo(12));
  });
}
