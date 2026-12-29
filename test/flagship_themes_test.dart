import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:picell/app/theme/flagship/project_card_data.dart';
import 'package:picell/app/theme/theme.dart';
import 'package:picell/data/models/animation_frame_model.dart';
import 'package:picell/data/models/project_model.dart';
import 'package:picell/l10n/strings.dart';
import 'package:picell/ui/widgets/animated_background.dart';

double _contrastRatio(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  return la > lb ? (la + 0.05) / (lb + 0.05) : (lb + 0.05) / (la + 0.05);
}

const _allFlagships = [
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
  ThemeType.pastel,
  ThemeType.dataStream,
  ThemeType.bioluminescentBrutalism,
];

void main() {
  setUpAll(() => PvTokens.useDesignFonts = false);
  tearDownAll(() => PvTokens.useDesignFonts = true);

  Project makeProject() {
    final now = DateTime.now();
    return Project(
      id: 101,
      name: 'Pixel Hero',
      width: 32,
      height: 32,
      frames: [
        for (var i = 0; i < 6; i++)
          AnimationFrame(id: i + 1, stateId: 1, name: 'Frame ${i + 1}', duration: 100, layers: const []),
      ],
      isCloudSynced: true,
      createdAt: now,
      editedAt: now.subtract(const Duration(minutes: 20)),
    );
  }

  test('every ThemeType in Picell (43/43) is registered as a flagship theme', () {
    expect(_allFlagships.toSet(), equals(ThemeType.values.toSet()));
  });

  test('the selector keeps the eight original flagship themes free', () {
    expect(ThemeType.flagshipThemeTypes, unorderedEquals([
      ThemeType.retroWave,
      ThemeType.cherryBlossom,
      ThemeType.candyCarnival,
      ThemeType.crystalline,
      ThemeType.origami,
      ThemeType.steampunk,
      ThemeType.cosmic,
      ThemeType.studioDark,
    ]));
    expect(ThemeType.flagshipThemeTypes.where((type) => type.isLocked), isEmpty);
    expect(ThemeType.lockedThemeTypes, hasLength(22));
  });

  for (final type in _allFlagships) {
    group('Flagship theme: ${type.displayName}', () {
      test('meets WCAG AA text, muted, accent, and badge contrast & exposes complete flagship chrome', () {
        final theme = AppTheme.fromType(type);
        final tokens = PvTokens.fromTheme(theme);
        final flagship = theme.flagship;

        expect(flagship, isNotNull);
        expect(flagship!.isFlagship, isTrue);
        expect(flagship.cardBuilder, isNotNull);
        expect(flagship.transitionBuilder, isNotNull);
        expect(flagship.appBarWrapper, isNotNull);

        expect(_contrastRatio(theme.textPrimary, theme.background), greaterThanOrEqualTo(4.5));
        expect(_contrastRatio(theme.textPrimary, theme.surface), greaterThanOrEqualTo(4.5));
        expect(_contrastRatio(theme.textPrimary, theme.surfaceVariant), greaterThanOrEqualTo(4.5));
        expect(_contrastRatio(theme.textSecondary, theme.surface), greaterThanOrEqualTo(4.5));
        expect(_contrastRatio(theme.textSecondary, theme.surfaceVariant), greaterThanOrEqualTo(4.5));
        expect(_contrastRatio(tokens.textMuted, tokens.surface), greaterThanOrEqualTo(4.5));
        expect(_contrastRatio(tokens.textMuted, tokens.surfaceHigh), greaterThanOrEqualTo(4.5));
        expect(_contrastRatio(theme.onAccent, theme.accentColor), greaterThanOrEqualTo(4.5));
        expect(_contrastRatio(flagship.badgeTextColor, flagship.badgeColor), greaterThanOrEqualTo(4.5));

        expect(_contrastRatio(theme.onPrimary, theme.primaryColor), greaterThanOrEqualTo(4.5));
      });

      testWidgets('card renders cleanly, handles hover, and Edit popup menu invokes onTapProject', (tester) async {
        final theme = AppTheme.fromType(type);
        final flagship = theme.flagship!;
        var openCount = 0;

        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: Strings.localizationsDelegates,
            supportedLocales: Strings.supportedLocales,
            theme: theme.themeData,
            home: Builder(
              builder: (context) => Scaffold(
                appBar: flagship.appBarWrapper!(context, AppBar(title: Text(type.displayName))),
                body: Center(
                  child: SizedBox(
                    width: 240,
                    child: flagship.cardBuilder!(
                      context,
                      ProjectCardData(
                        project: makeProject(),
                        onTapProject: (_) => openCount++,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pump();

        // Hover enter & exit should never throw or overflow.
        final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
        await gesture.addPointer(location: Offset.zero);
        addTearDown(gesture.removePointer);
        await gesture.moveTo(tester.getCenter(find.byType(SizedBox).first));
        await tester.pump(const Duration(milliseconds: 200));
        await gesture.moveTo(Offset.zero);
        await tester.pump(const Duration(milliseconds: 200));

        // Regression test: tapping "Edit" in the card popup menu must open the project.
        await tester.tap(find.byType(PopupMenuButton<String>));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Edit'));
        await tester.pumpAndSettle();
        expect(openCount, 1, reason: '${type.displayName} card Edit menu must call onTapProject');
        expect(tester.takeException(), isNull);
      });

      testWidgets('background and transition respect reduced motion (disableAnimations: true)', (tester) async {
        final theme = AppTheme.fromType(type);
        final controller = AnimationController(vsync: const TestVSync(), duration: const Duration(milliseconds: 300));
        addTearDown(controller.dispose);
        controller.value = 0.4;

        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(disableAnimations: true),
            child: MaterialApp(
              theme: theme.themeData,
              home: Builder(
                builder: (context) => theme.flagship!.transitionBuilder!(
                  context,
                  controller,
                  kAlwaysDismissedAnimation,
                  Scaffold(
                    body: AnimatedBackground(
                      appTheme: theme,
                      enableAnimation: false,
                      child: const Center(child: Text('Calm')),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        expect(find.text('Calm'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    });
  }
}
