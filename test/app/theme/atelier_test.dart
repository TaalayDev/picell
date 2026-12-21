import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:picell/app/theme/atelier.dart';
import 'package:picell/app/theme/steampunk.dart';
import 'package:picell/app/theme/theme.dart';
import 'package:picell/data/models/project_model.dart';
import 'package:picell/app/routing/transitions/steampunk_iris_transition.dart';
import 'theme_data_test.dart' show buildTheme;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  tearDown(() => Atelier.motion.value = WorkshopMotion.subtle);
  for (final id in [
    'steam_robot',
    'clockwork_owl',
    'mechanical_cat',
    'victorian_clock',
    'brass_airship',
    'gearbox',
    'alchemist_workshop'
  ]) {
    test('Editable atelier project $id', () {
      final p = Project.fromBytes(File('assets/data/$id.pxv').readAsBytesSync());
      expect(p.frames.length, 8);
      expect(p.thumbnail?.length, 64 * 64 * 4);
      expect(p.states.single.frameRate, 8);
      for (final f in p.frames) {
        expect(f.duration, 125);
        expect(f.layers.length, 3);
        for (final layer in f.layers) {
          expect(layer.pixels.length, 4096);
        }
      }
    });
  }
  testWidgets('The workshop respects both motion preferences', (tester) async {
    final theme = buildTheme(ThemeType.steampunk);
    Widget scene(bool reduced) => MediaQuery(
        data: MediaQueryData(disableAnimations: reduced),
        child: Directionality(textDirection: TextDirection.ltr, child: SteampunkBackground(theme: theme)));
    Atelier.motion.value = WorkshopMotion.still;
    await tester.pumpWidget(scene(false));
    await tester.pumpAndSettle();
    Atelier.motion.value = WorkshopMotion.full;
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 160));
    expect(tester.binding.transientCallbackCount, greaterThan(0));
    await tester.pumpWidget(scene(true));
    await tester.pumpAndSettle();
    expect(tester.binding.transientCallbackCount, 0);
  });
  testWidgets('Iris opens fully and bypasses animation in static mode', (tester) async {
    Widget iris(double t) => MediaQuery(
        data: const MediaQueryData(),
        child: SteampunkIrisTransition(animation: AlwaysStoppedAnimation(t), child: const SizedBox.expand()));
    await tester.pumpWidget(iris(.5));
    expect(find.byType(ClipPath), findsOneWidget);
    await tester.pumpWidget(iris(1));
    expect(find.byType(ClipPath), findsNothing);
    Atelier.motion.value = WorkshopMotion.still;
    await tester.pumpWidget(iris(.5));
    expect(find.byType(ClipPath), findsNothing);
  });
}
