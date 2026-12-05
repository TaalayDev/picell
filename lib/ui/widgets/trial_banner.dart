import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../app/theme/theme.dart';
import '../../data/models/subscription_model.dart';
import '../../l10n/strings.dart';
import '../../providers/providers.dart';
import '../../providers/subscription_provider.dart';
import '../screens/subscription_screen.dart';
import 'pv/pv.dart';

/// Shows how long a running plan trial has left, and leads to the plans so the
/// user can keep what they are trying. Renders nothing without a trial.
class TrialBanner extends ConsumerWidget {
  const TrialBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final trial = ref.watch(subscriptionStateProvider.select((s) => s.planTrial));
    // A purchase made during the trial makes the countdown moot.
    final owned = ref.watch(subscriptionStateProvider.select((s) => s.plan.isPaid));
    if (trial == null || !trial.isActive || owned) return const SizedBox.shrink();

    final strings = Strings.of(context);
    final pv = context.pv;
    final plan = trial.tier == SubscriptionPlan.ultimate ? strings.planUltimate : strings.planPro;
    final label = trial.endsToday ? strings.trialBannerEndsToday(plan) : strings.trialBannerDaysLeft(plan, trial.daysLeft);

    return Tooltip(
      key: const ValueKey('trial-banner'),
      message: strings.trialSeePlans,
      child: InkWell(
        borderRadius: BorderRadius.circular(PvRadius.control),
        onTap: () {
          ref.read(analyticsProvider).logEvent(name: 'trial_banner_tapped', parameters: {'subject': trial.tier.name});
          SubscriptionOfferScreen.show(context);
        },
        // A 44 pt target around the 24 pt chip.
        child: SizedBox(
          height: 44,
          child: Center(
            widthFactor: 1,
            child: Container(
              height: 24,
              padding: const EdgeInsets.symmetric(horizontal: 9),
              decoration: BoxDecoration(
                color: pv.accentMuted,
                borderRadius: BorderRadius.circular(PvRadius.control),
              ),
              child: Center(
                widthFactor: 1,
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: pv.body(size: 12, color: pv.accentText),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
