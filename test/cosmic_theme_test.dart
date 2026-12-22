import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:picell/app/routing/transitions/cosmic_warp_transition.dart';
import 'package:picell/app/theme/cosmic.dart';
import 'package:picell/app/theme/flagship/flagship_extensions.dart';
import 'package:picell/app/theme/theme.dart';
import 'package:picell/data/models/animation_frame_model.dart';
import 'package:picell/data/models/project_model.dart';
import 'package:picell/l10n/strings.dart';
import 'package:picell/ui/widgets/animated_background.dart';
import 'package:picell/ui/widgets/project/flagship/cosmic_project_card.dart';

double _contrastRatio(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  return la > lb ? (la + 0.05) / (lb + 0.05) : (lb + 0.05) / (la + 0.05);
}

void main() {
  setUpAll(() => PvTokens.useDesignFonts = false);
  tearDownAll(() => PvTokens.useDesignFonts = true);

  group('Cosmic color system, geometry & timing', () {
    test('meets WCAG AA (>= 4.5:1) across theme tokens, AppBar, badge, and differentiated chips', () {
      final theme = AppTheme.fromType(ThemeType.cosmic);
      final tokens = PvTokens.fromTheme(theme);
      final flagship = theme.flagship!;

      expect(theme.isDark, isTrue);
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
      expect(_contrastRatio(theme.textTheme.labelLarge!.color!, theme.surface), greaterThanOrEqualTo(4.5));
      expect(_contrastRatio(flagship.badgeTextColor, flagship.badgeColor), greaterThanOrEqualTo(4.5));

      final appBarColors = (flagship.appBarGradient! as LinearGradient).colors;
      for (final bg in appBarColors) {
        expect(_contrastRatio(theme.textPrimary, bg), greaterThanOrEqualTo(10.0));
      }

      // Cosmic card chips & sync pill meet WCAG AA (>= 4.5:1)
      expect(
        _contrastRatio(CosmicProjectCard.syncPillInk, CosmicProjectCard.syncPillBg),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(CosmicProjectCard.chipCyanInk, CosmicProjectCard.chipCyanBg),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(CosmicProjectCard.chipVioletInk, CosmicProjectCard.chipVioletBg),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(CosmicProjectCard.chipNovaInk, CosmicProjectCard.chipNovaBg),
        greaterThanOrEqualTo(4.5),
      );
    });

    test('uses dedicated AppThemeGeometry.cosmic, calm 52s loop, and 340ms transition', () {
      const geo = AppThemeGeometry.cosmic;
      expect(geo.cardRadius, 16);
      expect(geo.cardBorderWidth, 1.0);
      expect(geo.shadowColor, const Color(0x3800D9FF));

      expect(ThemeType.cosmic.animationDuration, const Duration(seconds: 52));
      expect(
        AppTheme.fromType(ThemeType.cosmic).flagship!.transitionDuration,
        const Duration(milliseconds: 340),
      );
    });
  });

  group('Cosmic procedural deep-space background', () {
    testWidgets('renders smoothly across live viewport resizes, full 52s wrap, static mode, and reduced motion',
        (tester) async {
      final theme = AppTheme.fromType(ThemeType.cosmic);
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
        // Hits first shooting star window (~0.18 of 52s) and crosses full 52s wrap.
        await tester.pump(const Duration(seconds: 9));
        await tester.pump(const Duration(seconds: 26));
        await tester.pump(const Duration(seconds: 17));
        expect(tester.takeException(), isNull);
      }

      // Reduced motion & paused mode freeze cleanly.
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: MaterialApp(
            theme: theme.themeData,
            home: Scaffold(
              body: CosmicBackground(theme: theme, enableAnimation: false),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 2));
      expect(tester.takeException(), isNull);
    });
  });

  group('CosmicProjectCard, AppBar hairline & CosmicWarpTransition', () {
    Project makeProject({int frameCount = 1, bool synced = false}) {
      final now = DateTime.now();
      return Project(
        id: 77,
        name: 'Nebula Runner',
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
        editedAt: now.subtract(const Duration(minutes: 6)),
      );
    }

    testWidgets('renders unobscured thumbnail, differentiated chips, SYNC pill, hover orbit, tap & Edit menu',
        (tester) async {
      final theme = AppTheme.fromType(ThemeType.cosmic);
      var openCount = 0;

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: Strings.localizationsDelegates,
          supportedLocales: Strings.supportedLocales,
          theme: theme.themeData,
          home: Builder(
            builder: (context) => Scaffold(
              appBar: theme.flagship!.appBarWrapper!(context, AppBar(title: const Text('Cosmic'))),
              body: Center(
                child: SizedBox(
                  width: 240,
                  child: CosmicProjectCard(
                    project: makeProject(frameCount: 7, synced: true),
                    onTapProject: (_) => openCount++,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Nebula Runner'), findsOneWidget);
      expect(find.text('32×32'), findsOneWidget);
      expect(find.text('7F'), findsOneWidget);
      expect(find.text('SYNC'), findsOneWidget);
      // Confirm thumbnail watermark clutter was removed.
      expect(find.text('COSMIC'), findsNothing);

      // Hover starts orbital rim glow cleanly.
      final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await gesture.addPointer(location: Offset.zero);
      addTearDown(gesture.removePointer);
      await gesture.moveTo(tester.getCenter(find.byType(CosmicProjectCard)));
      await tester.pump(const Duration(milliseconds: 250));
      await gesture.moveTo(Offset.zero);
      await tester.pump(const Duration(milliseconds: 250));

      // Direct tap invokes onTapProject once.
      await tester.tap(find.byType(CosmicProjectCard));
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

    testWidgets('CosmicWarpTransition warps with starlight aura and falls back cleanly under reduced motion',
        (tester) async {
      final theme = AppTheme.fromType(ThemeType.cosmic);
      final controller = AnimationController(
        vsync: const TestVSync(),
        duration: const Duration(milliseconds: 340),
      );
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        MaterialApp(
          theme: theme.themeData,
          home: CosmicWarpTransition(
            animation: controller,
            child: const Center(child: Text('Warp')),
          ),
        ),
      );

      // Mid-warp: ScaleTransition, SlideTransition & starlight aura DecoratedBox active.
      controller.value = 0.22;
      await tester.pump();
      expect(find.text('Warp'), findsOneWidget);
      expect(
        find.descendant(of: find.byType(CosmicWarpTransition), matching: find.byType(ScaleTransition)),
        findsOneWidget,
      );
      expect(
        find.descendant(of: find.byType(CosmicWarpTransition), matching: find.byType(SlideTransition)),
        findsOneWidget,
      );
      expect(
        find.descendant(of: find.byType(CosmicWarpTransition), matching: find.byType(DecoratedBox)),
        findsOneWidget,
      );

      // Settled at 1.0: starlight aura overlay disappears completely.
      controller.value = 1.0;
      await tester.pump();
      expect(
        find.descendant(of: find.byType(CosmicWarpTransition), matching: find.byType(DecoratedBox)),
        findsNothing,
      );

      // Reduced motion: pure FadeTransition only.
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: MaterialApp(
            theme: theme.themeData,
            home: CosmicWarpTransition(
              animation: controller,
              child: const Center(child: Text('Calm')),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(
        find.descendant(of: find.byType(CosmicWarpTransition), matching: find.byType(FadeTransition)),
        findsOneWidget,
      );
      expect(
        find.descendant(of: find.byType(CosmicWarpTransition), matching: find.byType(ScaleTransition)),
        findsNothing,
      );
      expect(
        find.descendant(of: find.byType(CosmicWarpTransition), matching: find.byType(SlideTransition)),
        findsNothing,
      );
      expect(tester.takeException(), isNull);
    });
  });
}
