import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:picell/app/routing/transitions/origami_fold_transition.dart';
import 'package:picell/app/theme/flagship/flagship_extensions.dart';
import 'package:picell/app/theme/origami.dart';
import 'package:picell/app/theme/theme.dart';
import 'package:picell/data/models/animation_frame_model.dart';
import 'package:picell/data/models/project_model.dart';
import 'package:picell/l10n/strings.dart';
import 'package:picell/ui/widgets/animated_background.dart';
import 'package:picell/ui/widgets/project/flagship/origami_project_card.dart';

double _contrastRatio(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  return la > lb ? (la + 0.05) / (lb + 0.05) : (lb + 0.05) / (la + 0.05);
}

void main() {
  setUpAll(() => PvTokens.useDesignFonts = false);
  tearDownAll(() => PvTokens.useDesignFonts = true);

  group('Origami color system, architectural paper geometry & timing', () {
    test('meets WCAG AA (>= 4.5:1) across theme tokens, AppBar gradient, and badge', () {
      final theme = AppTheme.fromType(ThemeType.origami);
      final tokens = PvTokens.fromTheme(theme);
      final flagship = theme.flagship!;

      expect(theme.isDark, isFalse);
      expect(_contrastRatio(theme.textPrimary, theme.background), greaterThanOrEqualTo(4.5));
      expect(_contrastRatio(theme.textPrimary, theme.surface), greaterThanOrEqualTo(4.5));
      expect(_contrastRatio(theme.textPrimary, theme.surfaceVariant), greaterThanOrEqualTo(4.5));
      expect(_contrastRatio(theme.textSecondary, theme.surface), greaterThanOrEqualTo(4.5));
      expect(_contrastRatio(theme.textSecondary, theme.background), greaterThanOrEqualTo(4.5));
      expect(_contrastRatio(tokens.textMuted, tokens.surface), greaterThanOrEqualTo(4.5));
      expect(_contrastRatio(tokens.textMuted, tokens.surfaceHigh), greaterThanOrEqualTo(4.5));

      expect(_contrastRatio(theme.primaryColor, theme.surface), greaterThanOrEqualTo(4.5));
      expect(_contrastRatio(theme.onPrimary, theme.primaryColor), greaterThanOrEqualTo(4.5));
      expect(_contrastRatio(theme.accentColor, theme.surface), greaterThanOrEqualTo(4.5));
      expect(_contrastRatio(theme.onAccent, theme.accentColor), greaterThanOrEqualTo(4.5));
      expect(_contrastRatio(flagship.badgeTextColor, flagship.badgeColor), greaterThanOrEqualTo(4.5));

      final appBarColors = (flagship.appBarGradient! as LinearGradient).colors;
      for (final bg in appBarColors) {
        expect(_contrastRatio(theme.textPrimary, bg), greaterThanOrEqualTo(10.0));
      }
    });

    test('uses crisp paper hairline geometry and explicit 56s animation duration', () {
      const geo = AppThemeGeometry.origami;
      expect(geo.cardBorderWidth, greaterThan(0));
      expect(geo.cardRadius, 2);
      expect(geo.buttonRadius, 3);
      expect(geo.dialogRadius, 4);
      expect(geo.bottomSheetRadius, 8);
      expect(geo.shadowColor, isNotNull);

      expect(ThemeType.origami.animationDuration, const Duration(seconds: 56));
      expect(
        AppTheme.fromType(ThemeType.origami).flagship!.transitionDuration,
        const Duration(milliseconds: 360),
      );
    });
  });

  group('Origami deterministic studio background', () {
    testWidgets('renders smoothly across live viewport resizes, static mode, and reduced motion', (tester) async {
      final theme = AppTheme.fromType(ThemeType.origami);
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
        await tester.pump(const Duration(seconds: 36)); // crosses full 56s wrap
        expect(tester.takeException(), isNull);
      }

      // Reduced motion & paused mode freeze cleanly.
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: MaterialApp(
            theme: theme.themeData,
            home: Scaffold(
              body: OrigamiBackground(theme: theme, enableAnimation: false),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 2));
      expect(tester.takeException(), isNull);
    });
  });

  group('OrigamiProjectCard, AppBar hairline & OrigamiFoldTransition', () {
    Project makeProject({int frameCount = 1, bool synced = false}) {
      final now = DateTime.now();
      return Project(
        id: 73,
        name: 'Paper Crane',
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
        editedAt: now.subtract(const Duration(minutes: 15)),
      );
    }

    testWidgets('renders dog-ear hover peel, SYNC tab, NF badge, tap, and Edit menu', (tester) async {
      final theme = AppTheme.fromType(ThemeType.origami);
      var openCount = 0;

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: Strings.localizationsDelegates,
          supportedLocales: Strings.supportedLocales,
          theme: theme.themeData,
          home: Builder(
            builder: (context) => Scaffold(
              appBar: theme.flagship!.appBarWrapper!(context, AppBar(title: const Text('Origami'))),
              body: Center(
                child: SizedBox(
                  width: 240,
                  child: OrigamiProjectCard(
                    project: makeProject(frameCount: 4, synced: true),
                    onTapProject: (_) => openCount++,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Paper Crane'), findsOneWidget);
      expect(find.text('32×32'), findsOneWidget);
      expect(find.text('4F'), findsOneWidget);
      expect(find.text('SYNC'), findsOneWidget);

      // Hover triggers dog-ear corner peel & border highlight cleanly.
      final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await gesture.addPointer(location: Offset.zero);
      addTearDown(gesture.removePointer);
      await gesture.moveTo(tester.getCenter(find.byType(OrigamiProjectCard)));
      await tester.pump(const Duration(milliseconds: 250));
      await gesture.moveTo(Offset.zero);
      await tester.pump(const Duration(milliseconds: 250));

      // Popup menu Edit triggers onTapProject.
      await tester.tap(find.byType(PopupMenuButton<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Edit'));
      await tester.pumpAndSettle();
      expect(openCount, 1);

      // Direct card tap triggers onTapProject.
      await tester.tap(find.byType(OrigamiProjectCard));
      await tester.pump();
      expect(openCount, 2);
      expect(tester.takeException(), isNull);
    });

    testWidgets('OrigamiFoldTransition unfolds with Transform and falls back to FadeTransition under reduced motion',
        (tester) async {
      final theme = AppTheme.fromType(ThemeType.origami);
      final controller = AnimationController(
        vsync: const TestVSync(),
        duration: const Duration(milliseconds: 360),
      );
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        MaterialApp(
          theme: theme.themeData,
          home: OrigamiFoldTransition(
            animation: controller,
            child: const Center(child: Text('Folio')),
          ),
        ),
      );

      // Mid-transition: Transform + dynamic spine shadow DecoratedBox active.
      controller.value = 0.35;
      await tester.pump();
      expect(find.text('Folio'), findsOneWidget);
      expect(
        find.descendant(of: find.byType(OrigamiFoldTransition), matching: find.byType(Transform)),
        findsOneWidget,
      );
      expect(
        find.descendant(of: find.byType(OrigamiFoldTransition), matching: find.byType(DecoratedBox)),
        findsOneWidget,
      );

      // Settled at 1.0: spine shadow overlay disappears completely.
      controller.value = 1.0;
      await tester.pump();
      expect(
        find.descendant(of: find.byType(OrigamiFoldTransition), matching: find.byType(DecoratedBox)),
        findsNothing,
      );

      // Reduced motion: pure FadeTransition, no 3D fold Transform.
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: MaterialApp(
            theme: theme.themeData,
            home: OrigamiFoldTransition(
              animation: controller,
              child: const Center(child: Text('Calm')),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(
        find.descendant(of: find.byType(OrigamiFoldTransition), matching: find.byType(FadeTransition)),
        findsOneWidget,
      );
      expect(
        find.descendant(of: find.byType(OrigamiFoldTransition), matching: find.byType(Transform)),
        findsNothing,
      );
      expect(tester.takeException(), isNull);
    });
  });
}
