import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:picell/app/theme/theme.dart';
import 'package:picell/data.dart';
import 'package:picell/l10n/strings.dart';
import 'package:picell/ui/widgets/pv/pv.dart';
import 'package:picell/ui/widgets/project/home/pv_my_projects.dart';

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

Future<TestGesture> hover(WidgetTester tester, Finder target) async {
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await mouse.addPointer(location: Offset.zero);
  addTearDown(mouse.removePointer);
  await mouse.moveTo(tester.getCenter(target));
  return mouse;
}

BoxDecoration decorationIn(WidgetTester tester, Finder inside) => tester
    .widgetList<DecoratedBox>(find.descendant(of: inside, matching: find.byType(DecoratedBox)))
    .map((b) => b.decoration)
    .whereType<BoxDecoration>()
    .first;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  PvTokens.useDesignFonts = false;
  final pv = PvTokens.fromTheme(AppTheme.defaultTheme);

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

  group('PvCreateTile', () {
    testWidgets('washes with the accent and outlines it on hover, then relaxes', (tester) async {
      var taps = 0;
      await tester.pumpWidget(host(SizedBox(height: 120, child: PvCreateTile(onTap: () => taps++))));
      final tile = find.byType(PvCreateTile);
      expect((decorationIn(tester, tile).border as Border).top.color, pv.divider);

      final mouse = await hover(tester, tile);
      await tester.pumpAndSettle();
      expect((decorationIn(tester, tile).border as Border).top.color, pv.accent);
      expect(decorationIn(tester, tile).color, isNot(const Color(0x00000000)));

      await mouse.moveTo(const Offset(1, 1));
      await tester.pumpAndSettle();
      expect((decorationIn(tester, tile).border as Border).top.color, pv.divider);

      await tester.tap(tile);
      expect(taps, 1);
    });

    testWidgets('the plus grows on hover', (tester) async {
      await tester.pumpWidget(host(SizedBox(height: 120, child: PvCreateTile(onTap: () {}))));
      final icon = find.byIcon(Icons.add_circle_outline);
      double scale() =>
          tester.widget<Transform>(find.ancestor(of: icon, matching: find.byType(Transform)).first).transform.entry(0, 0);
      expect(find.ancestor(of: icon, matching: find.byType(Transform)), findsNothing);

      await hover(tester, find.byType(PvCreateTile));
      await tester.pumpAndSettle();
      expect(scale(), closeTo(1.18, 0.001));
    });
  });

  group('PvResumeCardWide', () {
    final project = Project(
        id: 1, name: 'Slime Quest', width: 32, height: 32, createdAt: DateTime(2026, 6, 1), editedAt: DateTime(2026, 6, 1));

    testWidgets('the Resume pill shifts from accent to primary on hover', (tester) async {
      tester.view.physicalSize = const Size(1200, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      var opened = 0;
      await tester.pumpWidget(host(SizedBox(width: 1000, child: PvResumeCardWide(project: project, onResume: () => opened++))));
      await tester.pumpAndSettle();

      final pill = find.ancestor(of: find.text('Resume'), matching: find.byType(DecoratedBox)).first;
      expect((tester.widget<DecoratedBox>(pill).decoration as BoxDecoration).color, pv.accent);

      await hover(tester, find.text('Resume'));
      await tester.pumpAndSettle();
      expect((tester.widget<DecoratedBox>(pill).decoration as BoxDecoration).color, pv.primary);

      await tester.tap(find.text('Resume'));
      expect(opened, 1);
    });
  });

  group('PvEmptyProjects', () {
    testWidgets('draws the pencil in and settles', (tester) async {
      var created = 0;
      await tester.pumpWidget(host(PvEmptyProjects(onCreate: () => created++)));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpAndSettle();
      expect(find.text('Create your first project'), findsOneWidget);
      await tester.tap(find.text('Create your first project'));
      expect(created, 1);
      expect(tester.takeException(), isNull);
    });
  });
}
