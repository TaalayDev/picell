import 'package:picell/app/theme/atelier.dart';
import 'package:flutter/material.dart';

import '../../../app/theme/theme.dart';
import '../../../l10n/strings.dart';
import '../../../providers/home_tab_provider.dart';
import '../pv/pv.dart';
import 'home_pill_button.dart';

/// Bottom navigation of the narrow layouts: the three tabs and the New action.
class HomeDock extends StatelessWidget {
  const HomeDock({
    super.key,
    required this.current,
    required this.onSelect,
    required this.onNew,
    required this.claimable,
    this.compact = false,
    this.fillNew = false,
  });

  /// New is the screen's primary action when there is nothing to resume.
  final bool fillNew;

  final HomeTab current;
  final ValueChanged<HomeTab> onSelect;
  final VoidCallback onNew;

  /// Quest rewards waiting; marks the Quests tab with a dot.
  final int claimable;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final pv = context.pv;
    final strings = Strings.of(context);
    // Fixed slots that only shrink when the window cannot hold them.
    Widget item(HomeTab tab, IconData icon, String label) => Flexible(
          child: SizedBox(
            width: compact ? 80 : 72,
            height: 56,
            child: _DockItem(
              compact: compact,
              key: ValueKey('home-tab-${tab.name}'),
              icon: icon,
              label: label,
              selected: tab == current,
              dot: tab == HomeTab.quests && claimable > 0,
              onTap: () => onSelect(tab),
            ),
          ),
        );

    return Material(
      color: pv.surface,
      shape: Border(top: BorderSide(color: pv.divider)),
      child: SafeArea(
        top: false,
        // The phone dock is 72 high: 64 of content over 8 that a home
        // indicator absorbs.
        minimum: EdgeInsets.only(bottom: compact ? 0 : PvSpace.sm),
        child: MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.2,
          child: SizedBox(
            height: compact ? 60 : 64,
            child: Padding(
              padding: const EdgeInsets.only(left: PvSpace.sm, right: PvSpace.lg),
              child: Row(
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        item(HomeTab.studio, Icons.grid_view_outlined, strings.homeStudio),
                        item(HomeTab.community, Icons.explore_outlined, strings.community),
                        item(HomeTab.quests, Icons.star_outline_rounded, strings.storeTabQuests),
                      ],
                    ),
                  ),
                  const SizedBox(width: PvSpace.sm),
                  HomePillButton(
                    key: const ValueKey('home-new'),
                    label: strings.homeNew,
                    icon: Icons.add,
                    filled: fillNew,
                    height: compact ? 44 : 48,
                    onTap: onNew,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DockItem extends StatelessWidget {
  const _DockItem({
    super.key,
    required this.icon,
    required this.label,
    required this.selected,
    required this.dot,
    required this.onTap,
    required this.compact,
  });

  final bool compact;
  final IconData icon;
  final String label;
  final bool selected;
  final bool dot;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final pv = context.pv;
    return Semantics(
      selected: selected,
      button: true,
      child: InkResponse(
        onTap: onTap,
        radius: 36,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: 48,
              height: compact ? 26 : 28,
              child: Stack(
                children: [
                  Container(
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: selected ? pv.accentMuted : null,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: context.atelier
                        ? Atelier.icon(icon, selected ? Atelier.teal : Atelier.paper)
                        : Icon(icon, size: 20, color: selected ? pv.accentText : pv.textSecondary),
                  ),
                  if (dot)
                    Positioned(
                      top: compact ? 0 : 1,
                      right: compact ? 11 : 10,
                      child: Container(
                        key: const ValueKey('home-quest-dot'),
                        width: 9,
                        height: 9,
                        decoration: BoxDecoration(
                          color: pv.primary,
                          shape: BoxShape.circle,
                          border: Border.all(color: pv.surface, width: 2),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            SizedBox(height: compact ? 2 : 3),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: pv.body(
                size: 11,
                weight: selected ? FontWeight.w600 : FontWeight.w500,
                color: selected ? pv.textPrimary : pv.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
