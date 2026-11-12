import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:picell/app/theme/mix/pv_mix_tokens.dart';
import 'package:picell/app/theme/theme.dart';

/// Builds a theme offline; most theme files call google_fonts, whose download
/// fails in tests and is not what is tested here.
AppTheme buildTheme(ThemeType type) {
  late AppTheme theme;
  runZonedGuarded(() => theme = AppTheme.fromType(type), (_, __) {});
  return theme;
}

double radiusOf(ShapeBorder? shape) => ((shape as RoundedRectangleBorder).borderRadius as BorderRadius).topLeft.x;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() => PvTokens.useDesignFonts = false);
  tearDownAll(() => PvTokens.useDesignFonts = true);

  for (final type in ThemeType.values) {
    test('${type.name}: ThemeData, PvTokens and mix tokens come from the same values', () {
      final theme = buildTheme(type);
      final data = theme.themeData;
      final g = theme.geometry;
      final mix = pvMixTokens(theme);

      expect(data.brightness, theme.isDark ? Brightness.dark : Brightness.light);
      expect(data.colorScheme.primary, theme.primaryColor);
      expect(data.colorScheme.primary, mix[PvMix.primary]);
      expect(data.colorScheme.surface, mix[PvMix.surface]);
      expect(data.scaffoldBackgroundColor, mix[PvMix.background]);

      // Radii agree across Material themes and mix tokens.
      expect(Radius.circular(radiusOf(data.cardTheme.shape)), mix[PvMix.cardRadius]);
      expect(Radius.circular(radiusOf(data.dialogTheme.shape)), mix[PvMix.dialogRadius]);
      final buttonShape = data.elevatedButtonTheme.style!.shape!.resolve({});
      expect(Radius.circular(radiusOf(buttonShape)), mix[PvMix.buttonRadius]);
      expect(data.inputDecorationTheme.enabledBorder, isA<OutlineInputBorder>());
      expect((data.inputDecorationTheme.enabledBorder as OutlineInputBorder).borderRadius.topLeft,
          mix[PvMix.inputRadius]);

      expect(data.extension<PvTokens>(), isNotNull);
      expect(data.extension<PvMixTokenSet>()!.theme, same(theme));
      expect(data.iconTheme.size, g.iconSize);
    });
  }

  test('checkbox, radio and switch use the primary color only when selected', () {
    final theme = buildTheme(ThemeType.darkMode);
    final data = theme.themeData;
    const on = {WidgetState.selected};
    expect(data.checkboxTheme.fillColor!.resolve(on), theme.primaryColor);
    expect(data.checkboxTheme.fillColor!.resolve({}), isNot(theme.primaryColor));
    expect(data.radioTheme.fillColor!.resolve(on), theme.primaryColor);
    expect(data.switchTheme.trackColor!.resolve(on), theme.primaryColor);
    expect(data.switchTheme.thumbColor!.resolve(on), theme.onPrimary);
  });

  test('a theme without dividers hides the divider color', () {
    final theme = buildTheme(ThemeType.candyCarnival);
    expect(theme.geometry.hasDividers, isFalse);
    expect(theme.themeData.dividerColor, Colors.transparent);
  });
}
