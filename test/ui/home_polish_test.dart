import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:picell/app/theme/theme.dart';
import 'package:picell/data/models/subscription_model.dart';
import 'package:picell/l10n/strings.dart';
import 'package:picell/providers/home_tab_provider.dart';
import 'package:picell/providers/subscription_provider.dart';
import 'package:picell/ui/widgets/home/home_first_run.dart';
import 'package:picell/ui/widgets/home/home_library_controls.dart';
import 'package:picell/ui/widgets/home/home_rail.dart';
import 'package:picell/ui/widgets/home/home_shell.dart';

class _Subscription extends SubscriptionState {
  @override
  UserSubscription build() => const UserSubscription();
}

Future<void> _pump(WidgetTester tester, Size size, {FakeViewPadding padding = FakeViewPadding.zero}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  tester.view.padding = padding;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(ProviderScope(
    overrides: [subscriptionStateProvider.overrideWith(_Subscription.new)],
    child: MaterialApp(
      theme: AppTheme.defaultTheme.themeData,
      localizationsDelegates: Strings.localizationsDelegates,
      supportedLocales: Strings.supportedLocales,
      home: HomeShell(
        claimable: 1,
        onNew: () {},
        onTheme: () {},
        onEffectStore: () {},
        onPro: () {},
        account: (_) => IconButton(tooltip: 'Account', onPressed: () {}, icon: const Icon(Icons.person)),
        tabBuilder: (tab, _) => Consumer(
          builder: (context, ref, _) {
            final node = ref.watch(homeSearchFocusProvider)[tab];
            return ListView(
              children: [
                if (node != null) HomeSearchField(controller: TextEditingController(), focusNode: node),
                Text('page ${tab.name}'),
                if (tab == HomeTab.studio)
                  HomeFirstRun(onPick: (_) {}, onImport: () {}, onOpenBoneRigExample: () {}, maxCanvasSize: 64),
              ],
            );
          },
        ),
      ),
    ),
  ));
  await tester.pumpAndSettle();
}

Future<void> _ctrlK(WidgetTester tester) async {
  await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
  await tester.sendKeyEvent(LogicalKeyboardKey.keyK);
  await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() => PvTokens.useDesignFonts = false);

  for (final width in const [390.0, 466.0, 1280.0]) {
    testWidgets('targets are large enough and labelled at ${width.toInt()}', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(tester, Size(width, 900));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      // The rail uses the spec's 40 pt rows, made for a mouse.
      if (width < 800) await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      expect(tester.takeException(), isNull);
      handle.dispose();
    });
  }

  testWidgets('Ctrl K focuses the search of the current page, else the Studio', (tester) async {
    await _pump(tester, const Size(1280, 900));
    final container = ProviderScope.containerOf(tester.element(find.byType(HomeShell)));
    FocusNode node(HomeTab tab) => container.read(homeSearchFocusProvider)[tab]!;

    await _ctrlK(tester);
    expect(node(HomeTab.studio).hasFocus, isTrue);

    await tester.tap(find.byKey(const ValueKey('home-tab-community')));
    await tester.pumpAndSettle();
    await _ctrlK(tester);
    expect(node(HomeTab.community).hasFocus, isTrue);

    await tester.tap(find.byKey(const ValueKey('home-tab-quests')));
    await tester.pumpAndSettle();
    await _ctrlK(tester);
    expect(container.read(homeTabProvider), HomeTab.studio);
    expect(node(HomeTab.studio).hasFocus, isTrue);
  });

  testWidgets('the rail slides in on unfolding only', (tester) async {
    await _pump(tester, const Size(1280, 800));
    expect(tester.getTopLeft(find.byType(HomeRail)).dx, 0);

    tester.view.physicalSize = const Size(390, 844);
    await tester.pumpAndSettle();
    tester.view.physicalSize = const Size(1280, 800);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    expect(tester.getTopLeft(find.byType(HomeRail)).dx, lessThan(0));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.byType(HomeRail)).dx, 0);
  });

  for (final size in const [Size(390, 844), Size(466, 678), Size(960, 700)]) {
    testWidgets('keeps clear of system insets at ${size.width.toInt()}', (tester) async {
      await _pump(tester, size, padding: const FakeViewPadding(left: 44, top: 59, right: 44, bottom: 34));
      final page = tester.getRect(find.text('page studio'));
      expect(page.left, greaterThanOrEqualTo(44));
      expect(page.top, greaterThanOrEqualTo(59));
      expect(tester.getRect(find.byKey(const ValueKey('home-new'))).bottom, lessThanOrEqualTo(size.height - 34));
      expect(tester.takeException(), isNull);
    });
  }
}
