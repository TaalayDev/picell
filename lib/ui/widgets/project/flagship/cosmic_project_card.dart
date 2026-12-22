import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_vector_icons/flutter_vector_icons.dart';
import 'package:picell/data.dart';

import '../../../../core.dart';
import '../../../../l10n/strings.dart';
import '../../dialogs/rename_project_dialog.dart';
import '../project_thumbnail.dart';

/// Cosmic flagship card.
/// Features: orbiting supernova-cyan-violet rim glow on hover, precomputed
/// micro-starfield shell, unobscured framed thumbnail, and WCAG AA+
/// differentiated cyan/violet/supernova metadata chips.
class CosmicProjectCard extends HookWidget {
  final Project project;
  final Function(Project)? onTapProject;
  final Function(Project)? onDeleteProject;
  final Function(Project)? onEditProject;
  final Function(Project)? onUploadProject;
  final Function(Project)? onUpdateProject;
  final Function(Project)? onDeleteCloudProject;

  const CosmicProjectCard({
    super.key,
    required this.project,
    this.onTapProject,
    this.onDeleteProject,
    this.onEditProject,
    this.onUploadProject,
    this.onUpdateProject,
    this.onDeleteCloudProject,
  });

  static const _space = Color(0xFF0F1230);
  static const _space2 = Color(0xFF171B44);
  static const _orange = Color(0xFFFF7847);
  static const _cyan = Color(0xFF00D9FF);
  static const _violet = Color(0xFF7A6BFF);
  static const _text = Color(0xFFEAF2FF);

  // WCAG AA+ differentiated chip & pill tokens (>= 7.0:1)
  static const syncPillBg = Color(0xFF102B3D);
  static const syncPillInk = Color(0xFF7BEBFF);
  static const chipCyanBg = Color(0xFF102A3C);
  static const chipCyanInk = Color(0xFF8BEFFF);
  static const chipVioletBg = Color(0xFF212252);
  static const chipVioletInk = Color(0xFFCFCFF8);
  static const chipNovaBg = Color(0xFF331D2B);
  static const chipNovaInk = Color(0xFFFFA07A);

  @override
  Widget build(BuildContext context) {
    final hovered = useState(false);
    final pressed = useState(false);
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final controller = useAnimationController(
      duration: const Duration(seconds: 8),
    );

    useEffect(() {
      if (hovered.value && !reducedMotion) {
        controller.repeat();
      } else {
        controller.stop();
      }
      return null;
    }, [hovered.value, reducedMotion]);

    final isHovered = hovered.value;
    final isPressed = pressed.value;
    final animDuration =
        reducedMotion ? Duration.zero : const Duration(milliseconds: 180);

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
        child: AnimatedBuilder(
          animation: controller,
          builder: (context, child) {
            final t = controller.value;
            final wave = 0.5 + 0.5 * math.sin(t * 2 * math.pi);
            final glowColor = Color.lerp(_orange, _cyan, wave)!;
            final borderMid = Color.lerp(_violet, _cyan, 0.5 + 0.5 * math.cos(t * 2 * math.pi))!;

            return DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(17),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  transform: GradientRotation(t * 2 * math.pi),
                  colors: [
                    _orange.withValues(alpha: isHovered ? 0.92 : 0.62),
                    borderMid.withValues(alpha: isHovered ? 0.95 : 0.72),
                    _violet.withValues(alpha: isHovered ? 0.92 : 0.65),
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: glowColor.withValues(
                      alpha: isPressed
                          ? 0.14
                          : isHovered
                              ? 0.30
                              : 0.14,
                    ),
                    blurRadius: isPressed
                        ? 8
                        : isHovered
                            ? 20
                            : 12,
                    spreadRadius: isHovered ? 0.5 : 0,
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(1.4),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(15.6),
                  child: DecoratedBox(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [_space, _space2],
                      ),
                    ),
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: IgnorePointer(
                            child: CustomPaint(
                              painter: _CosmicShellPainter(
                                progress: t,
                                isHovered: isHovered,
                              ),
                            ),
                          ),
                        ),
                        Material(
                          color: Colors.transparent,
                          child: child,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
          child: InkWell(
            borderRadius: BorderRadius.circular(15.6),
            splashColor: _cyan.withValues(alpha: 0.16),
            highlightColor: _orange.withValues(alpha: 0.08),
            hoverColor: Colors.transparent,
            onHighlightChanged: (active) => pressed.value = active,
            onTap: () => onTapProject?.call(project),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Sleek Cosmic Header ───────────────────────────────────
                  Row(
                    children: [
                      Container(
                        width: 22,
                        height: 22,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [_orange, _cyan],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: _cyan.withValues(alpha: isHovered ? 0.35 : 0.16),
                              blurRadius: 8,
                            ),
                          ],
                        ),
                        child: const Icon(
                          MaterialCommunityIcons.star_four_points_outline,
                          size: 13,
                          color: _space,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          project.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: MediaQuery.sizeOf(context).adaptiveValue(
                            const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.4,
                              color: _text,
                            ),
                            {
                              ScreenSize.md: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.5,
                                color: _text,
                              ),
                            },
                          )!,
                        ),
                      ),
                      if (project.isCloudSynced)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2.5,
                          ),
                          margin: const EdgeInsets.only(left: 4, right: 2),
                          decoration: BoxDecoration(
                            color: syncPillBg,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: _cyan.withValues(alpha: 0.48),
                              width: 0.85,
                            ),
                          ),
                          child: const Text(
                            'SYNC',
                            style: TextStyle(
                              color: syncPillInk,
                              fontSize: 8.5,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.7,
                            ),
                          ),
                        ),
                      _CosmicPopupMenu(
                        project: project,
                        onTapProject: onTapProject,
                        onDeleteProject: onDeleteProject,
                        onEditProject: onEditProject,
                        onUploadProject: onUploadProject,
                        onUpdateProject: onUpdateProject,
                        onDeleteCloudProject: onDeleteCloudProject,
                      ),
                    ],
                  ),

                  const SizedBox(height: 10),

                  // ── Unobscured Luminous-Framed Thumbnail ──────────────────
                  DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(11),
                      border: Border.all(
                        color: isHovered
                            ? _cyan.withValues(alpha: 0.45)
                            : Colors.white.withValues(alpha: 0.12),
                        width: 1.0,
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(1),
                      child: AspectRatio(
                        aspectRatio: project.width / project.height,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: ProjectThumbnailWidget(project: project),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),

                  // ── Differentiated Cosmic Chips ───────────────────────────
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      _CosmicChip(
                        icon: Feather.grid,
                        label: '${project.width}×${project.height}',
                        background: chipCyanBg,
                        foreground: chipCyanInk,
                        borderColor: _cyan.withValues(alpha: 0.36),
                      ),
                      _CosmicChip(
                        icon: Feather.clock,
                        label: _formatLastEdited(context, project.editedAt),
                        background: chipVioletBg,
                        foreground: chipVioletInk,
                        borderColor: _violet.withValues(alpha: 0.38),
                      ),
                      if (project.frames.length > 1)
                        _CosmicChip(
                          icon: MaterialCommunityIcons.orbit,
                          label: '${project.frames.length}F',
                          background: chipNovaBg,
                          foreground: chipNovaInk,
                          borderColor: _orange.withValues(alpha: 0.48),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _formatLastEdited(BuildContext context, DateTime lastEdited) {
    final diff = DateTime.now().difference(lastEdited);
    if (diff.inDays > 0) return '${diff.inDays}d ago';
    if (diff.inHours > 0) return '${diff.inHours}h ago';
    if (diff.inMinutes > 0) return '${diff.inMinutes}m ago';
    return Strings.of(context).justNow;
  }
}

class _CosmicChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color background;
  final Color foreground;
  final Color borderColor;

  const _CosmicChip({
    required this.icon,
    required this.label,
    required this.background,
    required this.foreground,
    required this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7.5, vertical: 3.5),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        color: background,
        border: Border.all(color: borderColor, width: 0.85),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 10.5, color: foreground),
            const SizedBox(width: 4.5),
            Text(
              label,
              style: TextStyle(
                color: foreground,
                fontSize: 10,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CosmicPopupMenu extends StatelessWidget {
  final Project project;
  final Function(Project)? onTapProject;
  final Function(Project)? onDeleteProject;
  final Function(Project)? onEditProject;
  final Function(Project)? onUploadProject;
  final Function(Project)? onUpdateProject;
  final Function(Project)? onDeleteCloudProject;

  const _CosmicPopupMenu({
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
    return PopupMenuButton<String>(
      icon: Icon(
        Feather.more_vertical,
        size: 17,
        color: CosmicProjectCard._text.withValues(alpha: 0.78),
      ),
      style: IconButton.styleFrom(
        padding: EdgeInsets.zero,
        minimumSize: const Size(24, 24),
      ),
      itemBuilder: (_) => [
        PopupMenuItem(
          value: 'rename',
          child: Row(
            children: [
              const Icon(Feather.edit_2, size: 16),
              const SizedBox(width: 8),
              Text(Strings.of(context).rename),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'edit',
          child: Row(
            children: [
              const Icon(Feather.edit, size: 16),
              const SizedBox(width: 8),
              Text(Strings.of(context).edit),
            ],
          ),
        ),
        if (project.isCloudSynced)
          const PopupMenuItem(
            value: 'update',
            child: Row(
              children: [
                Icon(Feather.upload_cloud, size: 16),
                SizedBox(width: 8),
                Text('Resync'),
              ],
            ),
          )
        else if (project.remoteId == null)
          const PopupMenuItem(
            value: 'upload',
            child: Row(
              children: [
                Icon(Feather.upload, size: 16),
                SizedBox(width: 8),
                Text('Sync to cloud'),
              ],
            ),
          ),
        const PopupMenuDivider(),
        PopupMenuItem(
          value: 'delete',
          child: Row(
            children: [
              Icon(Feather.trash_2, size: 16, color: Theme.of(context).colorScheme.error),
              const SizedBox(width: 8),
              Text(
                Strings.of(context).delete,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
          ),
        ),
      ],
      onSelected: (value) {
        switch (value) {
          case 'edit':
            onTapProject?.call(project);
          case 'rename':
            showDialog(
              context: context,
              builder: (_) => RenameProjectDialog(
                onRename: (name) => onEditProject?.call(
                  project.copyWith(name: name),
                ),
              ),
            );
          case 'upload':
            onUploadProject?.call(project);
          case 'update':
            onUpdateProject?.call(project);
          case 'delete':
            onDeleteProject?.call(project);
        }
      },
    );
  }
}

class _ShellStar {
  final double nx;
  final double ny;
  final double radius;
  final double phase;

  const _ShellStar(this.nx, this.ny, this.radius, this.phase);
}

class _CosmicShellPainter extends CustomPainter {
  final double progress;
  final bool isHovered;

  const _CosmicShellPainter({
    required this.progress,
    required this.isHovered,
  });

  // Precomputed once — zero per-frame Random allocation.
  static final List<_ShellStar> _stars = List.unmodifiable(
    List.generate(18, (i) {
      final rng = math.Random(101 + i * 37);
      return _ShellStar(
        rng.nextDouble(),
        rng.nextDouble(),
        0.55 + rng.nextDouble() * 1.1,
        rng.nextDouble() * math.pi * 2.0,
      );
    }),
  );

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;

    final nebula = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          const Color(0xFFFF7847).withValues(alpha: isHovered ? 0.11 : 0.06),
          const Color(0xFF7A6BFF).withValues(alpha: isHovered ? 0.08 : 0.05),
          const Color(0xFF00D9FF).withValues(alpha: isHovered ? 0.11 : 0.06),
        ],
      ).createShader(rect);
    canvas.drawRect(rect, nebula);

    // Subtle orbital arc sheen tucked in the card's bottom-right shell corner
    final arcPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9
      ..color = const Color(0xFF00D9FF).withValues(alpha: isHovered ? 0.22 : 0.10);
    canvas.drawCircle(
      Offset(size.width * 0.96, size.height * 0.96),
      size.shortestSide * 0.34,
      arcPaint,
    );

    final starPaint = Paint()..style = PaintingStyle.fill;
    for (final s in _stars) {
      final twinkle = 0.5 + 0.5 * math.sin(progress * 2 * math.pi + s.phase);
      starPaint.color = Color.lerp(
        const Color(0xFFFF7847).withValues(alpha: 0.16),
        const Color(0xFF00D9FF).withValues(alpha: isHovered ? 0.32 : 0.20),
        twinkle,
      )!;
      canvas.drawCircle(
        Offset(s.nx * size.width, s.ny * size.height),
        s.radius,
        starPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _CosmicShellPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.isHovered != isHovered;
  }
}
