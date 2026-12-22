import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:picell/app/routing/transitions/studio_precision_transition.dart';
import 'package:picell/app/theme/flagship/flagship_extensions.dart';
import 'package:picell/app/theme/studio_dark.dart';
import 'package:picell/app/theme/theme.dart';
import 'package:picell/data/models/animation_frame_model.dart';
import 'package:picell/data/models/project_model.dart';
import 'package:picell/l10n/strings.dart';
import 'package:picell/ui/widgets/animated_background.dart';
import 'package:picell/ui/widgets/project/flagship/studio_dark_project_card.dart';

double _contrastRatio(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  return la > lb ? (la + 0.05) / (lb + 0.05) : (lb + 0.05) / (la + 0.05);
}

void main() {
  setUpAll(() => PvTokens.useDesignFonts = false);
  tearDownAll(() => PvTokens.useDesignFonts = true);

  group('Studio Dark color system, geometry & timing', () {
    test('meets WCAG AA (>= 4.5:1) across theme tokens, surfaces, AppBar, badge, and card pills', () {
      final theme = AppTheme.fromType(ThemeType.studioDark);
      final tokens = PvTokens.fromTheme(theme);
      final flagship = theme.flagship!;

      expect(theme.type, ThemeType.studioDark);
      expect(theme.isDark, isTrue);
      expect(flagship.isFlagship, isTrue);
      expect(ThemeType.studioDark.isLocked, isFalse);
      expect(ThemeType.studioDark.displayName, 'Studio Dark');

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
      expect(_contrastRatio(theme.onAccent, theme.accentColor), greaterThanOrEqualTo(4.5));
      expect(_contrastRatio(theme.textTheme.labelLarge!.color!, theme.surface), greaterThanOrEqualTo(4.5));
      expect(_contrastRatio(flagship.badgeTextColor, flagship.badgeColor), greaterThanOrEqualTo(4.5));

      final appBarColors = (flagship.appBarGradient! as LinearGradient).colors;
      for (final bg in appBarColors) {
        expect(_contrastRatio(theme.textPrimary, bg), greaterThanOrEqualTo(12.0));
      }

      // Studio Dark card pills meet WCAG AA (>= 4.5:1)
      expect(
        _contrastRatio(StudioDarkProjectCard.syncPillInk, StudioDarkProjectCard.syncPillBg),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(StudioDarkProjectCard.framesPillInk, StudioDarkProjectCard.framesPillBg),
        greaterThanOrEqualTo(4.5),
      );
    });

    test('uses signal-blue geometry, calm 40s loop duration, and 240ms transition', () {
      const geo = AppThemeGeometry.studioDark;
      expect(geo.cardBorderWidth, 1.0);
      expect(geo.shadowColor, const Color(0x334C9AFF));

      expect(ThemeType.studioDark.animationDuration, const Duration(seconds: 40));
      expect(
        AppTheme.fromType(ThemeType.studioDark).flagship!.transitionDuration,
        const Duration(milliseconds: 240),
      );
    });
  });

  group('Studio Dark precision drafting background', () {
    testWidgets('renders smoothly across live viewport resizes, full 40s wrap, static mode, and reduced motion',
        (tester) async {
      final theme = AppTheme.fromType(ThemeType.studioDark);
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
        await tester.pump(const Duration(seconds: 15));
        await tester.pump(const Duration(seconds: 25)); // crosses full 40s wrap
        expect(tester.takeException(), isNull);
      }

      // Reduced motion & paused mode freeze cleanly.
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: MaterialApp(
            theme: theme.themeData,
            home: Scaffold(
              body: StudioDarkBackground(theme: theme, enableAnimation: false),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 2));
      expect(tester.takeException(), isNull);
    });
  });

  group('StudioDarkProjectCard, AppBar hairline & StudioPrecisionTransition', () {
    Project makeProject({int frameCount = 1, bool synced = false}) {
      final now = DateTime.now();
      return Project(
        id: 101,
        name: 'Sprite Sheet 01',
        width: 64,
        height: 64,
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
        editedAt: now.subtract(const Duration(minutes: 8)),
      );
    }

    testWidgets('renders offline-safe monospace metadata, SYNC/NF pills, hover reticle lock, tap, and Edit menu',
        (tester) async {
      final theme = AppTheme.fromType(ThemeType.studioDark);
      var openCount = 0;

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: Strings.localizationsDelegates,
          supportedLocales: Strings.supportedLocales,
          theme: theme.themeData,
          home: Builder(
            builder: (context) => Scaffold(
              appBar: theme.flagship!.appBarWrapper!(context, AppBar(title: const Text('Studio'))),
              body: Center(
                child: SizedBox(
                  width: 240,
                  child: StudioDarkProjectCard(
                    project: makeProject(frameCount: 8, synced: true),
                    onTapProject: (_) => openCount++,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Sprite Sheet 01'), findsOneWidget);
      expect(find.text('64×64'), findsOneWidget);
      expect(find.text('8F'), findsOneWidget);
      expect(find.text('SYNC'), findsOneWidget);

      // Hover activates 4-corner reticle lock cleanly.
      final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await gesture.addPointer(location: Offset.zero);
      addTearDown(gesture.removePointer);
      await gesture.moveTo(tester.getCenter(find.byType(StudioDarkProjectCard)));
      await tester.pump(const Duration(milliseconds: 200));
      await gesture.moveTo(Offset.zero);
      await tester.pump(const Duration(milliseconds: 200));

      // Direct tap invokes onTapProject once.
      await tester.tap(find.byType(StudioDarkProjectCard));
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

    testWidgets('StudioPrecisionTransition animates normally and falls back cleanly under reduced motion',
        (tester) async {
      final theme = AppTheme.fromType(ThemeType.studioDark);
      final controller = AnimationController(
        vsync: const TestVSync(),
        duration: const Duration(milliseconds: 240),
      );
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        MaterialApp(
          theme: theme.themeData,
          home: StudioPrecisionTransition(
            animation: controller,
            child: const Center(child: Text('Machined')),
          ),
        ),
      );

      controller.value = 0.4;
      await tester.pump();
      expect(find.text('Machined'), findsOneWidget);
      expect(
        find.descendant(of: find.byType(StudioPrecisionTransition), matching: find.byType(ScaleTransition)),
        findsOneWidget,
      );
      expect(
        find.descendant(of: find.byType(StudioPrecisionTransition), matching: find.byType(SlideTransition)),
        findsOneWidget,
      );

      // Reduced motion falls back to pure FadeTransition.
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: MaterialApp(
            theme: theme.themeData,
            home: StudioPrecisionTransition(
              animation: controller,
              child: const Center(child: Text('Static')),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(
        find.descendant(of: find.byType(StudioPrecisionTransition), matching: find.byType(FadeTransition)),
        findsOneWidget,
      );
      expect(
        find.descendant(of: find.byType(StudioPrecisionTransition), matching: find.byType(ScaleTransition)),
        findsNothing,
      );
      expect(
        find.descendant(of: find.byType(StudioPrecisionTransition), matching: find.byType(SlideTransition)),
        findsNothing,
      );
      expect(tester.takeException(), isNull);
    });
  });
}
