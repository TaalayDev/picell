import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:picell/app/theme/theme.dart';
import 'package:picell/ui/widgets/pv/pv.dart';

AppTheme buildTheme(ThemeType type) {
  late AppTheme theme;
  runZonedGuarded(() => theme = AppTheme.fromType(type), (_, __) {});
  return theme;
}

Widget host(AppTheme theme, Widget card) => MaterialApp(
      theme: theme.themeData,
      home: Scaffold(body: Center(child: card)),
    );

BoxDecoration decorationOf(WidgetTester tester) {
  final box = tester.widgetList<DecoratedBox>(find.descendant(of: find.byType(PvCard), matching: find.byType(DecoratedBox)));
  return box.map((b) => b.decoration).whereType<BoxDecoration>().first;
}

Color? borderColor(BoxDecoration d) => (d.border as Border?)?.top.color;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() => PvTokens.useDesignFonts = false);
  tearDownAll(() => PvTokens.useDesignFonts = true);

  final theme = buildTheme(ThemeType.retroWave);
  final pv = PvTokens.fromTheme(theme);

  testWidgets('draws the theme surface, radius and outline without an app-level scope', (tester) async {
    await tester.pumpWidget(host(theme, const PvCard(child: SizedBox(width: 80, height: 40))));
    final d = decorationOf(tester);
    expect(d.color, pv.surface);
    expect(d.borderRadius, BorderRadius.circular(theme.geometry.cardRadius));
    expect(borderColor(d), pv.divider);
    expect((d.border as Border).top.width, theme.geometry.cardBorderWidth);
    expect(tester.takeException(), isNull);
  });

  testWidgets('matches the old cardDecoration at rest', (tester) async {
    await tester.pumpWidget(host(theme, const PvCard(child: SizedBox(width: 80, height: 40))));
    final d = decorationOf(tester);
    final old = pv.cardDecoration();
    expect(d.color, old.color);
    expect(d.borderRadius, old.borderRadius);
    expect(d.border, old.border);
    expect(d.boxShadow!.first.blurRadius, old.boxShadow!.first.blurRadius);
    expect(d.boxShadow!.first.color, old.boxShadow!.first.color);
  });

  testWidgets('a custom color replaces the surface', (tester) async {
    await tester.pumpWidget(host(theme, const PvCard(color: Colors.purple, child: SizedBox(width: 80, height: 40))));
    expect(decorationOf(tester).color, Colors.purple);
  });

  testWidgets('selected outlines the card in the accent', (tester) async {
    await tester.pumpWidget(host(theme, const PvCard(selected: true, child: SizedBox(width: 80, height: 40))));
    await tester.pumpAndSettle();
    expect(borderColor(decorationOf(tester)), pv.accent);
  });

  testWidgets('tapping calls onTap and hovering outlines in the accent', (tester) async {
    var taps = 0;
    await tester.pumpWidget(host(
      theme,
      PvCard(onTap: () => taps++, semanticLabel: 'open', child: const SizedBox(width: 80, height: 40)),
    ));
    expect(borderColor(decorationOf(tester)), pv.divider);

    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    await mouse.moveTo(tester.getCenter(find.byType(PvCard)));
    await tester.pumpAndSettle();
    expect(borderColor(decorationOf(tester)), pv.accent);

    await mouse.moveTo(Offset.zero);
    await tester.pumpAndSettle();
    expect(borderColor(decorationOf(tester)), pv.divider);

    await tester.tap(find.byType(PvCard));
    expect(taps, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('follows a theme switch', (tester) async {
    final other = buildTheme(ThemeType.lightMode);
    await tester.pumpWidget(host(theme, const PvCard(child: SizedBox(width: 80, height: 40))));
    expect(decorationOf(tester).color, pv.surface);
    await tester.pumpWidget(host(other, const PvCard(child: SizedBox(width: 80, height: 40))));
    await tester.pumpAndSettle();
    expect(decorationOf(tester).color, PvTokens.fromTheme(other).surface);
  });
}
