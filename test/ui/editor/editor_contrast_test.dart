import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:picell/app/theme/theme.dart';

/// Most theme files call google_fonts directly, whose background download
/// fails offline; those errors are not what is tested here.
AppTheme _buildTheme(ThemeType type) {
  late AppTheme theme;
  runZonedGuarded(() => theme = AppTheme.fromType(type), (_, __) {});
  return theme;
}

double _contrast(Color a, Color b) {
  final la = a.computeLuminance(), lb = b.computeLuminance();
  return la > lb ? (la + 0.05) / (lb + 0.05) : (lb + 0.05) / (la + 0.05);
}

/// The editor chrome draws text and icons only with these pairs, so each must
/// reach WCAG AA (4.5 : 1) in every theme.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() => PvTokens.useDesignFonts = false);
  tearDownAll(() => PvTokens.useDesignFonts = true);

  for (final type in ThemeType.values) {
    test('editor text pairs reach 4.5:1 in ${type.name}', () {
      final pv = PvTokens.fromTheme(_buildTheme(type));
      final tonal = Color.alphaBlend(pv.accentMuted, pv.surface);
      final pairs = {
        'textPrimary on surface': _contrast(pv.textPrimary, pv.surface),
        'textPrimary on surfaceHigh': _contrast(pv.textPrimary, pv.surfaceHigh),
        'textMuted on surface': _contrast(pv.textMuted, pv.surface),
        'textMuted on surfaceHigh': _contrast(pv.textMuted, pv.surfaceHigh),
        'accentText on accentMuted': _contrast(pv.accentText, tonal),
        'onPrimary on primary': _contrast(pv.onPrimary, pv.primary),
      };
      final failing = [
        for (final e in pairs.entries)
          if (e.value < 4.5) '${e.key}: ${e.value.toStringAsFixed(2)}',
      ];
      expect(failing, isEmpty);
    });
  }
}
