import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import '../../../app/theme/theme.dart';
import '../../../core/utils/date_format_utils.dart';
import '../../../data/models/project_model.dart';
import '../../../l10n/strings.dart';
import '../project/project_menu_button.dart';
import '../pv/pv.dart';
import 'home_sync_indicator.dart';
import 'home_thumbnail.dart';

/// What a project card can do.
class HomeProjectActions {
  const HomeProjectActions({
    required this.open,
    required this.delete,
    required this.rename,
    required this.upload,
    required this.update,
    required this.deleteCloud,
    required this.duplicate,
  });

  final void Function(Project) open;
  final void Function(Project) delete;
  final void Function(Project) rename;
  final void Function(Project) upload;
  final void Function(Project) update;
  final void Function(Project) deleteCloud;
  final void Function(Project) duplicate;
}

/// Theme-adaptive project grid card for all non-flagship themes.
/// Features: elevated surface sheen, dual-tone theme gradient accent bar,
/// full-card click target with hover lift & press feedback, crisp framed
/// thumbnail, animation frame count badge, and sync indicator.
class HomeProjectCard extends HookWidget {
  const HomeProjectCard({super.key, required this.project, required this.actions});

  final Project project;
  final HomeProjectActions actions;

  @override
  Widget build(BuildContext context) {
    final pv = context.pv;
    final strings = Strings.of(context);
    final hovered = useState(false);
    final pressed = useState(false);
    final reducedMotion = MediaQuery.disableAnimationsOf(context);

    final isHovered = hovered.value;
    final isPressed = pressed.value;
    final radius = pv.cardRadius.clamp(6.0, 20.0);
    final borderW = pv.cardBorderWidth.clamp(1.0, 2.0);
    final animDuration =
        reducedMotion ? Duration.zero : const Duration(milliseconds: 160);
    final cardSurfaceTop = Color.lerp(pv.surface, pv.surfaceHigh, pv.isDark ? 0.22 : 0.0)!;
    final cardSurfaceBottom = Color.lerp(pv.surface, pv.surfaceHigh, pv.isDark ? 0.04 : 0.25)!;
    final glowBase = pv.shadowColor ?? pv.primary.withValues(alpha: pv.isDark ? 0.24 : 0.14);

    return ProjectContextMenuRegion(
      project: project,
      onTapProject: actions.open,
      onDeleteProject: actions.delete,
      onEditProject: actions.rename,
      onUploadProject: actions.upload,
      onUpdateProject: actions.update,
      onDeleteCloudProject: actions.deleteCloud,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => hovered.value = true,
        onExit: (_) {
          hovered.value = false;
          pressed.value = false;
        },
        child: AnimatedContainer(
          duration: animDuration,
          curve: Curves.easeOutCubic,
          transform: (!reducedMotion && isPressed)
              ? Matrix4.translationValues(0.0, 1.0, 0.0)
              : (!reducedMotion && isHovered)
                  ? Matrix4.translationValues(0.0, -2.0, 0.0)
                  : Matrix4.identity(),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(radius),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [cardSurfaceTop, cardSurfaceBottom],
            ),
            border: Border.all(
              color: isHovered ? pv.primary.withValues(alpha: 0.78) : pv.divider,
              width: borderW,
            ),
            boxShadow: [
              BoxShadow(
                color: glowBase.withValues(
                  alpha: isPressed
                      ? 0.08
                      : isHovered
                          ? (pv.isDark ? 0.28 : 0.18)
                          : (pv.isDark ? 0.10 : 0.06),
                ),
                blurRadius: isPressed
                    ? 4
                    : isHovered
                        ? 16
                        : 6,
                offset: Offset(0, isPressed ? 1 : (isHovered ? 5 : 2)),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular((radius - borderW).clamp(2.0, 20.0)),
            child: Stack(
              children: [
                // Subtle dual-tone theme accent bar along the top edge
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: IgnorePointer(
                    child: AnimatedOpacity(
                      duration: animDuration,
                      opacity: isHovered ? 0.95 : 0.42,
                      child: DecoratedBox(
                        decoration: BoxDecoration(gradient: pv.gradient),
                        child: const SizedBox(height: 2.5),
                      ),
                    ),
                  ),
                ),
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () => actions.open(project),
                    onHighlightChanged: (active) => pressed.value = active,
                    splashColor: pv.primary.withValues(alpha: 0.14),
                    highlightColor: pv.primary.withValues(alpha: 0.06),
                    hoverColor: Colors.transparent,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(9, 10, 9, 8),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // ── Framed Pixel-Art Thumbnail ────────────────────
                          Semantics(
                            button: true,
                            label: project.name,
                            child: Stack(
                              children: [
                                DecoratedBox(
                                  position: DecorationPosition.foreground,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(PvRadius.thumb),
                                    border: Border.all(
                                      color: isHovered
                                          ? pv.primary.withValues(alpha: 0.85)
                                          : pv.divider.withValues(alpha: 0.65),
                                      width: isHovered ? 1.4 : 0.9,
                                    ),
                                  ),
                                  child: HomeThumbnail(
                                    project: project,
                                    artScale: 0.86,
                                    aspectRatio: project.height > 0
                                        ? (project.width / project.height).clamp(0.6, 1.75)
                                        : 1.0,
                                  ),
                                ),
                                if (project.frames.length > 1)
                                  Positioned(
                                    right: 6,
                                    bottom: 6,
                                    child: IgnorePointer(
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: pv.surface.withValues(alpha: 0.90),
                                          borderRadius: BorderRadius.circular(6),
                                          border: Border.all(
                                            color: pv.primary.withValues(alpha: 0.55),
                                            width: 0.85,
                                          ),
                                        ),
                                        child: Text(
                                          '${project.frames.length}F',
                                          style: pv.pixelAccent(
                                            size: 10,
                                            color: pv.accentText,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(height: PvSpace.sm),
                          // ── Title, Metadata & Menu Row ────────────────────
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      project.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: pv.body(size: 13.5, weight: FontWeight.w600),
                                    ),
                                    const SizedBox(height: 2),
                                    Row(
                                      children: [
                                        Flexible(
                                          child: Text.rich(
                                            TextSpan(
                                              children: [
                                                TextSpan(
                                                  text: '${project.width}×${project.height}',
                                                  style: pv.pixelAccent(
                                                    size: 11,
                                                    color: pv.accentText,
                                                  ),
                                                ),
                                                TextSpan(
                                                  text: ' · ${formatLastEdited(context, project.editedAt)}',
                                                ),
                                              ],
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: pv.body(
                                              size: 11.5,
                                              color: pv.textSecondary,
                                              weight: FontWeight.w400,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: PvSpace.xs),
                                        HomeSyncIndicator(
                                          synced: project.isCloudSynced,
                                          label: project.isCloudSynced
                                              ? strings.homeCloudSynced
                                              : strings.homeOnDevice,
                                          size: 13,
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox.square(
                                dimension: 34,
                                child: ProjectMenuButton(
                                  project: project,
                                  onTapProject: actions.open,
                                  onDeleteProject: actions.delete,
                                  onEditProject: actions.rename,
                                  onUploadProject: actions.upload,
                                  onUpdateProject: actions.update,
                                  onDeleteCloudProject: actions.deleteCloud,
                                  iconSize: 17,
                                  buttonSize: 34,
                                  iconColor: pv.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
