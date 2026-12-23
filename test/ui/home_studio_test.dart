import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:picell/app/theme/theme.dart';
import 'package:picell/data.dart';
import 'package:picell/l10n/strings.dart';
import 'package:picell/ui/widgets/home/home_project_card.dart';
import 'package:picell/ui/widgets/home/home_studio.dart';
import 'package:picell/ui/widgets/pv/pv.dart';

final _projects = [
  for (final (index, name) in ['Frog Knight', 'Slime Hop', 'A very long project name that goes on'].indexed)
    Project(
      id: index + 1,
      name: name,
      width: 128,
      height: 128,
      isCloudSynced: index == 0,
      thumbnail: Uint8List(128 * 128 * 4),
      createdAt: DateTime(2026),
      editedAt: DateTime(2026, 6, 10 - index),
    ),
];

AppTheme _unthemedAppTheme() {
  final base = AppTheme.fromType(ThemeType.darkMode);
  return AppTheme(
    type: base.type,
    isDark: base.isDark,
    primaryColor: base.primaryColor,
    primaryVariant: base.primaryVariant,
    onPrimary: base.onPrimary,
    accentColor: base.accentColor,
    onAccent: base.onAccent,
    background: base.background,
    surface: base.surface,
    surfaceVariant: base.surfaceVariant,
    textPrimary: base.textPrimary,
    textSecondary: base.textSecondary,
    textDisabled: base.textDisabled,
    divider: base.divider,
    toolbarColor: base.toolbarColor,
    error: base.error,
    success: base.success,
    warning: base.warning,
    gridLine: base.gridLine,
    gridBackground: base.gridBackground,
    canvasBackground: base.canvasBackground,
    selectionOutline: base.selectionOutline,
    selectionFill: base.selectionFill,
    activeIcon: base.activeIcon,
    inactiveIcon: base.inactiveIcon,
    textTheme: base.textTheme,
    primaryFontWeight: base.primaryFontWeight,
    geometry: AppThemeGeometry.defaults,
    flagship: null,
  );
}

Future<void> _pump(
  WidgetTester tester,
  double width, {
  AppTheme? theme,
  List<Project>? projects,
  void Function(Project)? onOpen,
  void Function(Project)? onDuplicate,
  bool libraryOnly = false,
}) async {
  void noop(Project _) {}
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(width, 1400);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(ProviderScope(
    child: MaterialApp(
      theme: (theme ?? _unthemedAppTheme()).themeData,
      localizationsDelegates: Strings.localizationsDelegates,
      supportedLocales: Strings.supportedLocales,
      home: Scaffold(
        body: HomeStudio(
          libraryOnly: libraryOnly,
          projects: AsyncData(projects ?? _projects),
          layout: PvHomeLayout.forWidth(width),
          actions: HomeProjectActions(
            open: onOpen ?? noop,
            delete: noop,
            rename: noop,
            upload: noop,
            update: noop,
            deleteCloud: noop,
            duplicate: onDuplicate ?? noop,
          ),
          firstRun: const Text('first run'),
          onImport: () {},
          onRetry: () {},
          challenges: const SizedBox(height: 56),
        ),
      ),
    ),
  ));
  // Some themed cards animate forever, so pumpAndSettle would never return.
  await tester.pump(const Duration(seconds: 1));
}

void main() {
  setUpAll(() => PvTokens.useDesignFonts = false);

  for (final width in const [320.0, 390.0, 466.0, 700.0, 1048.0]) {
    testWidgets('lays out at ${width.toInt()}', (tester) async {
      await _pump(tester, width);
      expect(tester.takeException(), isNull);
      expect(find.byType(HomeProjectCard), findsNWidgets(3));
    });
  }

  testWidgets('resume opens the latest, search and filter narrow the grid', (tester) async {
    final opened = <int>[];
    await _pump(tester, 390, onOpen: (project) => opened.add(project.id));
    await tester.tap(find.byKey(const ValueKey('home-resume')));
    expect(opened, [1]);

    await tester.enterText(find.byKey(const ValueKey('home-search')), 'slime');
    await tester.pump();
    expect(find.byType(HomeProjectCard), findsOneWidget);

    await tester.enterText(find.byKey(const ValueKey('home-search')), 'nothing');
    await tester.pump();
    expect(find.byType(HomeProjectCard), findsNothing);
    await tester.tap(find.byKey(const ValueKey('home-clear-filters')));
    await tester.pump();
    expect(find.byType(HomeProjectCard), findsNWidgets(3));

    await tester.tap(find.byKey(const ValueKey('home-filter-sort')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cloud'));
    await tester.pumpAndSettle();
    expect(find.byType(HomeProjectCard), findsOneWidget);
  });

  testWidgets('the card menu and a long press both offer Duplicate', (tester) async {
    final copied = <int>[];
    await _pump(tester, 390, onDuplicate: (project) => copied.add(project.id));

    await tester.tap(find.byType(PopupMenuButton<String>).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Duplicate'));
    await tester.pumpAndSettle();

    await tester.longPress(find.text('Slime Hop'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Duplicate'));
    await tester.pumpAndSettle();
    expect(copied, [1, 2]);
  });

  testWidgets('All projects is the grid without the resume card', (tester) async {
    await _pump(tester, 1048, libraryOnly: true);
    expect(find.text('All projects'), findsOneWidget);
    expect(find.byKey(const ValueKey('home-resume')), findsNothing);
    expect(find.byType(HomeProjectCard), findsNWidgets(3));
    expect(find.byKey(const ValueKey('home-search')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('no projects shows the first-run state', (tester) async {
    await _pump(tester, 390, projects: const []);
    expect(find.text('first run'), findsOneWidget);
    expect(find.byKey(const ValueKey('home-search')), findsNothing);
  });

  testWidgets('themed project cards fit the two and three column grids', (tester) async {
    final failures = <String>[];
    for (final type in ThemeType.values) {
      final theme = AppTheme.fromType(type);
      for (final width in const [320.0, 390.0, 700.0]) {
        await tester.pumpWidget(const SizedBox());
        await _pump(tester, width, theme: theme);
        final error = tester.takeException();
        if (error != null) failures.add('${type.name} at ${width.toInt()}: ${'$error'.split('\n').first}');
        while (tester.takeException() != null) {}
      }
    }
    expect(failures, isEmpty);
  });
}
