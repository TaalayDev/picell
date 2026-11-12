import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// A ratchet against theme-ignoring colors in `lib/ui`.
///
/// Counts literal `Color(0x…)` and named `Colors.*` (other than transparent,
/// white and black) per file. A file may not go above its count in
/// `hardcoded_colors_baseline.json`, and a file not listed there may not have
/// any. Use `context.pv` tokens (or `PvMix`) instead, so every theme applies.
///
/// After removing hardcoded colors, lower the baseline:
///   UPDATE_BASELINE=1 flutter test test/ui/hardcoded_colors_test.dart
///
/// Skipped on purpose: project cards under `widgets/project/flagship/` (their
/// palettes belong to one theme each).
final _color = RegExp(r'Color\(0x|Colors\.(?!transparent\b|white\w*\b|black\w*\b)');

Map<String, int> countColors() {
  final counts = <String, int>{};
  for (final entity in Directory('lib/ui').listSync(recursive: true)) {
    if (entity is! File || !entity.path.endsWith('.dart')) continue;
    final path = entity.path.replaceAll(r'\', '/');
    if (path.contains('/widgets/project/flagship/')) continue;
    final n = _color.allMatches(entity.readAsStringSync()).length;
    if (n > 0) counts[path] = n;
  }
  return Map.fromEntries(counts.entries.toList()..sort((a, b) => a.key.compareTo(b.key)));
}

void main() {
  final baselineFile = File('test/ui/hardcoded_colors_baseline.json');

  test('no file gains hardcoded colors', () {
    final now = countColors();

    if (Platform.environment['UPDATE_BASELINE'] == '1') {
      baselineFile.writeAsStringSync('${const JsonEncoder.withIndent('  ').convert(now)}\n');
      return;
    }

    final baseline = (jsonDecode(baselineFile.readAsStringSync()) as Map<String, dynamic>).cast<String, int>();
    final worse = <String>[];
    for (final e in now.entries) {
      final allowed = baseline[e.key] ?? 0;
      if (e.value > allowed) worse.add('${e.key}: ${e.value} (allowed $allowed)');
    }
    expect(worse, isEmpty, reason: 'New hardcoded colors. Use context.pv / PvMix tokens instead:\n${worse.join('\n')}');
  });

  test('the baseline has no stale entries', () {
    final now = countColors();
    final baseline = (jsonDecode(baselineFile.readAsStringSync()) as Map<String, dynamic>).cast<String, int>();
    final stale = <String>[
      for (final e in baseline.entries)
        if ((now[e.key] ?? 0) < e.value) '${e.key}: ${now[e.key] ?? 0} now, baseline ${e.value}',
    ];
    expect(stale, isEmpty,
        reason: 'Colors were removed. Lower the baseline with:\n  UPDATE_BASELINE=1 flutter test test/ui/hardcoded_colors_test.dart\n${stale.join('\n')}');
  });
}
