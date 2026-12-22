import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_vector_icons/flutter_vector_icons.dart';

import '../../../core.dart';
import '../../../data.dart';
import 'project_menu_button.dart';
import 'project_thumbnail.dart';

/// Theme-adaptive project card used by non-flagship themes in
/// [ThemeAwareProjectCard] and [AdaptiveProjectGrid].
/// Features: `PvTokens`-driven surface sheen, dual-tone theme accent bar,
/// reduced-motion-safe hover lift & press feedback, matted thumbnail,
/// differentiated dimension/time/frame badges, and cloud sync pill.
class ProjectCard extends HookWidget {
  final Project project;
  final Function(Project)? onTapProject;
  final Function(Project)? onDeleteProject;
  final Function(Project)? onEditProject;
  final Function(Project)? onUploadProject;
  final Function(Project)? onUpdateProject;
  final Function(Project)? onDeleteCloudProject;

  const ProjectCard({
    super.key,
    required this.project,
    this.onTapProject,
    this.onDeleteProject,
    this.onEditProject,
    this.onUploadProject,
    this.onUpdateProject,
    this.onDeleteCloudProject,
  });

  @override
  Widget build(BuildContext context) {
    final pv = context.pv;
    final hovered = useState(false);
    final pressed = useState(false);
    final reducedMotion = MediaQuery.disableAnimationsOf(context);

    final isHovered = hovered.value;
    final isPressed = pressed.value;
    final radius = pv.cardRadius.clamp(6.0, 20.0);
    final borderW = pv.cardBorderWidth.clamp(1.0, 2.0);
    final animDuration =
        reducedMotion ? Duration.zero : const Duration(milliseconds: 160);
    final surfaceTop = Color.lerp(pv.surface, pv.surfaceHigh, pv.isDark ? 0.22 : 0.0)!;
    final surfaceBottom = Color.lerp(pv.surface, pv.surfaceHigh, pv.isDark ? 0.04 : 0.25)!;
    final glowBase = pv.shadowColor ?? pv.primary.withValues(alpha: pv.isDark ? 0.24 : 0.14);

    return MouseRegion(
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
            colors: [surfaceTop, surfaceBottom],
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
              // Theme-gradient top accent bar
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
                  onTap: () => onTapProject?.call(project),
                  onHighlightChanged: (active) => pressed.value = active,
                  splashColor: pv.primary.withValues(alpha: 0.14),
                  highlightColor: pv.primary.withValues(alpha: 0.06),
                  hoverColor: Colors.transparent,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ── Header ──────────────────────────────────────────
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                project.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: MediaQuery.sizeOf(context).adaptiveValue(
                                  Theme.of(context).textTheme.titleSmall,
                                  {
                                    ScreenSize.md: Theme.of(context).textTheme.titleMedium,
                                    ScreenSize.lg: Theme.of(context).textTheme.titleMedium,
                                    ScreenSize.xl: Theme.of(context).textTheme.titleMedium,
                                  },
                                )?.copyWith(
                                  color: pv.textPrimary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            if (project.isCloudSynced) ...[
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: pv.primary,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Feather.cloud, size: 10, color: pv.ink),
                                    const SizedBox(width: 3),
                                    Text(
                                      'SYNC',
                                      style: TextStyle(
                                        fontSize: 8.5,
                                        color: pv.ink,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 0.5,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                            ProjectMenuButton(
                              project: project,
                              onTapProject: onTapProject,
                              onDeleteProject: onDeleteProject,
                              onEditProject: onEditProject,
                              onUploadProject: onUploadProject,
                              onUpdateProject: onUpdateProject,
                              onDeleteCloudProject: onDeleteCloudProject,
                              iconSize: 17,
                              buttonSize: 26,
                              iconColor: pv.textSecondary,
                            ),
                          ],
                        ),

                        const SizedBox(height: 10),

                        // ── Framed Pixel-Art Thumbnail ──────────────────────
                        DecoratedBox(
                          decoration: BoxDecoration(
                            color: pv.surfaceHigh,
                            borderRadius: BorderRadius.circular(9),
                            border: Border.all(
                              color: isHovered
                                  ? pv.primary.withValues(alpha: 0.60)
                                  : pv.divider,
                              width: 1.0,
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(2),
                            child: AspectRatio(
                              aspectRatio: (project.width / project.height).clamp(0.65, 1.6),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(7),
                                child: ProjectThumbnailWidget(
                                  project: project,
                                  fit: BoxFit.contain,
                                ),
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 10),

                        // ── Metadata Chips ──────────────────────────────────
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            _buildInfoChip(
                              context,
                              pv: pv,
                              icon: Feather.grid,
                              label: '${project.width}×${project.height}',
                              emphasized: true,
                            ),
                            _buildInfoChip(
                              context,
                              pv: pv,
                              icon: Feather.clock,
                              label: formatLastEdited(context, project.editedAt),
                            ),
                            if (project.frames.length > 1)
                              _buildInfoChip(
                                context,
                                pv: pv,
                                icon: Feather.film,
                                label: '${project.frames.length}F',
                                emphasized: true,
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
    );
  }

  Widget _buildInfoChip(
    BuildContext context, {
    required PvTokens pv,
    required IconData icon,
    required String label,
    bool emphasized = false,
  }) {
    final fg = emphasized ? pv.accentText : pv.textSecondary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7.5, vertical: 3.5),
      decoration: BoxDecoration(
        color: pv.surfaceHigh,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: emphasized ? pv.primary.withValues(alpha: 0.35) : pv.divider,
          width: 0.85,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: fg),
          const SizedBox(width: 4),
          Text(
            label,
            style: pv.body(
              size: 10.5,
              color: fg,
              weight: emphasized ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
