import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:picell/app/theme/theme.dart';
import 'package:picell/ui/widgets/pv/pv.dart';

Widget host(Widget child, {bool reduceMotion = false}) => MediaQuery(
      data: MediaQueryData(disableAnimations: reduceMotion),
      child: MaterialApp(theme: AppTheme.defaultTheme.themeData, home: Scaffold(body: Center(child: child))),
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  PvTokens.useDesignFonts = false;
  final pv = PvTokens.fromTheme(AppTheme.defaultTheme);

  group('PvIconButton', () {
    testWidgets('has a tooltip, a 44 px target and calls onPressed', (tester) async {
      var taps = 0;
      await tester.pumpWidget(host(
        PvIconButton(tooltip: 'Import', onPressed: () => taps++, icon: const Icon(Icons.download)),
      ));
      expect(tester.getSize(find.byType(PvIconButton)), const Size(44, 44));
      await tester.tap(find.byTooltip('Import'));
      expect(taps, 1);
    });

    testWidgets('washes with the theme on hover and relaxes after', (tester) async {
      await tester.pumpWidget(host(
        PvIconButton(tooltip: 'Import', onPressed: () {}, icon: const Icon(Icons.download)),
      ));
      Color? fill() => tester
          .widgetList<DecoratedBox>(find.descendant(of: find.byType(PvIconButton), matching: find.byType(DecoratedBox)))
          .map((b) => b.decoration)
          .whereType<BoxDecoration>()
          .first
          .color;
      expect(fill()?.a ?? 0, 0);

      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      await mouse.moveTo(tester.getCenter(find.byType(PvIconButton)));
      await tester.pumpAndSettle();
      expect(fill(), pv.primary.withValues(alpha: pv.isDark ? 0.16 : 0.10));

      await mouse.moveTo(const Offset(1, 1));
      await tester.pumpAndSettle();
      expect(fill()?.a ?? 0, 0);
    });
  });

  group('PvPopIn', () {
    testWidgets('scales in from nothing and settles at full size', (tester) async {
      await tester.pumpWidget(host(const PvPopIn(child: SizedBox(key: ValueKey('x'), width: 100, height: 100))));
      double scale() => tester.widget<Transform>(find.ancestor(of: find.byKey(const ValueKey('x')), matching: find.byType(Transform)).first).transform.entry(0, 0);
      expect(scale(), 0);
      await tester.pump(const Duration(milliseconds: 200));
      expect(scale(), greaterThan(0.3));
      await tester.pumpAndSettle();
      expect(scale(), 1);
    });

    testWidgets('does nothing when the platform reduces motion', (tester) async {
      await tester.pumpWidget(host(const PvPopIn(child: SizedBox(key: ValueKey('x'), width: 100, height: 100)),
          reduceMotion: true));
      expect(find.ancestor(of: find.byKey(const ValueKey('x')), matching: find.byType(Opacity)), findsNothing);
    });
  });
}
