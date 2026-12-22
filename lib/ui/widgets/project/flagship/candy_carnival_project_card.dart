import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_vector_icons/flutter_vector_icons.dart';
import 'package:picell/data.dart';

import '../../../../core.dart';
import '../../../../l10n/strings.dart';
import '../../dialogs/rename_project_dialog.dart';
import '../project_thumbnail.dart';

/// CandyCarnival flagship card.
///
/// Features a gap-free diagonal candy-cane border (smoothly animated on hover),
/// high-contrast confectionery frosting pills (WCAG AA+), symmetric layout,
/// unobstructed pixel-art thumbnail framing, and tactile InkWell ripples.
class CandyCarnivalProjectCard extends HookWidget {
  final Project project;
  final Function(Project)? onTapProject;
  final Function(Project)? onDeleteProject;
  final Function(Project)? onEditProject;
  final Function(Project)? onUploadProject;
  final Function(Project)? onUpdateProject;
  final Function(Project)? onDeleteCloudProject;

  const CandyCarnivalProjectCard({
    super.key,
    required this.project,
    this.onTapProject,
    this.onDeleteProject,
    this.onEditProject,
    this.onUploadProject,
    this.onUpdateProject,
    this.onDeleteCloudProject,
  });

  // Publicly inspectable WCAG AA+ confectionery chip pairs for contrast tests.
  static const chipBerryInk = Color(0xFFC71F6A);
  static const chipBerryBg = Color(0xFFFFE8F3);
  static const chipMintInk = Color(0xFF0B7470);
  static const chipMintBg = Color(0xFFE0F8F5);
  static const chipGrapeInk = Color(0xFF6B3FA0);
  static const chipGrapeBg = Color(0xFFF0E8FF);
  static const chipCaramelInk = Color(0xFF8F4E00);
  static const chipCaramelBg = Color(0xFFFFF2CC);

  static const _stripePink = Color(0xFFFF6EB4);
  static const _stripeMint = Color(0xFF3CD5C8);
  static const _stripeCream = Color(0xFFFFF6EE);
  static const _surfaceTop = Color(0xFFFFFFFF);
  static const _surfaceBottom = Color(0xFFFFFAF6);
  static const _frameBorder = Color(0xFFF1D6E3);

  @override
  Widget build(BuildContext context) {
    final hovered = useState(false);
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final stripeAnim = useAnimationController(
      duration: const Duration(milliseconds: 2000),
    );

    useEffect(() {
      if (hovered.value && !reducedMotion) {
        stripeAnim.repeat();
      } else {
        stripeAnim.stop();
        stripeAnim.value = 0;
      }
      return null;
    }, [hovered.value, reducedMotion]);

    final sprinkles = useMemoized(() {
      final rng = math.Random(project.id.hashCode ^ 0xCA4D);
      const colors = [Color(0xFFFF6EB4), Color(0xFF3CD5C8), Color(0xFFFFCA58), Color(0xFFAE8CFF)];
      return List.generate(
        5,
        (i) => _HeaderSprinkle(
          x: 0.10 + i * 0.19 + rng.nextDouble() * 0.06,
          y: 0.18 + rng.nextDouble() * 0.55,
          angle: rng.nextDouble() * math.pi,
          color: colors[i % colors.length],
        ),
      );
    }, [project.id]);

    return MouseRegion(
      onEnter: (_) => hovered.value = true,
      onExit: (_) => hovered.value = false,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOutCubic,
        transform: Matrix4.translationValues(0, hovered.value && !reducedMotion ? -2.5 : 0, 0),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: chipBerryInk.withValues(alpha: hovered.value ? 0.22 : 0.10),
              blurRadius: hovered.value ? 18 : 10,
              offset: Offset(0, hovered.value ? 5 : 3),
            ),
          ],
        ),
        child: AnimatedBuilder(
          animation: stripeAnim,
          builder: (context, child) {
            return CustomPaint(
              painter: _DiagonalCandyBorderPainter(
                progress: stripeAnim.value,
                hovered: hovered.value,
                colorA: _stripePink,
                colorB: _stripeMint,
                colorC: _stripeCream,
                radius: 20,
              ),
              child: Padding(
                padding: const EdgeInsets.all(2.2),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(17.8),
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [_surfaceTop, _surfaceBottom],
                    ),
                  ),
                  child: child,
                ),
              ),
            );
          },
          child: _CardBody(
            project: project,
            hovered: hovered.value,
            sprinkles: sprinkles,
            frameBorder: _frameBorder,
            onTapProject: onTapProject,
            onEditProject: onEditProject,
            onDeleteProject: onDeleteProject,
            onUploadProject: onUploadProject,
            onUpdateProject: onUpdateProject,
            onDeleteCloudProject: onDeleteCloudProject,
          ),
        ),
      ),
    );
  }
}

class _CardBody extends StatelessWidget {
  final Project project;
  final bool hovered;
  final List<_HeaderSprinkle> sprinkles;
  final Color frameBorder;
  final Function(Project)? onTapProject;
  final Function(Project)? onEditProject;
  final Function(Project)? onDeleteProject;
  final Function(Project)? onUploadProject;
  final Function(Project)? onUpdateProject;
  final Function(Project)? onDeleteCloudProject;

  const _CardBody({
    required this.project,
    required this.hovered,
    required this.sprinkles,
    required this.frameBorder,
    this.onTapProject,
    this.onEditProject,
    this.onDeleteProject,
    this.onUploadProject,
    this.onUpdateProject,
    this.onDeleteCloudProject,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(17.8),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        borderRadius: BorderRadius.circular(17.8),
        splashColor: CandyCarnivalProjectCard.chipBerryInk.withValues(alpha: 0.14),
        highlightColor: CandyCarnivalProjectCard.chipBerryBg.withValues(alpha: 0.5),
        onTap: () => onTapProject?.call(project),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Header with subtle background sprinkles (keeps artwork clean) ─
              Stack(
                children: [
                  Positioned.fill(
                    child: IgnorePointer(
                      child: CustomPaint(painter: _HeaderSprinklesPainter(sprinkles: sprinkles)),
                    ),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: ShaderMask(
                          shaderCallback: (bounds) => const LinearGradient(
                            colors: [
                              Color(0xFFD62472),
                              Color(0xFF7B3FC4),
                              Color(0xFF0E807C),
                            ],
                          ).createShader(bounds),
                          child: Text(
                            project.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.white, // masked by high-contrast gradient
                              fontSize: MediaQuery.sizeOf(context).adaptiveValue(
                                12.5,
                                {ScreenSize.md: 14.0, ScreenSize.lg: 15.0},
                              ),
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.25,
                            ),
                          ),
                        ),
                      ),
                      PopupMenuButton<String>(
                        icon: const Icon(
                          Feather.more_vertical,
                          size: 17,
                          color: CandyCarnivalProjectCard.chipBerryInk,
                        ),
                        style: IconButton.styleFrom(
                          padding: EdgeInsets.zero,
                          minimumSize: const Size(24, 24),
                        ),
                        itemBuilder: (_) => _buildMenuItems(context),
                        onSelected: (v) => _handle(context, v),
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 10),

              // ── Unobstructed framed pixel-art thumbnail ───────────────────
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(13),
                  border: Border.all(
                    color: hovered ? CandyCarnivalProjectCard.chipBerryInk.withValues(alpha: 0.35) : frameBorder,
                    width: 1.2,
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: AspectRatio(
                  aspectRatio: project.width / project.height,
                  child: ProjectThumbnailWidget(project: project),
                ),
              ),

              const SizedBox(height: 10),

              // ── High-contrast confectionery frosting pills ────────────────
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  _CandyChip(
                    label: '${project.width}×${project.height}',
                    icon: Feather.grid,
                    ink: CandyCarnivalProjectCard.chipBerryInk,
                    fill: CandyCarnivalProjectCard.chipBerryBg,
                  ),
                  _CandyChip(
                    label: _formatLastEdited(context, project.editedAt),
                    icon: Feather.clock,
                    ink: CandyCarnivalProjectCard.chipMintInk,
                    fill: CandyCarnivalProjectCard.chipMintBg,
                  ),
                  if (project.frames.length > 1)
                    _CandyChip(
                      label: '${project.frames.length}F',
                      icon: Feather.film,
                      ink: CandyCarnivalProjectCard.chipGrapeInk,
                      fill: CandyCarnivalProjectCard.chipGrapeBg,
                    ),
                  if (project.isCloudSynced)
                    const _CandyChip(
                      label: 'SYNC',
                      icon: Feather.cloud,
                      ink: CandyCarnivalProjectCard.chipCaramelInk,
                      fill: CandyCarnivalProjectCard.chipCaramelBg,
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<PopupMenuEntry<String>> _buildMenuItems(BuildContext context) {
    final errorColor = Theme.of(context).colorScheme.error;
    return [
      PopupMenuItem(
        value: 'rename',
        child: Row(children: [
          const Icon(Feather.edit_2, size: 16),
          const SizedBox(width: 8),
          Text(Strings.of(context).rename),
        ]),
      ),
      PopupMenuItem(
        value: 'edit',
        child: Row(children: [
          const Icon(Feather.edit, size: 16),
          const SizedBox(width: 8),
          Text(Strings.of(context).edit),
        ]),
      ),
      if (project.isCloudSynced)
        const PopupMenuItem(
          value: 'update',
          child: Row(children: [
            Icon(Feather.upload_cloud, size: 16),
            SizedBox(width: 8),
            Text('Resync'),
          ]),
        )
      else if (project.remoteId == null)
        const PopupMenuItem(
          value: 'upload',
          child: Row(children: [
            Icon(Feather.upload, size: 16),
            SizedBox(width: 8),
            Text('Sync to cloud'),
          ]),
        ),
      const PopupMenuDivider(),
      PopupMenuItem(
        value: 'delete',
        child: Row(children: [
          Icon(Feather.trash_2, size: 16, color: errorColor),
          const SizedBox(width: 8),
          Text(Strings.of(context).delete, style: TextStyle(color: errorColor)),
        ]),
      ),
    ];
  }

  void _handle(BuildContext context, String value) {
    switch (value) {
      case 'edit':
        onTapProject?.call(project);
      case 'rename':
        showDialog(
          context: context,
          builder: (_) => RenameProjectDialog(
            onRename: (name) => onEditProject?.call(project.copyWith(name: name)),
          ),
        );
      case 'delete':
        onDeleteProject?.call(project);
      case 'upload':
        onUploadProject?.call(project);
      case 'update':
        onUpdateProject?.call(project);
    }
  }

  String _formatLastEdited(BuildContext context, DateTime lastEdited) {
    final diff = DateTime.now().difference(lastEdited);
    if (diff.inDays > 0) return '${diff.inDays}d';
    if (diff.inHours > 0) return '${diff.inHours}h';
    if (diff.inMinutes > 0) return '${diff.inMinutes}m';
    return Strings.of(context).justNow;
  }
}

// ── Sub-widgets & Painters ───────────────────────────────────────────────────

class _CandyChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color ink;
  final Color fill;

  const _CandyChip({
    required this.label,
    required this.icon,
    required this.ink,
    required this.fill,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(50),
        border: Border.all(color: ink.withValues(alpha: 0.24)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 10, color: ink),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: ink,
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.25,
            ),
          ),
        ],
      ),
    );
  }
}

class _HeaderSprinkle {
  final double x;
  final double y;
  final double angle;
  final Color color;

  const _HeaderSprinkle({
    required this.x,
    required this.y,
    required this.angle,
    required this.color,
  });
}

class _HeaderSprinklesPainter extends CustomPainter {
  final List<_HeaderSprinkle> sprinkles;
  const _HeaderSprinklesPainter({required this.sprinkles});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    for (final s in sprinkles) {
      paint.color = s.color.withValues(alpha: 0.24);
      canvas.save();
      canvas.translate(s.x * size.width, s.y * size.height);
      canvas.rotate(s.angle);
      canvas.drawRRect(
        RRect.fromRectAndRadius(const Rect.fromLTWH(-4, -1.5, 8, 3), const Radius.circular(2)),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_HeaderSprinklesPainter old) => old.sprinkles != sprinkles;
}

/// Gap-free diagonal candy-cane border using a repeating linear shader
/// (zero `computeMetrics` / `extractPath` per-frame overhead).
class _DiagonalCandyBorderPainter extends CustomPainter {
  final double progress;
  final bool hovered;
  final Color colorA;
  final Color colorB;
  final Color colorC;
  final double radius;

  const _DiagonalCandyBorderPainter({
    required this.progress,
    required this.hovered,
    required this.colorA,
    required this.colorB,
    required this.colorC,
    required this.radius,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    const period = 24.0;
    final shift = progress * period;
    final alpha = hovered ? 0.95 : 0.65;

    final shader = ui.Gradient.linear(
      Offset(shift, shift),
      Offset(shift + period, shift + period),
      [
        colorA.withValues(alpha: alpha),
        colorA.withValues(alpha: alpha),
        colorC.withValues(alpha: alpha),
        colorC.withValues(alpha: alpha),
        colorB.withValues(alpha: alpha),
        colorB.withValues(alpha: alpha),
        colorC.withValues(alpha: alpha),
        colorC.withValues(alpha: alpha),
      ],
      const [0.0, 0.34, 0.34, 0.50, 0.50, 0.84, 0.84, 1.0],
      TileMode.repeated,
    );

    final rrect = RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius));
    canvas.drawRRect(rrect, Paint()..shader = shader);
  }

  @override
  bool shouldRepaint(_DiagonalCandyBorderPainter old) =>
      old.progress != progress || old.hovered != hovered;
}
