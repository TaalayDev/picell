import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:picell/app/theme/theme.dart';
import 'package:picell/data.dart';
import 'package:picell/ui/widgets/home/home_pill_button.dart';
import 'package:picell/ui/widgets/home/home_section_header.dart';
import 'package:picell/ui/widgets/home/home_sync_indicator.dart';
import 'package:picell/ui/widgets/home/home_thumbnail.dart';
import 'package:picell/ui/widgets/pv/pv.dart';

double _contrast(Color a, Color b) {
  final la = a.computeLuminance(), lb = b.computeLuminance();
  return la > lb ? (la + 0.05) / (lb + 0.05) : (lb + 0.05) / (la + 0.05);
}

void main() {
  setUpAll(() => PvTokens.useDesignFonts = false);

  testWidgets('accent text is readable on the muted accent in every theme', (tester) async {
    final failures = <String>[];
    for (final type in ThemeType.values) {
      final pv = PvTokens.fromTheme(AppTheme.fromType(type));
      final ratio = _contrast(pv.accentText, Color.alphaBlend(pv.accentMuted, pv.surface));
      if (ratio < 4.5) failures.add('${type.name}: ${ratio.toStringAsFixed(2)}');
    }
    expect(failures, isEmpty);
  });

  test('home layout switches at 600 and 800', () {
    expect(PvHomeLayout.forWidth(599), PvHomeLayout.phone);
    expect(PvHomeLayout.forWidth(600), PvHomeLayout.compact);
    expect(PvHomeLayout.forWidth(799), PvHomeLayout.compact);
    expect(PvHomeLayout.forWidth(800), PvHomeLayout.rail);
  });

  testWidgets('shared home pieces build in a narrow column and the pill taps', (tester) async {
    var taps = 0;
    final project = Project(
      id: 1,
      name: 'Slime',
      width: 2,
      height: 2,
      thumbnail: Uint8List(16),
      createdAt: DateTime(2026),
      editedAt: DateTime(2026),
    );
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.defaultTheme.themeData,
      home: Scaffold(
        body: SizedBox(
          width: 160,
          child: Column(children: [
            HomeThumbnail(project: project),
            const HomeSectionHeader(title: 'My projects with a long title', count: 24),
            const HomeSyncIndicator(synced: true, label: 'Synced to cloud'),
            HomePillButton(label: 'New', icon: Icons.add, onTap: () => taps++),
          ]),
        ),
      ),
    ));
    await tester.pump(const Duration(milliseconds: 200));

    await tester.tap(find.text('New'));
    expect(taps, 1);
    expect(tester.takeException(), isNull);
  });
}
