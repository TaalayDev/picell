import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:picell/app/theme/theme.dart';
import 'package:picell/data/models/subscription_model.dart';
import 'package:picell/l10n/strings.dart';
import 'package:picell/providers/subscription_provider.dart';
import 'package:picell/ui/widgets/home/home_dock.dart';
import 'package:picell/ui/widgets/home/home_rail.dart';
import 'package:picell/ui/widgets/home/home_shell.dart';

class _Subscription extends SubscriptionState {
  @override
  UserSubscription build() => UserSubscription(
        planTrial: PlanTrial(tier: SubscriptionPlan.ultimate, endsAt: DateTime.now().add(const Duration(days: 4))),
      );
}

Future<void> _pump(WidgetTester tester, Size size, {VoidCallback? onNew, Locale? locale}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [subscriptionStateProvider.overrideWith(_Subscription.new)],
      child: MaterialApp(
        theme: AppTheme.defaultTheme.themeData,
        locale: locale,
        localizationsDelegates: Strings.localizationsDelegates,
        supportedLocales: Strings.supportedLocales,
        home: HomeShell(
          claimable: 2,
          onNew: onNew ?? () {},
          onTheme: () {},
          onEffectStore: () {},
          onPro: () {},
          account: (_) => const SizedBox(width: 44, height: 44),
          tabBuilder: (tab, _) => ListView(
            children: [for (var i = 0; i < 60; i++) SizedBox(height: 40, child: Text('${tab.name} $i'))],
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() => PvTokens.useDesignFonts = false);

  for (final size in const [Size(320, 640), Size(390, 844), Size(466, 678), Size(700, 800), Size(1280, 800)]) {
    for (final locale in const [Locale('en'), Locale('ru')]) {
      testWidgets('lays out without overflow at ${size.width.toInt()} (${locale.languageCode})', (tester) async {
        await _pump(tester, size, locale: locale);
        final wide = size.width >= 800;
        expect(find.byType(HomeRail), wide ? findsOneWidget : findsNothing);
        expect(find.byType(HomeDock), wide ? findsNothing : findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('a short wide window scrolls the rail instead of overflowing', (tester) async {
    await _pump(tester, const Size(844, 390));
    expect(tester.takeException(), isNull);
  });

  testWidgets('All projects is a rail destination and falls back to the Studio when narrow', (tester) async {
    await _pump(tester, const Size(1280, 800));
    await tester.tap(find.byKey(const ValueKey('home-tab-allProjects')));
    await tester.pumpAndSettle();
    expect(find.text('allProjects 0'), findsOneWidget);
    expect(find.text('Challenges and quests'), findsOneWidget);

    tester.view.physicalSize = const Size(390, 844);
    await tester.pumpAndSettle();
    expect(find.text('studio 0'), findsOneWidget);
    expect(find.text('allProjects 0'), findsNothing);

    tester.view.physicalSize = const Size(1280, 800);
    await tester.pumpAndSettle();
    expect(find.text('allProjects 0'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('tabs keep their scroll position, also across unfolding', (tester) async {
    await _pump(tester, const Size(390, 844));
    expect(find.text('community 0'), findsNothing);

    await tester.drag(find.text('studio 5'), const Offset(0, -400));
    await tester.pumpAndSettle();
    expect(find.text('studio 0'), findsNothing);

    await tester.tap(find.byKey(const ValueKey('home-tab-community')));
    await tester.pumpAndSettle();
    expect(find.text('community 0'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('home-tab-studio')));
    await tester.pumpAndSettle();
    expect(find.text('studio 0'), findsNothing);

    tester.view.physicalSize = const Size(1280, 800);
    await tester.pumpAndSettle();
    expect(find.byType(HomeRail), findsOneWidget);
    expect(find.text('studio 0'), findsNothing);
  });

  testWidgets('New works from the dock and from the keyboard', (tester) async {
    var created = 0;
    await _pump(tester, const Size(390, 844), onNew: () => created++);
    await tester.tap(find.byKey(const ValueKey('home-new')));
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyN);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    expect(created, 2);
  });
}
