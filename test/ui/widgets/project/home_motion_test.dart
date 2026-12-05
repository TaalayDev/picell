import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:picell/app/theme/theme.dart';
import 'package:picell/l10n/strings.dart';
import 'package:picell/ui/widgets/pv/pv.dart';

Widget host(Widget child, {bool reduceMotion = false}) {
  final theme = AppTheme.defaultTheme;
  return MediaQuery(
    data: MediaQueryData(disableAnimations: reduceMotion),
    child: MaterialApp(
      theme: theme.themeData,
      localizationsDelegates: Strings.localizationsDelegates,
      supportedLocales: Strings.supportedLocales,
      home: Scaffold(body: Center(child: child)),
    ),
  );
}

double opacityOf(WidgetTester tester, Finder inside) =>
    tester.widget<Opacity>(find.descendant(of: inside, matching: find.byType(Opacity)).first).opacity;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  PvTokens.useDesignFonts = false;

  group('PvEntrance', () {
    testWidgets('fades and slides in, later items start later', (tester) async {
      await tester.pumpWidget(host(const Column(mainAxisSize: MainAxisSize.min, children: [
        PvEntrance(key: ValueKey('a'), child: SizedBox(width: 40, height: 40)),
        PvEntrance(key: ValueKey('b'), index: 4, child: SizedBox(width: 40, height: 40)),
      ])));
      final a = find.byKey(const ValueKey('a'));
      final b = find.byKey(const ValueKey('b'));
      expect(opacityOf(tester, a), 0);
      await tester.pump(const Duration(milliseconds: 150));
      expect(opacityOf(tester, a), inExclusiveRange(0, 1));
      expect(opacityOf(tester, b), lessThan(opacityOf(tester, a)));
      await tester.pumpAndSettle();
      expect(opacityOf(tester, a), 1);
      expect(opacityOf(tester, b), 1);
    });

    testWidgets('is skipped when the platform reduces motion', (tester) async {
      await tester.pumpWidget(host(const PvEntrance(key: ValueKey('a'), child: SizedBox(width: 40, height: 40)),
          reduceMotion: true));
      expect(find.descendant(of: find.byKey(const ValueKey('a')), matching: find.byType(Opacity)), findsNothing);
    });
  });
}
