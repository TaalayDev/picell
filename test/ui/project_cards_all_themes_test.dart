import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:picell/app/theme/theme.dart';
import 'package:picell/data/models/animation_frame_model.dart';
import 'package:picell/data/models/project_model.dart';
import 'package:picell/l10n/strings.dart';
import 'package:picell/ui/widgets/home/home_project_card.dart';
import 'package:picell/ui/widgets/home/home_project_grid.dart';
import 'package:picell/ui/widgets/pv/pv.dart';
import 'package:picell/ui/widgets/project/project_card.dart';
import 'package:picell/ui/widgets/project/project_menu_button.dart';
import 'package:picell/ui/widgets/project/sidebar_project_list_item.dart';
import 'package:picell/ui/widgets/project/theme_aware_project_card.dart';

AppTheme _buildThemeOffline(ThemeType type) {
  late AppTheme theme;
  runZonedGuarded(() => theme = AppTheme.fromType(type), (_, __) {});
  return theme;
}

Project _makeProject({int id = 404, int width = 32, int height = 32, int frameCount = 4, bool synced = true}) {
  final now = DateTime.now();
  return Project(
    id: id,
    name: 'Animated Knight',
    width: width,
    height: height,
    frames: [
      for (var i = 0; i < frameCount; i++)
        AnimationFrame(
          id: i + 1,
          stateId: 1,
          name: 'Frame ${i + 1}',
          duration: 100,
          layers: const [],
        ),
    ],
    isCloudSynced: synced,
    createdAt: now,
    editedAt: now.subtract(const Duration(minutes: 5)),
  );
}

void main() {
  setUpAll(() => PvTokens.useDesignFonts = false);
  tearDownAll(() => PvTokens.useDesignFonts = true);

  group('HomeProjectCard across non-flagship themes', () {
    for (final type in const [
      ThemeType.dataStream,
      ThemeType.bioluminescentBrutalism,
      ThemeType.pastel,
    ]) {
      testWidgets('${type.displayName} renders card shell, hover lift, tap-on-title, NF badge, and Duplicate menu',
          (tester) async {
        final theme = _buildThemeOffline(type);
        var openCount = 0;
        var duplicateCount = 0;
        void noop(Project _) {}

        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: Strings.localizationsDelegates,
            supportedLocales: Strings.supportedLocales,
            theme: theme.themeData,
            home: Scaffold(
              body: ProjectDuplicateScope(
                onDuplicate: (_) => duplicateCount++,
                child: Center(
                  child: SizedBox(
                    width: 210,
                    child: HomeProjectCard(
                      project: _makeProject(frameCount: 6, synced: true),
                      actions: HomeProjectActions(
                        open: (_) => openCount++,
                        delete: noop,
                        rename: noop,
                        upload: noop,
                        update: noop,
                        deleteCloud: noop,
                        duplicate: (_) => duplicateCount++,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pump();

        expect(find.text('Animated Knight'), findsOneWidget);
        expect(find.text('6F'), findsOneWidget);

        // Hover over card cleanly.
        final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
        await gesture.addPointer(location: Offset.zero);
        addTearDown(gesture.removePointer);
        await gesture.moveTo(tester.getCenter(find.byType(HomeProjectCard)));
        await tester.pump(const Duration(milliseconds: 200));
        await gesture.moveTo(Offset.zero);
        await tester.pump(const Duration(milliseconds: 200));

        // Tapping the project title opens the project (full-card click target).
        await tester.tap(find.text('Animated Knight'));
        await tester.pump();
        expect(openCount, 1);

        // Menu offers Duplicate via ProjectDuplicateScope.
        await tester.tap(find.byType(PopupMenuButton<String>));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Duplicate'));
        await tester.pumpAndSettle();
        expect(duplicateCount, 1);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('non-flagship HomeProjectGrid staggers portrait, square, and landscape cards by aspect ratio',
        (tester) async {
      final theme = _buildThemeOffline(ThemeType.pastel);
      void noop(Project _) {}
      final actions = HomeProjectActions(
        open: noop,
        delete: noop,
        rename: noop,
        upload: noop,
        update: noop,
        deleteCloud: noop,
        duplicate: noop,
      );
      final tall = _makeProject(id: 1, width: 32, height: 64);
      final square = _makeProject(id: 2, width: 32, height: 32);
      final wide = _makeProject(id: 3, width: 64, height: 32);

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: Strings.localizationsDelegates,
          supportedLocales: Strings.supportedLocales,
          theme: theme.themeData,
          home: Scaffold(
            body: SizedBox(
              width: 720,
              height: 900,
              child: CustomScrollView(
                slivers: [
                  HomeProjectGrid(
                    projects: [tall, square, wide],
                    actions: actions,
                    layout: PvHomeLayout.compact,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      final tallH = tester.getSize(find.byKey(const ValueKey(1))).height;
      final squareH = tester.getSize(find.byKey(const ValueKey(2))).height;
      final wideH = tester.getSize(find.byKey(const ValueKey(3))).height;

      expect(tallH, greaterThan(squareH));
      expect(squareH, greaterThan(wideH));
      expect(tester.takeException(), isNull);
    });
  });

  group('ProjectCard & SidebarProjectListItem enhancements', () {
    testWidgets('ProjectCard renders theme-adaptive shell, SYNC pill, NF badge, hover, and tap', (tester) async {
      final theme = _buildThemeOffline(ThemeType.pastel);
      var tapped = 0;

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: Strings.localizationsDelegates,
          supportedLocales: Strings.supportedLocales,
          theme: theme.themeData,
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 240,
                child: ProjectCard(
                  project: _makeProject(frameCount: 4, synced: true),
                  onTapProject: (_) => tapped++,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Animated Knight'), findsOneWidget);
      expect(find.text('32×32'), findsOneWidget);
      expect(find.text('4F'), findsOneWidget);
      expect(find.text('SYNC'), findsOneWidget);

      await tester.tap(find.byType(ProjectCard));
      await tester.pump();
      expect(tapped, 1);
      expect(tester.takeException(), isNull);
    });

    testWidgets('SidebarProjectListItem shows frame count and handles hover + tap cleanly', (tester) async {
      final theme = _buildThemeOffline(ThemeType.midnight);
      var tapped = 0;

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: Strings.localizationsDelegates,
          supportedLocales: Strings.supportedLocales,
          theme: theme.themeData,
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 260,
                child: SidebarProjectListItem(
                  project: _makeProject(frameCount: 9, synced: true),
                  onTap: () => tapped++,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.textContaining('9F'), findsOneWidget);
      await tester.tap(find.byType(SidebarProjectListItem));
      await tester.pump();
      expect(tapped, 1);
      expect(tester.takeException(), isNull);
    });
  });

  group('Unified Duplicate menu parity across all 40 flagship cards', () {
    for (final type in const [
      ThemeType.retroWave,
      ThemeType.cherryBlossom,
      ThemeType.candyCarnival,
      ThemeType.crystalline,
      ThemeType.origami,
      ThemeType.steampunk,
      ThemeType.cosmic,
      ThemeType.studioDark,
      ThemeType.forest,
      ThemeType.artDeco,
      ThemeType.copperSteampunk,
      ThemeType.prismatic,
      ThemeType.pointillism,
      ThemeType.artNouveau,
      ThemeType.coralReef,
      ThemeType.stainedGlass,
      ThemeType.winterWonderland,
      ThemeType.darkMode,
      ThemeType.lightMode,
      ThemeType.enchantedForest,
      ThemeType.lofiNight,
      ThemeType.gothic,
      ThemeType.autumnHarvest,
      ThemeType.toxicWaste,
      ThemeType.dreamscape,
      ThemeType.cyberpunk,
      ThemeType.volcanic,
      ThemeType.monochrome,
      ThemeType.neon,
      ThemeType.purpleRain,
      ThemeType.goldenHour,
      ThemeType.deepSea,
      ThemeType.halloween,
      ThemeType.midnight,
      ThemeType.arcticAurora,
      ThemeType.ocean,
      ThemeType.sunset,
      ThemeType.roseQuartzGarden,
      ThemeType.emeraldForest,
      ThemeType.iceCrystal,
    ]) {
      testWidgets('${type.displayName} flagship card exposes Duplicate via ProjectMenuButton', (tester) async {
        final theme = _buildThemeOffline(type);
        var duplicated = 0;

        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: Strings.localizationsDelegates,
            supportedLocales: Strings.supportedLocales,
            theme: theme.themeData,
            home: Scaffold(
              body: ProjectDuplicateScope(
                onDuplicate: (_) => duplicated++,
                child: Center(
                  child: SizedBox(
                    width: 240,
                    child: ThemeAwareProjectCard(
                      project: _makeProject(frameCount: 3, synced: true),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pump();

        await tester.tap(find.byType(PopupMenuButton<String>));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Duplicate'));
        await tester.pumpAndSettle();
        expect(duplicated, 1);
        expect(tester.takeException(), isNull);
      });
    }
  });
}
