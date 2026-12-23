import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:picell/app/routing/transitions/arctic_aurora_ribbon_transition.dart';
import 'package:picell/app/theme/arctic_aurora.dart';
import 'package:picell/app/theme/flagship/flagship_extensions.dart';
import 'package:picell/app/theme/theme.dart';
import 'package:picell/data/models/animation_frame_model.dart';
import 'package:picell/data/models/project_model.dart';
import 'package:picell/l10n/strings.dart';
import 'package:picell/ui/widgets/animated_background.dart';
import 'package:picell/ui/widgets/project/flagship/arctic_aurora_project_card.dart';
import 'package:picell/ui/widgets/project/project_menu_button.dart';

double _contrastRatio(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  return la > lb ? (la + 0.05) / (lb + 0.05) : (lb + 0.05) / (la + 0.05);
}

void main() {
  setUpAll(() => PvTokens.useDesignFonts = false);
  tearDownAll(() => PvTokens.useDesignFonts = true);

  group('Arctic Aurora color system, geometry & timing', () {
    test('meets WCAG AA/AAA across theme tokens, surfaces, error, AppBar, badge, and Glacier chips', () {
      final theme = AppTheme.fromType(ThemeType.arcticAurora);
      final tokens = PvTokens.fromTheme(theme);
      final flagship = theme.flagship!;

      expect(ThemeType.arcticAurora.isDark, isFalse);
      expect(theme.isDark, isFalse);
      expect(ThemeType.arcticAurora.isLocked, isFalse);
      expect(_contrastRatio(theme.textPrimary, theme.background), greaterThanOrEqualTo(4.5));
      expect(_contrastRatio(theme.textPrimary, theme.surface), greaterThanOrEqualTo(4.5));
      expect(_contrastRatio(theme.textPrimary, theme.surfaceVariant), greaterThanOrEqualTo(4.5));
      expect(_contrastRatio(theme.textSecondary, theme.surface), greaterThanOrEqualTo(4.5));
      expect(_contrastRatio(theme.textSecondary, theme.surfaceVariant), greaterThanOrEqualTo(4.5));
      expect(_contrastRatio(tokens.textMuted, tokens.surface), greaterThanOrEqualTo(4.5));
      expect(_contrastRatio(tokens.textMuted, tokens.surfaceHigh), greaterThanOrEqualTo(4.5));

      expect(_contrastRatio(theme.primaryColor, theme.surface), greaterThanOrEqualTo(4.5));
      expect(_contrastRatio(theme.primaryColor, theme.surfaceVariant), greaterThanOrEqualTo(4.5));
      expect(_contrastRatio(theme.onPrimary, theme.primaryColor), greaterThanOrEqualTo(4.5));
      expect(_contrastRatio(theme.accentColor, theme.surface), greaterThanOrEqualTo(4.5));
      expect(_contrastRatio(theme.accentColor, theme.surfaceVariant), greaterThanOrEqualTo(4.5));
      expect(_contrastRatio(theme.onAccent, theme.accentColor), greaterThanOrEqualTo(4.5));
      expect(_contrastRatio(theme.error, theme.surface), greaterThanOrEqualTo(4.5));
      expect(_contrastRatio(theme.error, theme.surfaceVariant), greaterThanOrEqualTo(4.5));
      expect(_contrastRatio(theme.textTheme.labelLarge!.color!, theme.surface), greaterThanOrEqualTo(4.5));
      expect(_contrastRatio(flagship.badgeTextColor, flagship.badgeColor), greaterThanOrEqualTo(4.5));

      final appBarColors = (flagship.appBarGradient! as LinearGradient).colors;
      for (final bg in appBarColors) {
        expect(_contrastRatio(theme.textPrimary, bg), greaterThanOrEqualTo(12.0));
      }

      // Arctic Aurora card chips & sync pill meet WCAG AAA (>= 7.0:1)
      expect(
        _contrastRatio(ArcticAuroraProjectCard.syncPillInk, ArcticAuroraProjectCard.syncPillBg),
        greaterThanOrEqualTo(7.0),
      );
      expect(
        _contrastRatio(ArcticAuroraProjectCard.chipAuroraInk, ArcticAuroraProjectCard.chipAuroraBg),
        greaterThanOrEqualTo(7.0),
      );
      expect(
        _contrastRatio(ArcticAuroraProjectCard.chipGlacierInk, ArcticAuroraProjectCard.chipGlacierBg),
        greaterThanOrEqualTo(7.0),
      );
      expect(
        _contrastRatio(ArcticAuroraProjectCard.chipFjordInk, ArcticAuroraProjectCard.chipFjordBg),
        greaterThanOrEqualTo(7.0),
      );
    });

    test('uses dedicated AppThemeGeometry.arcticAurora, calm 76s loop, and 380ms transition', () {
      const geo = AppThemeGeometry.arcticAurora;
      expect(geo.cardRadius, 14);
      expect(geo.cardBorderWidth, 1.15);
      expect(geo.shadowColor, const Color(0x26066E59));

      expect(ThemeType.arcticAurora.animationDuration, const Duration(seconds: 76));
      expect(
        AppTheme.fromType(ThemeType.arcticAurora).flagship!.transitionDuration,
        const Duration(milliseconds: 380),
      );
    });
  });

  group('Arctic Aurora stateless zero-blur polar fjord background', () {
    testWidgets('renders smoothly across live viewport resizes, full 76s wrap, static mode, and reduced motion',
        (tester) async {
      final theme = AppTheme.fromType(ThemeType.arcticAurora);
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
        await tester.pump(const Duration(seconds: 36));
        await tester.pump(const Duration(seconds: 40)); // crosses full 76s wrap
        expect(tester.takeException(), isNull);
      }

      // Reduced motion & paused mode freeze cleanly.
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: MaterialApp(
            theme: theme.themeData,
            home: Scaffold(
              body: ArcticAuroraBackground(theme: theme, enableAnimation: false),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 2));
      expect(tester.takeException(), isNull);
    });
  });

  group('ArcticAuroraProjectCard, AppBar hairline & ArcticAuroraRibbonTransition', () {
    Project makeProject({int frameCount = 1, bool synced = false}) {
      final now = DateTime.now();
      return Project(
        id: 1870,
        name: 'Borealis Fjord',
        width: 32,
        height: 48,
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
        editedAt: now.subtract(const Duration(minutes: 10)),
      );
    }

    testWidgets('renders glacier card, chips, SYNC pill, hover aurora prism, tap, Edit & Duplicate menus',
        (tester) async {
      final theme = AppTheme.fromType(ThemeType.arcticAurora);
      var openCount = 0;
      var duplicateCount = 0;

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: Strings.localizationsDelegates,
          supportedLocales: Strings.supportedLocales,
          theme: theme.themeData,
          home: Builder(
            builder: (context) => Scaffold(
              appBar: theme.flagship!.appBarWrapper!(context, AppBar(title: const Text('Arctic Aurora'))),
              body: ProjectDuplicateScope(
                onDuplicate: (_) => duplicateCount++,
                child: Center(
                  child: SizedBox(
                    width: 240,
                    child: ArcticAuroraProjectCard(
                      project: makeProject(frameCount: 6, synced: true),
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

      expect(find.text('Borealis Fjord'), findsOneWidget);
      expect(find.text('32×48'), findsOneWidget);
      expect(find.text('6F'), findsOneWidget);
      expect(find.text('✦ SYNC'), findsOneWidget);

      // Hover shimmers aurora ribbon & glacier prism cleanly.
      final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await gesture.addPointer(location: Offset.zero);
      addTearDown(gesture.removePointer);
      await gesture.moveTo(tester.getCenter(find.byType(ArcticAuroraProjectCard)));
      await tester.pump(const Duration(milliseconds: 300));
      await gesture.moveTo(Offset.zero);
      await tester.pump(const Duration(milliseconds: 200));

      // Direct tap invokes onTapProject once.
      await tester.tap(find.byType(ArcticAuroraProjectCard));
      await tester.pump();
      expect(openCount, 1);

      // Popup menu Edit invokes onTapProject.
      await tester.tap(find.byType(PopupMenuButton<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Edit'));
      await tester.pumpAndSettle();
      expect(openCount, 2);

      // Popup menu Duplicate invokes ProjectDuplicateScope.
      await tester.tap(find.byType(PopupMenuButton<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Duplicate'));
      await tester.pumpAndSettle();
      expect(duplicateCount, 1);
      expect(tester.takeException(), isNull);
    });

    testWidgets('ArcticAuroraRibbonTransition sweeps aurora wash and falls back cleanly under reduced motion',
        (tester) async {
      final theme = AppTheme.fromType(ThemeType.arcticAurora);
      final controller = AnimationController(
        vsync: const TestVSync(),
        duration: const Duration(milliseconds: 380),
      );
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        MaterialApp(
          theme: theme.themeData,
          home: ArcticAuroraRibbonTransition(
            animation: controller,
            child: const Center(child: Text('Fjord')),
          ),
        ),
      );

      // Mid-ribbon: ScaleTransition + aurora DecoratedBox active.
      controller.value = 0.2;
      await tester.pump();
      expect(find.text('Fjord'), findsOneWidget);
      expect(
        find.descendant(of: find.byType(ArcticAuroraRibbonTransition), matching: find.byType(ScaleTransition)),
        findsOneWidget,
      );
      expect(
        find.descendant(of: find.byType(ArcticAuroraRibbonTransition), matching: find.byType(DecoratedBox)),
        findsOneWidget,
      );

      // Settled at 1.0: ribbon overlay disappears completely.
      controller.value = 1.0;
      await tester.pump();
      expect(
        find.descendant(of: find.byType(ArcticAuroraRibbonTransition), matching: find.byType(DecoratedBox)),
        findsNothing,
      );

      // Reduced motion: pure FadeTransition only.
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: MaterialApp(
            theme: theme.themeData,
            home: ArcticAuroraRibbonTransition(
              animation: controller,
              child: const Center(child: Text('Calm')),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(
        find.descendant(of: find.byType(ArcticAuroraRibbonTransition), matching: find.byType(FadeTransition)),
        findsOneWidget,
      );
      expect(
        find.descendant(of: find.byType(ArcticAuroraRibbonTransition), matching: find.byType(ScaleTransition)),
        findsNothing,
      );
      expect(tester.takeException(), isNull);
    });
  });
}
