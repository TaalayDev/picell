import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:picell/app/routing/transitions/candy_bounce_transition.dart';
import 'package:picell/app/theme/candy_carnival.dart';
import 'package:picell/app/theme/flagship/flagship_extensions.dart';
import 'package:picell/app/theme/theme.dart';
import 'package:picell/data/models/animation_frame_model.dart';
import 'package:picell/data/models/project_model.dart';
import 'package:picell/l10n/strings.dart';
import 'package:picell/ui/widgets/animated_background.dart';
import 'package:picell/ui/widgets/project/flagship/candy_carnival_project_card.dart';

double _contrastRatio(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  return la > lb ? (la + 0.05) / (lb + 0.05) : (lb + 0.05) / (la + 0.05);
}

void main() {
  setUpAll(() => PvTokens.useDesignFonts = false);
  tearDownAll(() => PvTokens.useDesignFonts = true);

  group('Candy Carnival color system, chips & safe geometry', () {
    test('meets WCAG AA (>= 4.5:1) contrast on theme colors, AppBar gradient, badge, and all card chips', () {
      final theme = AppTheme.fromType(ThemeType.candyCarnival);
      final tokens = PvTokens.fromTheme(theme);
      final flagship = theme.flagship!;

      expect(theme.isDark, isFalse);
      expect(_contrastRatio(theme.textPrimary, theme.background), greaterThanOrEqualTo(4.5));
      expect(_contrastRatio(theme.textPrimary, theme.surface), greaterThanOrEqualTo(4.5));
      expect(_contrastRatio(theme.textPrimary, theme.surfaceVariant), greaterThanOrEqualTo(4.5));
      expect(_contrastRatio(theme.textSecondary, theme.surface), greaterThanOrEqualTo(4.5));
      expect(_contrastRatio(theme.textSecondary, theme.surfaceVariant), greaterThanOrEqualTo(4.5));
      expect(_contrastRatio(tokens.textMuted, tokens.surface), greaterThanOrEqualTo(4.5));
      expect(_contrastRatio(tokens.textMuted, tokens.surfaceHigh), greaterThanOrEqualTo(4.5));

      expect(_contrastRatio(theme.primaryColor, theme.surface), greaterThanOrEqualTo(4.5));
      expect(_contrastRatio(theme.onPrimary, theme.primaryColor), greaterThanOrEqualTo(4.5));
      expect(_contrastRatio(theme.accentColor, theme.surface), greaterThanOrEqualTo(4.5));
      expect(_contrastRatio(theme.onAccent, theme.accentColor), greaterThanOrEqualTo(4.5));
      expect(_contrastRatio(flagship.badgeTextColor, flagship.badgeColor), greaterThanOrEqualTo(4.5));

      // Light strawberry-vanilla AppBar gradient keeps dark plum foreground highly readable.
      final appBarColors = (flagship.appBarGradient! as LinearGradient).colors;
      for (final bg in appBarColors) {
        expect(_contrastRatio(theme.textPrimary, bg), greaterThanOrEqualTo(10.0));
      }

      // Every confectionery frosting chip meets WCAG AA (>= 4.5:1).
      expect(
        _contrastRatio(CandyCarnivalProjectCard.chipBerryInk, CandyCarnivalProjectCard.chipBerryBg),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(CandyCarnivalProjectCard.chipMintInk, CandyCarnivalProjectCard.chipMintBg),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(CandyCarnivalProjectCard.chipGrapeInk, CandyCarnivalProjectCard.chipGrapeBg),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(CandyCarnivalProjectCard.chipCaramelInk, CandyCarnivalProjectCard.chipCaramelBg),
        greaterThanOrEqualTo(4.5),
      );
    });

    test('hoverCurve stays safely in [0.0, 1.0] without negative overshoot', () {
      final curve = AppThemeGeometry.candyCarnival.hoverCurve;
      for (var i = 0; i <= 20; i++) {
        final v = curve.transform(i / 20.0);
        expect(v, greaterThanOrEqualTo(0.0));
        expect(v, lessThanOrEqualTo(1.0));
      }
    });
  });

  group('Candy Carnival deterministic fairground background', () {
    testWidgets('renders smoothly across live viewport resizes, static mode, and reduced motion', (tester) async {
      final theme = AppTheme.fromType(ThemeType.candyCarnival);
      addTearDown(tester.view.reset);

      for (final size in const [Size(390, 844), Size(1440, 900), Size(120, 80)]) {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;

        await tester.pumpWidget(
          MaterialApp(
            theme: theme.themeData,
            home: Scaffold(
              body: Builder(
                builder: (context) {
                  expect(context.isFlagship, isTrue);
                  return AnimatedBackground(
                    appTheme: theme,
                    child: const SizedBox.expand(),
                  );
                },
              ),
            ),
          ),
        );

        await tester.pump();
        await tester.pump(const Duration(seconds: 4));
        await tester.pump(const Duration(seconds: 8));
        expect(tester.takeException(), isNull);
      }

      // Reduced motion & paused mode freeze cleanly.
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: MaterialApp(
            theme: theme.themeData,
            home: Scaffold(
              body: CandyCarnivalBackground(theme: theme, enableAnimation: false),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
    });
  });

  group('CandyCarnivalProjectCard, AppBar ribbon & Transition', () {
    Project makeProject({int frameCount = 1, bool synced = false}) {
      final now = DateTime.now();
      return Project(
        id: 88,
        name: 'Cotton Cloud',
        width: 32,
        height: 32,
        frames: [
          for (var i = 0; i < frameCount; i++)
            AnimationFrame(id: i + 1, stateId: 1, name: 'Frame ${i + 1}', duration: 100, layers: const []),
        ],
        isCloudSynced: synced,
        createdAt: now,
        editedAt: now.subtract(const Duration(minutes: 10)),
      );
    }

    testWidgets('renders confectionery chips, diagonal candy border hover, tap, and Edit menu', (tester) async {
      final theme = AppTheme.fromType(ThemeType.candyCarnival);
      var openCount = 0;

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: Strings.localizationsDelegates,
          supportedLocales: Strings.supportedLocales,
          theme: theme.themeData,
          home: Builder(
            builder: (context) => Scaffold(
              appBar: theme.flagship!.appBarWrapper!(context, AppBar(title: const Text('Carnival'))),
              body: Center(
                child: SizedBox(
                  width: 240,
                  child: CandyCarnivalProjectCard(
                    project: makeProject(frameCount: 5, synced: true),
                    onTapProject: (_) => openCount++,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Cotton Cloud'), findsOneWidget);
      expect(find.text('32×32'), findsOneWidget);
      expect(find.text('5F'), findsOneWidget);
      expect(find.text('SYNC'), findsOneWidget);

      final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await gesture.addPointer(location: Offset.zero);
      addTearDown(gesture.removePointer);
      await gesture.moveTo(tester.getCenter(find.byType(CandyCarnivalProjectCard)));
      await tester.pump(const Duration(milliseconds: 250));
      await gesture.moveTo(Offset.zero);
      await tester.pump(const Duration(milliseconds: 250));

      await tester.tap(find.byType(PopupMenuButton<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Edit'));
      await tester.pumpAndSettle();
      expect(openCount, 1);

      await tester.tap(find.byType(CandyCarnivalProjectCard));
      await tester.pump();
      expect(openCount, 2);
      expect(tester.takeException(), isNull);
    });

    testWidgets('CandyBounceTransition animates normally and falls back cleanly under reduced motion', (tester) async {
      final theme = AppTheme.fromType(ThemeType.candyCarnival);
      final controller = AnimationController(vsync: const TestVSync(), duration: const Duration(milliseconds: 360));
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        MaterialApp(
          theme: theme.themeData,
          home: CandyBounceTransition(
            animation: controller,
            child: const Center(child: Text('Sweet')),
          ),
        ),
      );
      controller.value = 0.3;
      await tester.pump();
      expect(find.text('Sweet'), findsOneWidget);
      expect(
        find.descendant(of: find.byType(CandyBounceTransition), matching: find.byType(ScaleTransition)),
        findsOneWidget,
      );

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: MaterialApp(
            theme: theme.themeData,
            home: CandyBounceTransition(
              animation: controller,
              child: const Center(child: Text('Calm')),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(
        find.descendant(of: find.byType(CandyBounceTransition), matching: find.byType(FadeTransition)),
        findsOneWidget,
      );
      expect(
        find.descendant(of: find.byType(CandyBounceTransition), matching: find.byType(ScaleTransition)),
        findsNothing,
      );
      expect(tester.takeException(), isNull);
    });
  });
}
