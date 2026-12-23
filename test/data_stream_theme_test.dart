import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:picell/app/routing/transitions/data_stream_pulse_transition.dart';
import 'package:picell/app/theme/data_stream.dart';
import 'package:picell/app/theme/flagship/flagship_extensions.dart';
import 'package:picell/app/theme/theme.dart';
import 'package:picell/data/models/animation_frame_model.dart';
import 'package:picell/data/models/project_model.dart';
import 'package:picell/l10n/strings.dart';
import 'package:picell/ui/widgets/animated_background.dart';
import 'package:picell/ui/widgets/project/flagship/data_stream_project_card.dart';
import 'package:picell/ui/widgets/project/project_menu_button.dart';

double _contrastRatio(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  return la > lb ? (la + 0.05) / (lb + 0.05) : (lb + 0.05) / (la + 0.05);
}

void main() {
  setUpAll(() => PvTokens.useDesignFonts = false);
  tearDownAll(() => PvTokens.useDesignFonts = true);

  group('Data Stream color system, geometry & timing', () {
    test('aligns ThemeType.dataStream.isDark and meets WCAG AA/AAA across theme tokens, error, AppBar, badge, and Telemetry chips',
        () {
      final theme = AppTheme.fromType(ThemeType.dataStream);
      final tokens = PvTokens.fromTheme(theme);
      final flagship = theme.flagship!;

      expect(ThemeType.dataStream.isDark, isTrue);
      expect(theme.isDark, isTrue);
      expect(ThemeType.dataStream.isLocked, isFalse);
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

      // Data Stream card chips & sync pill meet WCAG AAA (>= 7.0:1)
      expect(
        _contrastRatio(DataStreamProjectCard.syncPillInk, DataStreamProjectCard.syncPillBg),
        greaterThanOrEqualTo(7.0),
      );
      expect(
        _contrastRatio(DataStreamProjectCard.chipMatrixInk, DataStreamProjectCard.chipMatrixBg),
        greaterThanOrEqualTo(7.0),
      );
      expect(
        _contrastRatio(DataStreamProjectCard.chipConsoleInk, DataStreamProjectCard.chipConsoleBg),
        greaterThanOrEqualTo(7.0),
      );
      expect(
        _contrastRatio(DataStreamProjectCard.chipTelemetryInk, DataStreamProjectCard.chipTelemetryBg),
        greaterThanOrEqualTo(7.0),
      );
    });

    test('uses dedicated AppThemeGeometry.dataStream, calm 76s loop, and 380ms transition', () {
      const geo = AppThemeGeometry.dataStream;
      expect(geo.cardRadius, 8);
      expect(geo.cardBorderWidth, 1.2);
      expect(geo.shadowColor, const Color(0x341FF592));

      expect(ThemeType.dataStream.animationDuration, const Duration(seconds: 76));
      expect(
        AppTheme.fromType(ThemeType.dataStream).flagship!.transitionDuration,
        const Duration(milliseconds: 380),
      );
    });
  });

  group('Data Stream stateless zero-blur fiber-optic telemetry background', () {
    testWidgets('renders smoothly across live viewport resizes, full 76s wrap, static mode, and reduced motion',
        (tester) async {
      final theme = AppTheme.fromType(ThemeType.dataStream);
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
              body: DataStreamBackground(theme: theme, enableAnimation: false),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 2));
      expect(tester.takeException(), isNull);
    });
  });

  group('DataStreamProjectCard, AppBar hairline & DataStreamPulseTransition', () {
    Project makeProject({int frameCount = 1, bool synced = false}) {
      final now = DateTime.now();
      return Project(
        id: 2048,
        name: 'Signal Bus',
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

    testWidgets('renders console card, chips, SYNC pill, hover fiber node, tap, Edit & Duplicate menus',
        (tester) async {
      final theme = AppTheme.fromType(ThemeType.dataStream);
      var openCount = 0;
      var duplicateCount = 0;

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: Strings.localizationsDelegates,
          supportedLocales: Strings.supportedLocales,
          theme: theme.themeData,
          home: Builder(
            builder: (context) => Scaffold(
              appBar: theme.flagship!.appBarWrapper!(context, AppBar(title: const Text('Data Stream'))),
              body: ProjectDuplicateScope(
                onDuplicate: (_) => duplicateCount++,
                child: Center(
                  child: SizedBox(
                    width: 240,
                    child: DataStreamProjectCard(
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

      expect(find.text('Signal Bus'), findsOneWidget);
      expect(find.text('32×48'), findsOneWidget);
      expect(find.text('6F'), findsOneWidget);
      expect(find.text('✦ SYNC'), findsOneWidget);

      // Hover pulses fiber-optic node emblem & PCB corner glow cleanly.
      final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await gesture.addPointer(location: Offset.zero);
      addTearDown(gesture.removePointer);
      await gesture.moveTo(tester.getCenter(find.byType(DataStreamProjectCard)));
      await tester.pump(const Duration(milliseconds: 300));
      await gesture.moveTo(Offset.zero);
      await tester.pump(const Duration(milliseconds: 200));

      // Direct tap invokes onTapProject once.
      await tester.tap(find.byType(DataStreamProjectCard));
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

    testWidgets('DataStreamPulseTransition sweeps optical pulse and falls back cleanly under reduced motion',
        (tester) async {
      final theme = AppTheme.fromType(ThemeType.dataStream);
      final controller = AnimationController(
        vsync: const TestVSync(),
        duration: const Duration(milliseconds: 380),
      );
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        MaterialApp(
          theme: theme.themeData,
          home: DataStreamPulseTransition(
            animation: controller,
            child: const Center(child: Text('Telemetry')),
          ),
        ),
      );

      // Mid-pulse: ScaleTransition + optical wash DecoratedBox active.
      controller.value = 0.2;
      await tester.pump();
      expect(find.text('Telemetry'), findsOneWidget);
      expect(
        find.descendant(of: find.byType(DataStreamPulseTransition), matching: find.byType(ScaleTransition)),
        findsOneWidget,
      );
      expect(
        find.descendant(of: find.byType(DataStreamPulseTransition), matching: find.byType(DecoratedBox)),
        findsOneWidget,
      );

      // Settled at 1.0: pulse overlay disappears completely.
      controller.value = 1.0;
      await tester.pump();
      expect(
        find.descendant(of: find.byType(DataStreamPulseTransition), matching: find.byType(DecoratedBox)),
        findsNothing,
      );

      // Reduced motion: pure FadeTransition only.
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: MaterialApp(
            theme: theme.themeData,
            home: DataStreamPulseTransition(
              animation: controller,
              child: const Center(child: Text('Calm')),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(
        find.descendant(of: find.byType(DataStreamPulseTransition), matching: find.byType(FadeTransition)),
        findsOneWidget,
      );
      expect(
        find.descendant(of: find.byType(DataStreamPulseTransition), matching: find.byType(ScaleTransition)),
        findsNothing,
      );
      expect(tester.takeException(), isNull);
    });
  });
}
