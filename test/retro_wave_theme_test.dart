import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:picell/app/routing/transitions/retro_wave_transition.dart';
import 'package:picell/app/theme/flagship/flagship_extensions.dart';
import 'package:picell/app/theme/retro_wave.dart';
import 'package:picell/app/theme/theme.dart';
import 'package:picell/data/models/animation_frame_model.dart';
import 'package:picell/data/models/project_model.dart';
import 'package:picell/l10n/strings.dart';
import 'package:picell/ui/widgets/animated_background.dart';
import 'package:picell/ui/widgets/project/flagship/retro_wave_project_card.dart';

double _contrastRatio(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  return la > lb ? (la + 0.05) / (lb + 0.05) : (lb + 0.05) / (la + 0.05);
}

void main() {
  setUpAll(() => PvTokens.useDesignFonts = false);
  tearDownAll(() => PvTokens.useDesignFonts = true);

  group('Retro Wave color system & accessibility', () {
    test('maintains ascending tonal elevation ladder (background < surface < surfaceVariant)', () {
      final theme = AppTheme.fromType(ThemeType.retroWave);
      expect(theme.isDark, isTrue);
      expect(theme.background.computeLuminance(), lessThan(theme.surface.computeLuminance()));
      expect(theme.surface.computeLuminance(), lessThan(theme.surfaceVariant.computeLuminance()));
    });

    test('meets WCAG AA (>= 4.5:1) contrast for primary, secondary, muted, and button ink colors', () {
      final theme = AppTheme.fromType(ThemeType.retroWave);
      final tokens = PvTokens.fromTheme(theme);

      expect(_contrastRatio(theme.textPrimary, theme.background), greaterThanOrEqualTo(4.5));
      expect(_contrastRatio(theme.textPrimary, theme.surface), greaterThanOrEqualTo(4.5));
      expect(_contrastRatio(theme.textPrimary, theme.surfaceVariant), greaterThanOrEqualTo(4.5));

      expect(_contrastRatio(theme.textSecondary, theme.surface), greaterThanOrEqualTo(4.5));
      expect(_contrastRatio(theme.textSecondary, theme.surfaceVariant), greaterThanOrEqualTo(4.5));

      expect(_contrastRatio(tokens.textMuted, tokens.surface), greaterThanOrEqualTo(4.5));
      expect(_contrastRatio(tokens.textMuted, tokens.surfaceHigh), greaterThanOrEqualTo(4.5));

      expect(_contrastRatio(theme.onPrimary, theme.primaryColor), greaterThanOrEqualTo(4.5));
      expect(_contrastRatio(theme.onAccent, theme.accentColor), greaterThanOrEqualTo(4.5));
      expect(tokens.onPrimary, theme.onPrimary);
    });

    test('flagship config exposes synthwave chrome, glow, and AppBar wrapper', () {
      final theme = AppTheme.fromType(ThemeType.retroWave);
      final flagship = theme.flagship;

      expect(flagship, isNotNull);
      expect(flagship!.isFlagship, isTrue);
      expect(flagship.enableIconGlow, isTrue);
      expect(flagship.cardBuilder, isNotNull);
      expect(flagship.transitionBuilder, isNotNull);
      expect(flagship.appBarWrapper, isNotNull);
    });
  });

  group('Retro Wave animated background', () {
    testWidgets('renders smoothly across desktop, mobile, and compact sizes with and without motion', (tester) async {
      final theme = AppTheme.fromType(ThemeType.retroWave);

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
        await tester.pump(const Duration(seconds: 3));
        await tester.pump(const Duration(seconds: 7));
        expect(tester.takeException(), isNull);
      }

      // Verify static & reduced-motion modes render without error.
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: MaterialApp(
            theme: theme.themeData,
            home: Scaffold(
              body: RetroWaveBackground(theme: theme, enableAnimation: false),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
    });
  });

  group('RetroWaveProjectCard, AppBar wrapper & Transition', () {
    Project makeProject({int frameCount = 1, bool synced = false}) {
      final now = DateTime.now();
      return Project(
        id: 42,
        name: 'Synth Runner',
        width: 32,
        height: 32,
        frames: [
          for (var i = 0; i < frameCount; i++)
            AnimationFrame(id: i + 1, stateId: 1, name: 'Frame ${i + 1}', duration: 100, layers: const []),
        ],
        isCloudSynced: synced,
        createdAt: now,
        editedAt: now.subtract(const Duration(minutes: 15)),
      );
    }

    testWidgets('renders metadata, animation frame badge, sync pill, and hover sweep cleanly', (tester) async {
      final theme = AppTheme.fromType(ThemeType.retroWave);
      var tapped = false;

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: Strings.localizationsDelegates,
          supportedLocales: Strings.supportedLocales,
          theme: theme.themeData,
          home: Scaffold(
            appBar: theme.flagship!.appBarWrapper!(
              tester.element(find.byType(View)),
              AppBar(title: const Text('Studio')),
            ),
            body: Center(
              child: SizedBox(
                width: 240,
                child: RetroWaveProjectCard(
                  project: makeProject(frameCount: 6, synced: true),
                  onTapProject: (_) => tapped = true,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('SYNTH RUNNER'), findsOneWidget);
      expect(find.text('32×32'), findsOneWidget);
      expect(find.text('6F'), findsOneWidget);
      expect(find.text('SYNC'), findsOneWidget);

      // Hover enter/exit exercises the neon border sweep controller cleanly.
      final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await gesture.addPointer(location: Offset.zero);
      addTearDown(gesture.removePointer);
      await gesture.moveTo(tester.getCenter(find.byType(RetroWaveProjectCard)));
      await tester.pump(const Duration(milliseconds: 250));
      await gesture.moveTo(Offset.zero);
      await tester.pump(const Duration(milliseconds: 250));

      await tester.tap(find.byType(RetroWaveProjectCard));
      await tester.pump();
      expect(tapped, isTrue);
      expect(tester.takeException(), isNull);
    });

    testWidgets('RetroWaveTransition animates normally and falls back cleanly under reduced motion', (tester) async {
      final theme = AppTheme.fromType(ThemeType.retroWave);
      final controller = AnimationController(vsync: const TestVSync(), duration: const Duration(milliseconds: 300));
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        MaterialApp(
          theme: theme.themeData,
          home: RetroWaveTransition(
            animation: controller,
            child: const Scaffold(body: Center(child: Text('Destination'))),
          ),
        ),
      );
      controller.value = 0.4;
      await tester.pump();
      expect(find.text('Destination'), findsOneWidget);
      expect(
        find.descendant(of: find.byType(RetroWaveTransition), matching: find.byType(SlideTransition)),
        findsOneWidget,
      );

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: MaterialApp(
            theme: theme.themeData,
            home: RetroWaveTransition(
              animation: controller,
              child: const Scaffold(body: Center(child: Text('Reduced'))),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(
        find.descendant(of: find.byType(RetroWaveTransition), matching: find.byType(FadeTransition)),
        findsOneWidget,
      );
      expect(
        find.descendant(of: find.byType(RetroWaveTransition), matching: find.byType(SlideTransition)),
        findsNothing,
      );
      expect(tester.takeException(), isNull);
    });
  });
}
