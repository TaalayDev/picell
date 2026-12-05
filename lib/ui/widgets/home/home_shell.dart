import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../providers/home_tab_provider.dart';
import '../pv/pv.dart';
import 'home_dock.dart';
import 'home_rail.dart';
import 'home_tabs.dart';
import 'home_top_bar.dart';

/// Frame of the home screen: top bar and dock when narrow, a side rail from
/// 800 up. The tabs keep their state when the layout changes (unfolding).
class HomeShell extends HookConsumerWidget {
  const HomeShell({
    super.key,
    required this.tabBuilder,
    required this.onNew,
    required this.onTheme,
    required this.onEffectStore,
    required this.account,
    required this.claimable,
    this.onPro,
    this.onOpenBoneRigExample,
    this.library,
    this.fillNew = false,
    this.projectCount,
  });

  /// Shown beside the rail's All projects row.
  final int? projectCount;

  /// Fills the dock's New button on the Studio.
  final bool fillNew;

  /// Extra rail content; unused by the narrow layouts.
  final Widget? library;

  final Widget Function(HomeTab tab, PvHomeLayout layout) tabBuilder;
  final VoidCallback onNew;
  final VoidCallback onTheme;
  final VoidCallback onEffectStore;

  /// The account menu for the given layout.
  final Widget Function(PvHomeLayout layout) account;
  final int claimable;
  final VoidCallback? onPro;
  final VoidCallback? onOpenBoneRigExample;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(homeTabProvider);
    final tabsKey = useMemoized(GlobalKey.new);
    // The rail slides in on unfolding, but not when the app starts wide.
    final wasNarrow = useRef(false);
    final layout = PvHomeLayout.forWidth(MediaQuery.sizeOf(context).width);
    final current = layout != PvHomeLayout.rail && selected == HomeTab.allProjects ? HomeTab.studio : selected;
    void select(HomeTab tab) => ref.read(homeTabProvider.notifier).state = tab;

    final tabs = HomeTabs(key: tabsKey, current: current, builder: (tab) => tabBuilder(tab, layout));

    if (layout != PvHomeLayout.rail) wasNarrow.value = true;

    final Widget scaffold;
    if (layout == PvHomeLayout.rail) {
      scaffold = Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TweenAnimationBuilder<double>(
                tween: Tween(begin: wasNarrow.value ? 0 : 1, end: 1),
                duration: const Duration(milliseconds: 240),
                curve: Curves.easeInOut,
                builder: (context, value, rail) => ClipRect(
                  child: Align(alignment: Alignment.centerRight, widthFactor: value, child: rail),
                ),
                child: HomeRail(
                  current: current,
                  onSelect: select,
                  onNew: onNew,
                  onEffectStore: onEffectStore,
                  onTheme: onTheme,
                  account: account(layout),
                  claimable: claimable,
                  onPro: onPro,
                  onOpenBoneRigExample: onOpenBoneRigExample,
                  library: library,
                  projectCount: projectCount,
                ),
              ),
              Expanded(child: tabs),
            ],
          ),
        ),
      );
    } else {
      final compact = layout == PvHomeLayout.compact;
      scaffold = Scaffold(
        backgroundColor: Colors.transparent,
        body: Column(
          children: [
            HomeTopBar(height: compact ? 48 : 56, onTheme: onTheme, account: account(layout)),
            Expanded(
              child: MediaQuery.removePadding(
                context: context,
                removeTop: true,
                removeBottom: true,
                child: SafeArea(child: tabs),
              ),
            ),
          ],
        ),
        bottomNavigationBar: HomeDock(
          current: current,
          onSelect: select,
          onNew: onNew,
          claimable: claimable,
          compact: compact,
          fillNew: fillNew && current == HomeTab.studio,
        ),
      );
    }

    // Ctrl K goes to the search of this destination, or of the Studio.
    void search() {
      final nodes = ref.read(homeSearchFocusProvider);
      final target = nodes.containsKey(current) ? current : HomeTab.studio;
      select(target);
      WidgetsBinding.instance
        ..addPostFrameCallback((_) {
          if (nodes[target]?.context != null) nodes[target]!.requestFocus();
        })
        ..ensureVisualUpdate();
    }

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyN, control: true): onNew,
        const SingleActivator(LogicalKeyboardKey.keyN, meta: true): onNew,
        const SingleActivator(LogicalKeyboardKey.keyK, control: true): search,
        const SingleActivator(LogicalKeyboardKey.keyK, meta: true): search,
      },
      child: Focus(autofocus: true, child: scaffold),
    );
  }
}
