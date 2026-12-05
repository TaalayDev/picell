part of '../projects_screen.dart';

// ── Desktop widgets ────────────────────────────────────────────────────────

/// Featured header plus carousel; renders nothing when there is nothing to show.
class _FeaturedSection extends ConsumerWidget {
  const _FeaturedSection({required this.height, required this.hPad, this.showArrows = true});

  final double height;
  final double hPad;
  final bool showArrows;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final slides = ref.watch(discoverySlidesProvider);
    if (slides.hasError || (slides.valueOrNull?.isEmpty ?? false)) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PvSectionHeader(
            icon: Icons.star_outline,
            title: Strings.of(context).featured,
            padding: EdgeInsets.fromLTRB(hPad, 8, hPad, 0)),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: hPad),
          child: DiscoveryCarousel(height: height, showArrows: showArrows),
        ),
      ],
    );
  }
}
