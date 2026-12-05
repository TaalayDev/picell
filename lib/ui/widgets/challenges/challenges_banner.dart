
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../data/models/challenge_models.dart';
import '../../../l10n/strings.dart';
import '../progression/quests_view.dart';

String challengeCadenceLabel(BuildContext context, ChallengeCadence cadence) {
  final s = Strings.of(context);
  return switch (cadence) {
    ChallengeCadence.daily => s.challengeCadenceDaily,
    ChallengeCadence.weekly => s.challengeCadenceWeekly,
    ChallengeCadence.monthly => s.challengeCadenceMonthly,
    ChallengeCadence.seasonal => s.challengeCadenceSeasonal,
  };
}

/// Label, color and icon for an entry status (`pending`, `accepted`, ...).
(String, Color, IconData) challengeEntryStatusStyle(BuildContext context, String status) {
  final s = Strings.of(context);
  final colors = Theme.of(context).colorScheme;
  return switch (status) {
    'accepted' => (s.challengeEntryAccepted, Colors.green.shade600, Icons.check_circle_outline),
    'winner' => (s.challengeEntryWinner, colors.primary, Icons.emoji_events_outlined),
    'rejected' => (s.challengeEntryRejected, colors.error, Icons.cancel_outlined),
    'withdrawn' => (s.challengeEntryWithdrawn, colors.onSurface.withValues(alpha: 0.6), Icons.undo),
    _ => (s.challengeEntryPending, Colors.orange.shade700, Icons.hourglass_top_rounded),
  };
}

/// "2d 5h", "5h 12m" or "12m"; never below one minute while running.
String formatChallengeRemaining(BuildContext context, Duration remaining) {
  final s = Strings.of(context);
  final minutes = remaining.inMinutes < 1 ? 1 : remaining.inMinutes;
  if (minutes >= 24 * 60) return s.durationDaysHours(minutes ~/ (24 * 60), (minutes % (24 * 60)) ~/ 60);
  if (minutes >= 60) return s.durationHoursMinutes(minutes ~/ 60, minutes % 60);
  return s.durationMinutes(minutes);
}

/// The challenge cover, or the diamond mark when there is none or it fails
/// to load. Pixel art is scaled without smoothing so it stays crisp.
class ChallengeCover extends StatelessWidget {
  const ChallengeCover({super.key, required this.url});

  final String? url;

  @override
  Widget build(BuildContext context) {
    final fallback = ColoredBox(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: const ChallengeDiamond(),
    );
    final cover = url;
    if (cover == null || cover.isEmpty) return fallback;
    return Image.network(
      cover,
      fit: BoxFit.cover,
      filterQuality: FilterQuality.none,
      errorBuilder: (_, __, ___) => fallback,
      loadingBuilder: (context, child, progress) => progress == null ? child : fallback,
    );
  }
}

/// The diamond mark shown where a challenge has no cover image.
class ChallengeDiamond extends StatelessWidget {
  const ChallengeDiamond({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(10),
      child: SvgPicture.asset('assets/vectors/diamond.svg', fit: BoxFit.contain),
    );
  }
}

/// A compact row for one challenge: cover (or diamond), title, cadence and
/// time left, and the joined mark or the top prize.
class ChallengeTile extends StatelessWidget {
  const ChallengeTile({super.key, required this.challenge, required this.remaining, required this.onTap, this.margin});

  final Challenge challenge;
  final Duration remaining;
  final VoidCallback onTap;
  final EdgeInsetsGeometry? margin;

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      margin: margin ?? const EdgeInsets.only(bottom: 8),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: SizedBox.square(dimension: 52, child: ChallengeCover(url: challenge.coverImageUrl)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      challenge.title,
                      style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      [
                        challengeCadenceLabel(context, challenge.cadence),
                        s.challengeEndsIn(formatChallengeRemaining(context, remaining)),
                      ].join('  ·  '),
                      style: textTheme.labelSmall?.copyWith(color: colors.onSurface.withValues(alpha: 0.7)),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              if (challenge.joined)
                Icon(Icons.check_circle, color: Colors.green.shade600, semanticLabel: s.challengeJoined)
              else if (challenge.topGems > 0)
                GemAmount(
                  challenge.topGems,
                  color: colors.primary,
                  style: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
              Icon(Icons.chevron_right, color: colors.onSurface.withValues(alpha: 0.5)),
            ],
          ),
        ),
      ),
    );
  }
}
