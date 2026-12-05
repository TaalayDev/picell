import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../app/theme/theme.dart';
import '../../../data/models/challenge_models.dart';
import '../../../l10n/strings.dart';
import '../../../providers/challenges_provider.dart';
import '../../../providers/home_tab_provider.dart';
import '../../../providers/progression_provider.dart';
import '../../screens/challenge_screen.dart';
import '../challenges/challenges_banner.dart';
import '../pv/pv.dart';

/// Running challenges and claimable quests on the Studio: one quiet strip on
/// narrow layouts, a panel of rows beside the Resume card when [panel].
class HomeChallenges extends HookConsumerWidget {
  const HomeChallenges({super.key, this.panel = false, this.onStartDrawing, this.padding = EdgeInsets.zero});

  final bool panel;
  final VoidCallback? onStartDrawing;

  /// Applied only while something is shown.
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = Strings.of(context);
    final current = ref.watch(currentChallengesProvider).valueOrNull;
    final claimable = ref.watch(progressionProvider.select((state) => state.claimableCount));

    // Countdowns show minutes, so a redraw every 30 seconds is enough.
    final tick = useState(0);
    useEffect(() {
      final timer = Timer.periodic(const Duration(seconds: 30), (_) => tick.value++);
      return timer.cancel;
    }, const []);

    final running = current?.running() ?? const <Challenge>[];
    void openQuests() => ref.read(homeTabProvider.notifier).state = HomeTab.quests;

    String title(Challenge challenge) => '${challengeCadenceLabel(context, challenge.cadence)} · ${challenge.title}';
    String remaining(Challenge challenge) =>
        strings.challengeEndsIn(formatChallengeRemaining(context, challenge.endsAt.difference(current!.serverNow())));

    final List<Widget> rows;
    if (panel) {
      rows = [
        for (final challenge in running.take(2))
          _Row(
            icon: Icons.star_outline_rounded,
            title: title(challenge),
            subtitle: remaining(challenge),
            onTap: () => ChallengeScreen.show(
              context,
              challenge: challenge,
              serverNow: current!.serverNow,
              onStartDrawing: onStartDrawing,
            ),
          ),
        _Row(
          icon: Icons.redeem_outlined,
          title: strings.storeTabQuests,
          claimable: claimable,
          onTap: openQuests,
        ),
      ];
    } else {
      if (running.isEmpty && claimable == 0) return const SizedBox.shrink();
      // The soonest to end is the one worth showing; Quests lists them all.
      final first = running.isEmpty ? null : running.reduce((a, b) => a.endsAt.isBefore(b.endsAt) ? a : b);
      rows = [
        _Row(
          icon: Icons.star_outline_rounded,
          title: first == null ? strings.storeTabQuests : title(first),
          subtitle: first == null ? null : remaining(first),
          claimable: claimable,
          onTap: openQuests,
        ),
      ];
    }

    final pv = context.pv;
    final radius = panel ? PvRadius.card : PvRadius.thumb;
    return Padding(
      padding: padding,
      child: Material(
        key: const ValueKey('home-challenges'),
        color: pv.surface,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius),
          side: BorderSide(color: pv.divider),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (index, row) in rows.indexed) ...[
              if (index > 0) Divider(height: 1, color: pv.divider),
              row,
            ],
          ],
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.icon, required this.title, required this.onTap, this.subtitle, this.claimable = 0});

  final IconData icon;
  final String title;
  final String? subtitle;
  final int claimable;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final pv = context.pv;
    final strings = Strings.of(context);
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, PvSpace.xs, PvSpace.md, PvSpace.xs),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(color: pv.accentMuted, borderRadius: BorderRadius.circular(PvRadius.tile)),
                child: Icon(icon, size: 20, color: pv.accentText),
              ),
              const SizedBox(width: PvSpace.md),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: pv.body(size: 14)),
                    if (subtitle != null)
                      Text(
                        subtitle!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: pv.body(size: 12, color: pv.textSecondary, weight: FontWeight.w400),
                      ),
                  ],
                ),
              ),
              if (claimable > 0) ...[
                const SizedBox(width: PvSpace.sm),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: PvSpace.xs),
                  decoration: BoxDecoration(
                    color: pv.accentMuted,
                    borderRadius: BorderRadius.circular(PvRadius.control),
                  ),
                  child: Text(
                    strings.homeToClaim(claimable),
                    style: pv.body(size: 12, color: pv.accentText, weight: FontWeight.w600),
                  ),
                ),
              ],
              Icon(Icons.chevron_right, size: 18, color: pv.textSecondary),
            ],
          ),
        ),
      ),
    );
  }
}
