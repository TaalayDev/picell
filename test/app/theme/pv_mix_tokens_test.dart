import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:picell/app/theme/mix/pv_mix_tokens.dart';
import 'package:picell/app/theme/theme.dart';

/// Builds a theme offline. Most theme files call google_fonts directly, whose
/// background download fails in tests; those errors are not what is tested here.
AppTheme buildTheme(ThemeType type) {
  late AppTheme theme;
  runZonedGuarded(() => theme = AppTheme.fromType(type), (_, __) {});
  return theme;
}

void main() {
  setUpAll(() => PvTokens.useDesignFonts = false);
  tearDownAll(() => PvTokens.useDesignFonts = true);

  group('pvMixTokens', () {
    for (final type in ThemeType.values) {
      test('${type.name} defines exactly the PvMix tokens', () {
        final tokens = pvMixTokens(buildTheme(type));
        expect(tokens.keys.toSet(), PvMix.all.toSet());
      });
    }

    test('token names are unique', () {
      expect(PvMix.all.map((t) => t.name).toSet().length, PvMix.all.length);
    });

    test('values agree with PvTokens and the geometry', () {
      final theme = buildTheme(ThemeType.candyCarnival);
      final pv = PvTokens.fromTheme(theme);
      final tokens = pvMixTokens(theme);
      expect(tokens[PvMix.primary], pv.primary);
      expect(tokens[PvMix.surface], pv.surface);
      expect(tokens[PvMix.cardRadius], Radius.circular(theme.geometry.cardRadius));
      expect(tokens[PvMix.buttonRadius], Radius.circular(theme.geometry.buttonRadius));
      expect(tokens[PvMix.hoverDuration], theme.geometry.hoverDuration);
      expect(tokens[PvMix.cardBorderWidth], theme.geometry.cardBorderWidth);
      expect(tokens[PvMix.cardShadowColor], theme.geometry.shadowColor);
    });

    test('a border-less theme still gets a 1 px card border', () {
      final base = buildTheme(ThemeType.bioluminescentBrutalism);
      final borderless = AppTheme(
        type: base.type,
        isDark: base.isDark,
        primaryColor: base.primaryColor,
        primaryVariant: base.primaryVariant,
        onPrimary: base.onPrimary,
        accentColor: base.accentColor,
        onAccent: base.onAccent,
        background: base.background,
        surface: base.surface,
        surfaceVariant: base.surfaceVariant,
        textPrimary: base.textPrimary,
        textSecondary: base.textSecondary,
        textDisabled: base.textDisabled,
        divider: base.divider,
        toolbarColor: base.toolbarColor,
        error: base.error,
        success: base.success,
        warning: base.warning,
        gridLine: base.gridLine,
        gridBackground: base.gridBackground,
        canvasBackground: base.canvasBackground,
        selectionOutline: base.selectionOutline,
        selectionFill: base.selectionFill,
        activeIcon: base.activeIcon,
        inactiveIcon: base.inactiveIcon,
        textTheme: base.textTheme,
        primaryFontWeight: base.primaryFontWeight,
        geometry: AppThemeGeometry.defaults,
      );
      expect(borderless.geometry.cardBorderWidth, 0);
      expect(pvMixTokens(borderless)[PvMix.cardBorderWidth], 1);
    });
  });

  group('PvMixScope', () {
    Widget probe(AppTheme theme, void Function(BuildContext) onBuild) => MaterialApp(
          theme: theme.themeData,
          builder: (context, child) => PvMixScope(theme: theme, child: child!),
          home: Builder(builder: (context) {
            onBuild(context);
            return const SizedBox();
          }),
        );

    testWidgets('resolves tokens from the scope', (tester) async {
      final theme = buildTheme(ThemeType.darkMode);
      late Color primary;
      late Radius card;
      late double space;
      late Duration hover;
      await tester.pumpWidget(probe(theme, (c) {
        primary = PvMix.primary.resolve(c);
        card = PvMix.cardRadius.resolve(c);
        space = PvMix.spaceLg.resolve(c);
        hover = PvMix.hoverDuration.resolve(c);
      }));
      expect(primary, theme.primaryColor);
      expect(card, Radius.circular(theme.geometry.cardRadius));
      expect(space, 16);
      expect(hover, theme.geometry.hoverDuration);
      expect(tester.takeException(), isNull);
    });

    testWidgets('switching theme swaps the token values', (tester) async {
      final dark = buildTheme(ThemeType.darkMode);
      final light = buildTheme(ThemeType.lightMode);
      Color? seen;
      await tester.pumpWidget(probe(dark, (c) => seen = PvMix.background.resolve(c)));
      expect(seen, dark.background);
      await tester.pumpWidget(probe(light, (c) => seen = PvMix.background.resolve(c)));
      expect(seen, light.background);
      expect(dark.background, isNot(light.background));
    });
  });
}
