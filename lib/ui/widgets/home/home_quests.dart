import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../l10n/strings.dart';
import '../progression/quests_view.dart';
import '../pv/pv.dart';
import 'home_section_header.dart';

/// Quests with the gem balance, which opens the Effect store. A tab when
/// narrow, the "Challenges and quests" page on the wide layout.
class HomeQuests extends StatelessWidget {
  const HomeQuests({super.key, required this.layout, required this.onEffectStore, this.body = const QuestsView()});

  final PvHomeLayout layout;
  final VoidCallback onEffectStore;
  final Widget body;

  @override
  Widget build(BuildContext context) {
    final strings = Strings.of(context);
    final wide = layout == PvHomeLayout.rail;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            // Lines up with the centered columns of [QuestsView].
            final maxWidth = constraints.maxWidth >= 900 ? 1100.0 : 720.0;
            final side = math.max(PvSpace.lg, (constraints.maxWidth - maxWidth) / 2);
            return Padding(
              padding: EdgeInsets.fromLTRB(side, wide ? PvSpace.xl : 0, side, 0),
              child: HomeSectionHeader(
                title: wide ? strings.homeChallengesAndQuests : strings.storeTabQuests,
                trailing: WalletChip(onTap: onEffectStore),
              ),
            );
          },
        ),
        Expanded(child: body),
      ],
    );
  }
}
