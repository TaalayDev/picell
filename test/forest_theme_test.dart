import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:picell/app/routing/transitions/forest_canopy_transition.dart';
import 'package:picell/app/theme/flagship/flagship_extensions.dart';
import 'package:picell/app/theme/forest.dart';
import 'package:picell/app/theme/theme.dart';
import 'package:picell/data/models/animation_frame_model.dart';
import 'package:picell/data/models/project_model.dart';
import 'package:picell/l10n/strings.dart';
import 'package:picell/ui/widgets/animated_background.dart';
import 'package:picell/ui/widgets/project/flagship/forest_project_card.dart';

double _contrastRatio(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  return la > lb ? (la + 0.05) / (lb + 0.05) : (lb + 0.05) / (la + 0.05);
}

void main() {
  setUpAll(() => PvTokens.useDesignFonts = false);
  tearDownAll(() => PvTokens.useDesignFonts = true);

  group('Forest color system, geometry & timing', () {
    test('meets WCAG AA (>= 4.5:1) across theme tokens, surfaces, AppBar, badge, and botanical chips', () {
      final theme = AppTheme.fromType(ThemeType.forest);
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
      expect(_contrastRatio(theme.onAccent, theme.accentColor), greaterThanOrEqualTo(4.5));
      expect(_contrastRatio(theme.textTheme.labelLarge!.color!, theme.surface), greaterThanOrEqualTo(4.5));
      expect(_contrastRatio(flagship.badgeTextColor, flagship.badgeColor), greaterThanOrEqualTo(4.5));

      final appBarColors = (flagship.appBarGradient! as LinearGradient).colors;
      for (final bg in appBarColors) {
        expect(_contrastRatio(theme.textPrimary, bg), greaterThanOrEqualTo(10.0));
      }

      // Botanical card chips & sync pill meet WCAG AA (>= 4.5:1)
      expect(
        _contrastRatio(ForestProjectCard.syncPillInk, ForestProjectCard.syncPillBg),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(ForestProjectCard.chipPineInk, ForestProjectCard.chipPineBg),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(ForestProjectCard.chipMossInk, ForestProjectCard.chipMossBg),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(ForestProjectCard.chipAmberInk, ForestProjectCard.chipAmberBg),
        greaterThanOrEqualTo(4.5),
      );
    });

    test('uses dedicated AppThemeGeometry.forest, calm 52s loop, and 340ms transition', () {
      const geo = AppThemeGeometry.forest;
      expect(geo.cardRadius, 14);
      expect(geo.cardBorderWidth, 1.0);
      expect(geo.shadowColor, const Color(0x201E3725));

      expect(ThemeType.forest.animationDuration, const Duration(seconds: 52));
      expect(
        AppTheme.fromType(ThemeType.forest).flagship!.transitionDuration,
        const Duration(milliseconds: 340),
      );
    });
  });

  group('Forest airy sunlit woodland background', () {
    testWidgets('renders smoothly across live viewport resizes, full 52s wrap, static mode, and reduced motion',
        (tester) async {
      final theme = AppTheme.fromType(ThemeType.forest);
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
        await tester.pump(const Duration(seconds: 20));
        await tester.pump(const Duration(seconds: 32)); // crosses full 52s wrap
        expect(tester.takeException(), isNull);
      }

      // Reduced motion & paused mode freeze cleanly.
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: MaterialApp(
            theme: theme.themeData,
            home: Scaffold(
              body: ForestBackground(theme: theme, enableAnimation: false),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 2));
      expect(tester.takeException(), isNull);
    });
  });

  group('ForestProjectCard, AppBar hairline & ForestCanopyTransition', () {
    Project makeProject({int frameCount = 1, bool synced = false}) {
      final now = DateTime.now();
      return Project(
        id: 62,
        name: 'Mossy Clearing',
        width: 32,
        height: 32,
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
        editedAt: now.subtract(const Duration(minutes: 9)),
      );
    }

    testWidgets('renders botanical chips, SYNC pill, hover sprig lift, tap, and Edit menu', (tester) async {
      final theme = AppTheme.fromType(ThemeType.forest);
      var openCount = 0;

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: Strings.localizationsDelegates,
          supportedLocales: Strings.supportedLocales,
          theme: theme.themeData,
          home: Builder(
            builder: (context) => Scaffold(
              appBar: theme.flagship!.appBarWrapper!(context, AppBar(title: const Text('Forest'))),
              body: Center(
                child: SizedBox(
                  width: 240,
                  child: ForestProjectCard(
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

      expect(find.text('Mossy Clearing'), findsOneWidget);
      expect(find.text('32×32'), findsOneWidget);
      expect(find.text('5F'), findsOneWidget);
      expect(find.text('SYNC'), findsOneWidget);

      // Hover triggers subtle lift & botanical border highlight cleanly.
      final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await gesture.addPointer(location: Offset.zero);
      addTearDown(gesture.removePointer);
      await gesture.moveTo(tester.getCenter(find.byType(ForestProjectCard)));
      await tester.pump(const Duration(milliseconds: 220));
      await gesture.moveTo(Offset.zero);
      await tester.pump(const Duration(milliseconds: 220));

      // Direct tap invokes onTapProject once.
      await tester.tap(find.byType(ForestProjectCard));
      await tester.pump();
      expect(openCount, 1);

      // Popup menu Edit invokes onTapProject.
      await tester.tap(find.byType(PopupMenuButton<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Edit'));
      await tester.pumpAndSettle();
      expect(openCount, 2);
      expect(tester.takeException(), isNull);
    });

    testWidgets('ForestCanopyTransition reveals with dappled light and falls back cleanly under reduced motion',
        (tester) async {
      final theme = AppTheme.fromType(ThemeType.forest);
      final controller = AnimationController(
        vsync: const TestVSync(),
        duration: const Duration(milliseconds: 340),
      );
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        MaterialApp(
          theme: theme.themeData,
          home: ForestCanopyTransition(
            animation: controller,
            child: const Center(child: Text('Grove')),
          ),
        ),
      );

      // Mid-reveal: ScaleTransition, SlideTransition & sunlight veil active.
      controller.value = 0.20;
      await tester.pump();
      expect(find.text('Grove'), findsOneWidget);
      expect(
        find.descendant(of: find.byType(ForestCanopyTransition), matching: find.byType(ScaleTransition)),
        findsOneWidget,
      );
      expect(
        find.descendant(of: find.byType(ForestCanopyTransition), matching: find.byType(SlideTransition)),
        findsOneWidget,
      );
      expect(
        find.descendant(of: find.byType(ForestCanopyTransition), matching: find.byType(DecoratedBox)),
        findsOneWidget,
      );

      // Settled at 1.0: dappled sunlight veil disappears completely.
      controller.value = 1.0;
      await tester.pump();
      expect(
        find.descendant(of: find.byType(ForestCanopyTransition), matching: find.byType(DecoratedBox)),
        findsNothing,
      );

      // Reduced motion: pure FadeTransition only.
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: MaterialApp(
            theme: theme.themeData,
            home: ForestCanopyTransition(
              animation: controller,
              child: const Center(child: Text('Still')),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(
        find.descendant(of: find.byType(ForestCanopyTransition), matching: find.byType(FadeTransition)),
        findsOneWidget,
      );
      expect(
        find.descendant(of: find.byType(ForestCanopyTransition), matching: find.byType(ScaleTransition)),
        findsNothing,
      );
      expect(
        find.descendant(of: find.byType(ForestCanopyTransition), matching: find.byType(SlideTransition)),
        findsNothing,
      );
      expect(tester.takeException(), isNull);
    });
  });
}
