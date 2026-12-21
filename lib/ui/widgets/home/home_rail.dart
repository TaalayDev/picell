import 'package:picell/app/theme/atelier.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../app/theme/theme.dart';
import '../../../core/utils/project_library.dart';
import '../../../l10n/strings.dart';
import '../../../providers/home_tab_provider.dart';
import '../discovery/whats_new.dart';
import '../pv/pv.dart';
import '../trial_banner.dart';
import 'home_brand.dart';

/// Side navigation of the wide layout.
class HomeRail extends StatelessWidget {
  const HomeRail({
    super.key,
    required this.current,
    required this.onSelect,
    required this.onNew,
    required this.onEffectStore,
    required this.onTheme,
    required this.account,
    required this.claimable,
    this.onPro,
    this.onOpenBoneRigExample,
    this.library,
    this.projectCount,
  });

  final int? projectCount;

  /// The Library rows, shown under the destinations.
  final Widget? library;

  static const double width = 232;

  final HomeTab current;
  final ValueChanged<HomeTab> onSelect;
  final VoidCallback onNew;
  final VoidCallback onEffectStore;
  final VoidCallback onTheme;
  final Widget account;
  final int claimable;

  /// Null once the user has a paid plan.
  final VoidCallback? onPro;
  final VoidCallback? onOpenBoneRigExample;

  @override
  Widget build(BuildContext context) {
    final pv = context.pv;
    final strings = Strings.of(context);
    Widget tab(HomeTab tab, IconData icon, String label, {int count = 0, int? total, VoidCallback? also}) =>
        HomeRailRow(
          key: ValueKey('home-tab-${tab.name}'),
          icon: icon,
          label: label,
          count: count,
          total: total,
          selected: tab == current,
          onTap: () {
            also?.call();
            onSelect(tab);
          },
        );
    final apple = defaultTargetPlatform == TargetPlatform.macOS || defaultTargetPlatform == TargetPlatform.iOS;

    return Material(
      color: pv.surface,
      shape: Border(right: BorderSide(color: pv.divider)),
      child: SizedBox(
        width: width,
        // Scrolls on short windows; otherwise the footer sits at the bottom.
        child: CustomScrollView(
          primary: false,
          slivers: [
            SliverFillRemaining(
              hasScrollBody: false,
              child: Padding(
                padding: EdgeInsets.fromLTRB(PvSpace.md, PvSpace.lgPlus + pvWindowButtonsInset, PvSpace.md, PvSpace.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Padding(padding: EdgeInsets.only(left: PvSpace.sm), child: HomeBrand()),
                    const SizedBox(height: PvSpace.lg),
                    FilledButton.tonalIcon(
                      key: const ValueKey('home-new'),
                      onPressed: onNew,
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(44),
                        backgroundColor: pv.accentMuted,
                        foregroundColor: pv.accentText,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(PvRadius.control)),
                      ),
                      icon: const Icon(Icons.add, size: 20),
                      label: Row(
                        children: [
                          Expanded(child: Text(strings.newProject, maxLines: 1, overflow: TextOverflow.ellipsis)),
                          Text(apple ? '⌘N' : 'Ctrl N', style: pv.pixelAccent(size: 12, color: pv.accentText)),
                        ],
                      ),
                    ),
                    const SizedBox(height: PvSpace.lg),
                    tab(HomeTab.studio, Icons.grid_view_rounded, strings.homeStudio),
                    Consumer(
                      builder: (context, ref, _) => tab(
                        HomeTab.allProjects,
                        Icons.folder_open_outlined,
                        strings.homeAllProjects,
                        total: projectCount,
                        // "All" means unfiltered, whatever the Library rows chose.
                        also: () => ref.read(homeProjectFilterProvider.notifier).state = ProjectFilter.all,
                      ),
                    ),
                    tab(HomeTab.community, Icons.explore_outlined, strings.community),
                    tab(HomeTab.quests, Icons.star_outline_rounded, strings.homeChallengesAndQuests, count: claimable),
                    HomeRailRow(
                      key: const ValueKey('home-effect-store'),
                      icon: Icons.storefront_outlined,
                      label: strings.effectStoreTitle,
                      onTap: onEffectStore,
                    ),
                    if (library != null) library!,
                    const Spacer(),
                    const SizedBox(height: PvSpace.lg),
                    WhatsNewButton(onOpenBoneRigExample: onOpenBoneRigExample),
                    if (onPro != null) ...[
                      const SizedBox(height: PvSpace.xs),
                      HomeRailRow(icon: Icons.workspace_premium_outlined, label: strings.getPro, onTap: onPro!),
                    ],
                    const SizedBox(height: PvSpace.xs),
                    const Align(alignment: Alignment.centerLeft, child: TrialBanner()),
                    Row(
                      children: [
                        account,
                        const Spacer(),
                        IconButton(
                          tooltip: strings.chooseTheme,
                          icon: Icon(Icons.palette_outlined, color: pv.textSecondary),
                          onPressed: onTheme,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class HomeRailRow extends StatelessWidget {
  const HomeRailRow({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.selected = false,
    this.count = 0,
    this.total,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool selected;
  final int count;

  /// A quiet item count, unlike the attention badge of [count].
  final int? total;

  @override
  Widget build(BuildContext context) {
    final pv = context.pv;
    return Semantics(
      selected: selected,
      button: true,
      child: InkWell(
        onTap: onTap,
        hoverColor: pv.hover,
        borderRadius: BorderRadius.circular(PvRadius.tile),
        child: Ink(
          height: 40,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: selected ? pv.hover : null,
            borderRadius: BorderRadius.circular(PvRadius.tile),
          ),
          child: Row(
            children: [
              context.atelier
                  ? Atelier.icon(icon, selected ? Atelier.teal : Atelier.paper)
                  : Icon(icon, size: 20, color: selected ? pv.accentText : pv.textSecondary),
              const SizedBox(width: PvSpace.md),
              Expanded(
                child: Text(
                  label,
                  // Longer names wrap within the row rather than being cut off.
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: pv.body(size: 14, weight: selected ? FontWeight.w600 : FontWeight.w500).copyWith(height: 1.15),
                ),
              ),
              if (total != null) Text('$total', style: pv.pixelAccent(size: 12, color: pv.textSecondary)),
              if (count > 0) Badge(label: Text('$count'), backgroundColor: pv.primary, textColor: pv.ink),
            ],
          ),
        ),
      ),
    );
  }
}
