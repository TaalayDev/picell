import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:picell/app/routing/transitions/cherry_petal_transition.dart';
import 'package:picell/app/theme/cherry_blossom.dart';
import 'package:picell/app/theme/flagship/flagship_extensions.dart';
import 'package:picell/app/theme/theme.dart';
import 'package:picell/data/models/animation_frame_model.dart';
import 'package:picell/data/models/project_model.dart';
import 'package:picell/l10n/strings.dart';
import 'package:picell/ui/widgets/animated_background.dart';
import 'package:picell/ui/widgets/project/flagship/cherry_blossom_project_card.dart';

double _contrastRatio(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  return la > lb ? (la + 0.05) / (lb + 0.05) : (lb + 0.05) / (la + 0.05);
}

void main() {
  setUpAll(() => PvTokens.useDesignFonts = false);
  tearDownAll(() => PvTokens.useDesignFonts = true);

  group('Cherry Blossom color system & accessibility', () {
    test('maintains warm washi light surface hierarchy (surface brightest, distinct background & well)', () {
      final theme = AppTheme.fromType(ThemeType.cherryBlossom);
      expect(theme.isDark, isFalse);
      expect(theme.surface.computeLuminance(), greaterThan(theme.background.computeLuminance()));
      expect(theme.background.computeLuminance(), greaterThan(theme.surfaceVariant.computeLuminance()));
    });

    test('meets WCAG AA (>= 4.5:1) contrast for text, primary, accent, buttons, and flagship badge', () {
      final theme = AppTheme.fromType(ThemeType.cherryBlossom);
      final tokens = PvTokens.fromTheme(theme);
      final flagship = theme.flagship!;

      expect(_contrastRatio(theme.textPrimary, theme.background), greaterThanOrEqualTo(4.5));
      expect(_contrastRatio(theme.textPrimary, theme.surface), greaterThanOrEqualTo(4.5));
      expect(_contrastRatio(theme.textPrimary, theme.surfaceVariant), greaterThanOrEqualTo(4.5));

      expect(_contrastRatio(theme.textSecondary, theme.surface), greaterThanOrEqualTo(4.5));
      expect(_contrastRatio(theme.textSecondary, theme.surfaceVariant), greaterThanOrEqualTo(4.5));

      expect(_contrastRatio(tokens.textMuted, tokens.surface), greaterThanOrEqualTo(4.5));
      expect(_contrastRatio(tokens.textMuted, tokens.surfaceHigh), greaterThanOrEqualTo(4.5));

      // Interactive primary & accent must be legible on white surfaces AND with button ink.
      expect(_contrastRatio(theme.primaryColor, theme.surface), greaterThanOrEqualTo(4.5));
      expect(_contrastRatio(theme.onPrimary, theme.primaryColor), greaterThanOrEqualTo(4.5));
      expect(_contrastRatio(theme.accentColor, theme.surface), greaterThanOrEqualTo(4.5));
      expect(_contrastRatio(theme.onAccent, theme.accentColor), greaterThanOrEqualTo(4.5));
      expect(tokens.onPrimary, theme.onPrimary);

      // Flagship badge contrast.
      expect(_contrastRatio(flagship.badgeTextColor, flagship.badgeColor), greaterThanOrEqualTo(4.5));
    });

    test('flagship config exposes sakura chrome, cardBuilder, transitionBuilder, and AppBar wrapper', () {
      final theme = AppTheme.fromType(ThemeType.cherryBlossom);
      final flagship = theme.flagship;

      expect(flagship, isNotNull);
      expect(flagship!.isFlagship, isTrue);
      expect(flagship.cardBuilder, isNotNull);
      expect(flagship.transitionBuilder, isNotNull);
      expect(flagship.appBarWrapper, isNotNull);
      expect(flagship.badgeLabel, '桜 SAKURA');
    });
  });

  group('Cherry Blossom animated background', () {
    testWidgets('renders smoothly across desktop, mobile, and compact sizes with and without motion', (tester) async {
      final theme = AppTheme.fromType(ThemeType.cherryBlossom);

      for (final size in const [Size(1440, 900), Size(390, 844), Size(120, 80)]) {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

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
        await tester.pump(const Duration(seconds: 5));
        await tester.pump(const Duration(seconds: 12));
        expect(tester.takeException(), isNull);
      }

      // Verify static & reduced-motion modes render without error.
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: MaterialApp(
            theme: theme.themeData,
            home: Scaffold(
              body: CherryBlossomBackground(theme: theme, enableAnimation: false),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
    });
  });

  group('CherryBlossomProjectCard, AppBar wrapper & Transition', () {
    Project makeProject({int frameCount = 1, bool synced = false}) {
      final now = DateTime.now();
      return Project(
        id: 77,
        name: 'Kyoto Shrine',
        width: 48,
        height: 48,
        frames: [
          for (var i = 0; i < frameCount; i++)
            AnimationFrame(id: i + 1, stateId: 1, name: 'Frame ${i + 1}', duration: 100, layers: const []),
        ],
        isCloudSynced: synced,
        createdAt: now,
        editedAt: now.subtract(const Duration(hours: 2)),
      );
    }

    testWidgets('renders metadata, animation frame badge, sync pill, hover flutter, and Edit menu action',
        (tester) async {
      final theme = AppTheme.fromType(ThemeType.cherryBlossom);
      var tapCount = 0;

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: Strings.localizationsDelegates,
          supportedLocales: Strings.supportedLocales,
          theme: theme.themeData,
          home: Scaffold(
            appBar: theme.flagship!.appBarWrapper!(
              tester.element(find.byType(View)),
              AppBar(title: const Text('Sakura Studio')),
            ),
            body: Center(
              child: SizedBox(
                width: 240,
                child: CherryBlossomProjectCard(
                  project: makeProject(frameCount: 8, synced: true),
                  onTapProject: (_) => tapCount++,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Kyoto Shrine'), findsOneWidget);
      expect(find.text('48×48'), findsOneWidget);
      expect(find.text('8F'), findsOneWidget);
      expect(find.text('SYNC'), findsOneWidget);

      // Hover enter/exit exercises lift + notched petal flutter cleanly.
      final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await gesture.addPointer(location: Offset.zero);
      addTearDown(gesture.removePointer);
      await gesture.moveTo(tester.getCenter(find.byType(CherryBlossomProjectCard)));
      await tester.pump(const Duration(milliseconds: 300));
      await gesture.moveTo(Offset.zero);
      await tester.pump(const Duration(milliseconds: 300));

      // Verify the popup menu's "Edit" item invokes onTapProject (regression check).
      await tester.tap(find.byType(PopupMenuButton<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Edit'));
      await tester.pumpAndSettle();
      expect(tapCount, 1);

      await tester.tap(find.byType(CherryBlossomProjectCard));
      await tester.pump();
      expect(tapCount, 2);
      expect(tester.takeException(), isNull);
    });

    testWidgets('CherryPetalTransition animates normally and falls back cleanly under reduced motion', (tester) async {
      final theme = AppTheme.fromType(ThemeType.cherryBlossom);
      final controller = AnimationController(vsync: const TestVSync(), duration: const Duration(milliseconds: 360));
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        MaterialApp(
          theme: theme.themeData,
          home: CherryPetalTransition(
            animation: controller,
            child: const Center(child: Text('Blossom')),
          ),
        ),
      );
      controller.value = 0.35;
      await tester.pump();
      expect(find.text('Blossom'), findsOneWidget);
      expect(
        find.descendant(of: find.byType(CherryPetalTransition), matching: find.byType(ScaleTransition)),
        findsOneWidget,
      );

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: MaterialApp(
            theme: theme.themeData,
            home: CherryPetalTransition(
              animation: controller,
              child: const Center(child: Text('Reduced')),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(
        find.descendant(of: find.byType(CherryPetalTransition), matching: find.byType(FadeTransition)),
        findsOneWidget,
      );
      expect(
        find.descendant(of: find.byType(CherryPetalTransition), matching: find.byType(ScaleTransition)),
        findsNothing,
      );
      expect(tester.takeException(), isNull);
    });
  });
}
