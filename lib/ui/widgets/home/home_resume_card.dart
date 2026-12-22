import 'package:flutter/material.dart';

import '../../../app/theme/theme.dart';
import '../../../core/utils/date_format_utils.dart';
import '../../../data/models/project_model.dart';
import '../../../l10n/strings.dart';
import '../pv/pv.dart';
import 'home_sync_indicator.dart';
import 'home_thumbnail.dart';

/// The last edited project, one tap from the editor. Holds the Studio's only
/// filled button.
class HomeResumeCard extends StatelessWidget {
  const HomeResumeCard({super.key, required this.project, required this.onResume, required this.layout});

  final Project project;
  final VoidCallback onResume;
  final PvHomeLayout layout;

  @override
  Widget build(BuildContext context) {
    final pv = context.pv;
    final strings = Strings.of(context);
    final (padding, art) = switch (layout) {
      PvHomeLayout.phone => (14.0, 118.0),
      PvHomeLayout.compact => (PvSpace.md, 88.0),
      PvHomeLayout.rail => (PvSpace.lgPlus, 144.0),
    };
    // Beside the text on the short compact layout, under it otherwise.
    final inline = layout == PvHomeLayout.compact;

    final button = FilledButton(
      key: const ValueKey('home-resume'),
      onPressed: onResume,
      style: FilledButton.styleFrom(
        backgroundColor: pv.primary,
        foregroundColor: pv.ink,
        minimumSize: const Size(96, 44),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(PvRadius.control)),
      ),
      child: Text(strings.resumeProject, maxLines: 1, overflow: TextOverflow.ellipsis),
    );

    final text = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(strings.homeContinue, style: pv.pixelAccent(color: pv.textSecondary)),
        const SizedBox(height: PvSpace.xxs),
        Text(
          project.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: pv.body(size: layout == PvHomeLayout.rail ? 24 : 20, weight: FontWeight.w600),
        ),
        const SizedBox(height: PvSpace.xxs),
        Row(
          children: [
            Text('${project.width}×${project.height}', style: pv.pixelAccent(size: 13, color: pv.accentText)),
            if (project.frames.length > 1) ...[
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                decoration: BoxDecoration(
                  color: pv.surfaceHigh,
                  borderRadius: BorderRadius.circular(5),
                  border: Border.all(color: pv.primary.withValues(alpha: 0.45), width: 0.8),
                ),
                child: Text('${project.frames.length}F', style: pv.pixelAccent(size: 10.5, color: pv.accentText)),
              ),
            ],
            Flexible(
              child: Text(
                ' · ${formatLastEdited(context, project.editedAt)}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: pv.body(size: 13, color: pv.textSecondary, weight: FontWeight.w400),
              ),
            ),
            const SizedBox(width: 6),
            HomeSyncIndicator(
              synced: project.isCloudSynced,
              label: project.isCloudSynced ? strings.homeCloudSynced : strings.homeOnDevice,
              size: 16,
            ),
          ],
        ),
      ],
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(PvRadius.card),
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              pv.surface,
              Color.lerp(pv.surface, pv.surfaceHigh, 0.35)!,
            ],
          ),
          borderRadius: BorderRadius.circular(PvRadius.card),
          border: Border.all(color: pv.divider),
        ),
        child: Stack(
          children: [
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: DecoratedBox(
                decoration: BoxDecoration(gradient: pv.gradient),
                child: const SizedBox(height: 2.5),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(padding),
              child: Row(
                children: [
                  Semantics(
                    button: true,
                    label: project.name,
                    child: MouseRegion(
                      cursor: SystemMouseCursors.click,
                      child: GestureDetector(
                        onTap: onResume,
                        child: SizedBox.square(dimension: art, child: HomeThumbnail(project: project, artScale: 0.78)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: inline
                        ? text
                        : Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              text,
                              const SizedBox(height: PvSpace.sm),
                              if (layout == PvHomeLayout.phone) SizedBox(width: double.infinity, child: button) else button,
                            ],
                          ),
                  ),
                  if (inline) ...[const SizedBox(width: PvSpace.md), button],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
