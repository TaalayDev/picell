import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:picell/app/routing/transitions/crystaline_shard_transition.dart';
import 'package:picell/app/theme/crystaline.dart';
import 'package:picell/app/theme/flagship/flagship_extensions.dart';
import 'package:picell/app/theme/theme.dart';
import 'package:picell/data/models/animation_frame_model.dart';
import 'package:picell/data/models/project_model.dart';
import 'package:picell/l10n/strings.dart';
import 'package:picell/ui/widgets/animated_background.dart';
import 'package:picell/ui/widgets/project/flagship/crystaline_project_card.dart';

double _contrastRatio(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  return la > lb ? (la + 0.05) / (lb + 0.05) : (lb + 0.05) / (la + 0.05);
}

void main() {
  setUpAll(() => PvTokens.useDesignFonts = false);
  tearDownAll(() => PvTokens.useDesignFonts = true);

  group('Crystalline color system, chips, geometry & timing', () {
    test('meets WCAG AA (>= 4.5:1) across theme tokens, labelLarge, AppBar, badge, and card chips', () {
      final theme = AppTheme.fromType(ThemeType.crystalline);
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

      // Differentiated jewel chips & sync pill meet WCAG AA (>= 4.5:1)
      expect(
        _contrastRatio(CrystalineProjectCard.chipAmethystInk, CrystalineProjectCard.chipAmethystBg),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(CrystalineProjectCard.chipLilacInk, CrystalineProjectCard.chipLilacBg),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(CrystalineProjectCard.chipAquaInk, CrystalineProjectCard.chipAquaBg),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(CrystalineProjectCard.syncPillInk, CrystalineProjectCard.syncPillBg),
        greaterThanOrEqualTo(4.5),
      );
    });

    test('uses refined amethyst geometry, calm 48s loop duration, and 340ms transition', () {
      const geo = AppThemeGeometry.crystaline;
      expect(geo.cardBorderWidth, 1.0);
      expect(geo.shadowColor, const Color(0x38AF7CE8));
      expect(geo.titleLetterSpacing, 0.6);

      expect(ThemeType.crystalline.animationDuration, const Duration(seconds: 48));
      expect(
        AppTheme.fromType(ThemeType.crystalline).flagship!.transitionDuration,
        const Duration(milliseconds: 340),
      );
    });
  });

  group('Crystalline seamless 3D geode background', () {
    testWidgets('renders smoothly across live viewport resizes, full 48s wrap, static mode, and reduced motion',
        (tester) async {
      final theme = AppTheme.fromType(ThemeType.crystalline);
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
        await tester.pump(const Duration(seconds: 18));
        await tester.pump(const Duration(seconds: 30)); // crosses full 48s loop wrap
        expect(tester.takeException(), isNull);
      }

      // Reduced motion & paused mode freeze cleanly.
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: MaterialApp(
            theme: theme.themeData,
            home: Scaffold(
              body: CrystallineBackground(theme: theme, enableAnimation: false),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 2));
      expect(tester.takeException(), isNull);
    });
  });

  group('CrystalineProjectCard, AppBar hairline & CrystalineShardTransition', () {
    Project makeProject({int frameCount = 1, bool synced = false}) {
      final now = DateTime.now();
      return Project(
        id: 55,
        name: 'Amethyst Geode',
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
        editedAt: now.subtract(const Duration(minutes: 12)),
      );
    }

    testWidgets('fires onTapProject exactly once on tap (no double-tap), handles hover, SYNC pill, NF chip & Edit menu',
        (tester) async {
      final theme = AppTheme.fromType(ThemeType.crystalline);
      var openCount = 0;

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: Strings.localizationsDelegates,
          supportedLocales: Strings.supportedLocales,
          theme: theme.themeData,
          home: Builder(
            builder: (context) => Scaffold(
              appBar: theme.flagship!.appBarWrapper!(context, AppBar(title: const Text('Crystalline'))),
              body: Center(
                child: SizedBox(
                  width: 240,
                  child: CrystalineProjectCard(
                    project: makeProject(frameCount: 6, synced: true),
                    onTapProject: (_) => openCount++,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Amethyst Geode'), findsOneWidget);
      expect(find.text('32×32'), findsOneWidget);
      expect(find.text('6F'), findsOneWidget);
      expect(find.text('◈ SYNC'), findsOneWidget);

      // Hover starts rotating prismatic rim + shimmer sweep cleanly.
      final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await gesture.addPointer(location: Offset.zero);
      addTearDown(gesture.removePointer);
      await gesture.moveTo(tester.getCenter(find.byType(CrystalineProjectCard)));
      await tester.pump(const Duration(milliseconds: 300));
      await gesture.moveTo(Offset.zero);
      await tester.pump(const Duration(milliseconds: 250));

      // Direct card tap triggers onTapProject EXACTLY once (regression test for double-tap fix).
      await tester.tap(find.byType(CrystalineProjectCard));
      await tester.pump(const Duration(milliseconds: 200));
      expect(openCount, 1);

      // Popup menu Edit triggers onTapProject.
      await tester.tap(find.byType(PopupMenuButton<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Edit'));
      await tester.pumpAndSettle();
      expect(openCount, 2);
      expect(tester.takeException(), isNull);
    });

    testWidgets('CrystalineShardTransition sweeps prismatic refraction band and falls back under reduced motion',
        (tester) async {
      final theme = AppTheme.fromType(ThemeType.crystalline);
      final controller = AnimationController(
        vsync: const TestVSync(),
        duration: const Duration(milliseconds: 340),
      );
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        MaterialApp(
          theme: theme.themeData,
          home: CrystalineShardTransition(
            animation: controller,
            child: const Center(child: Text('Prism')),
          ),
        ),
      );

      // During first 45%: ScaleTransition + diagonal prismatic sweep DecoratedBox active.
      controller.value = 0.2;
      await tester.pump();
      expect(find.text('Prism'), findsOneWidget);
      expect(
        find.descendant(of: find.byType(CrystalineShardTransition), matching: find.byType(ScaleTransition)),
        findsOneWidget,
      );
      expect(
        find.descendant(of: find.byType(CrystalineShardTransition), matching: find.byType(DecoratedBox)),
        findsOneWidget,
      );

      // Settled at 1.0: sweep overlay disappears completely.
      controller.value = 1.0;
      await tester.pump();
      expect(
        find.descendant(of: find.byType(CrystalineShardTransition), matching: find.byType(DecoratedBox)),
        findsNothing,
      );

      // Reduced motion: pure FadeTransition, no ScaleTransition.
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: MaterialApp(
            theme: theme.themeData,
            home: CrystalineShardTransition(
              animation: controller,
              child: const Center(child: Text('Still')),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(
        find.descendant(of: find.byType(CrystalineShardTransition), matching: find.byType(FadeTransition)),
        findsOneWidget,
      );
      expect(
        find.descendant(of: find.byType(CrystalineShardTransition), matching: find.byType(ScaleTransition)),
        findsNothing,
      );
      expect(tester.takeException(), isNull);
    });
  });
}
