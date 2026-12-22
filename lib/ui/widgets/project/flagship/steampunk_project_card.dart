import 'package:picell/app/theme/atelier.dart';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:picell/data.dart';

import '../../../../core.dart';
import '../../../../l10n/strings.dart';
import '../project_menu_button.dart';
import '../project_thumbnail.dart';

/// Steampunk flagship card.
/// Features: dark copper bg, rivet corners, brass name plate,
/// animated steam puffs on hover, gear accent next to name.
class SteampunkProjectCard extends HookWidget {
  final Project project;
  final Function(Project)? onTapProject;
  final Function(Project)? onDeleteProject;
  final Function(Project)? onEditProject;
  final Function(Project)? onUploadProject;
  final Function(Project)? onUpdateProject;
  final Function(Project)? onDeleteCloudProject;

  const SteampunkProjectCard({
    super.key,
    required this.project,
    this.onTapProject,
    this.onDeleteProject,
    this.onEditProject,
    this.onUploadProject,
    this.onUpdateProject,
    this.onDeleteCloudProject,
  });

  static const _copper = Atelier.brass;

  @override
  Widget build(BuildContext context) {
    final pressed = useState(false);
    useValueListenable(Atelier.motion);
    final moves = context.workshopMoves;
    final steamController = useAnimationController(
      duration: const Duration(milliseconds: 2000),
    );
    final hoverController = useAnimationController(
      duration: const Duration(milliseconds: 200),
    );

    useEffect(() {
      if (!moves) {
        steamController.reset();
        hoverController.reset();
      }
      return null;
    }, [moves]);
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) {
        if (!moves) return;
        hoverController.forward();
        steamController.repeat();
      },
      onExit: (_) {
        hoverController.reverse();
        steamController.stop();
        steamController.reset();
      },
      child: AnimatedBuilder(
        animation: hoverController,
        builder: (context, child) {
          return AnimatedScale(
              scale: moves && pressed.value ? .98 : 1,
              duration: Duration(milliseconds: moves ? 120 : 0),
              child: Transform.translate(
                  offset: Offset(0, -3 * hoverController.value),
                  child: DecoratedBox(
                    decoration: Atelier.plate(radius: 8).copyWith(
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: _copper, width: 2.0),
                      boxShadow: [
                        BoxShadow(
                          color: _copper.withValues(alpha: 0.2 + hoverController.value * 0.25),
                          blurRadius: 10 + hoverController.value * 8,
                          spreadRadius: 1,
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(5),
                      child: CustomPaint(
                        painter: const WorkshopFinish(leather: true),
                        child: Material(color: Colors.transparent, child: child),
                      ),
                    ),
                  )));
        },
        child: InkWell(
          borderRadius: BorderRadius.circular(5),
          splashColor: _copper.withValues(alpha: 0.18),
          highlightColor: _copper.withValues(alpha: 0.08),
          onHighlightChanged: (v) => pressed.value = v,
          onTap: () => onTapProject?.call(project),
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.all(7),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── Brass name plate ─────────────────────────────────────
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: Atelier.plate(gold: true, radius: 3),
                      child: Row(
                        children: [
                          // Gear icon
                          RotationTransition(
                              turns: steamController,
                              child: CustomPaint(size: const Size(14, 14), painter: _GearPainter(color: Atelier.iron))),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              project.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Atelier.iron,
                                fontSize: MediaQuery.sizeOf(context).adaptiveValue(
                                  11.0,
                                  {ScreenSize.md: 13.0, ScreenSize.lg: 14.0},
                                ),
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.2,
                              ),
                            ),
                          ),
                          if (project.isCloudSynced)
                            TweenAnimationBuilder<double>(
                                tween: Tween(begin: moves ? 0 : 1, end: 1),
                                duration: Duration(milliseconds: moves ? 240 : 0),
                                builder: (_, v, child) => DecoratedBox(
                                    decoration: BoxDecoration(
                                        color: Atelier.iron,
                                        borderRadius: BorderRadius.circular(4),
                                        boxShadow: [
                                          BoxShadow(color: Atelier.teal.withValues(alpha: 1 - v), blurRadius: 6)
                                        ]),
                                    child: child),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                                  decoration: BoxDecoration(
                                    border: Border.all(color: _copper.withValues(alpha: 0.5)),
                                    borderRadius: BorderRadius.circular(2),
                                  ),
                                  child: const Text(
                                    'SYNC',
                                    style: TextStyle(
                                      color: Atelier.teal,
                                      fontSize: 8,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                )),
                          ProjectMenuButton(
                            project: project,
                            onTapProject: onTapProject,
                            onDeleteProject: onDeleteProject,
                            onEditProject: onEditProject,
                            onUploadProject: onUploadProject,
                            onUpdateProject: onUpdateProject,
                            onDeleteCloudProject: onDeleteCloudProject,
                            iconSize: 16,
                            buttonSize: 22,
                            iconColor: Atelier.iron,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 8),

                    // ── Thumbnail with rivet corners ─────────────────────────
                    Stack(
                      children: [
                        AspectRatio(
                          aspectRatio: project.width / project.height,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(3),
                              border: Border.all(color: _copper.withValues(alpha: 0.5), width: 1.5),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(2),
                              child: ProjectThumbnailWidget(project: project),
                            ),
                          ),
                        ),
                        // Rivets at corners
                        ..._rivetPositions.map(
                          (pos) => Positioned(
                            top: pos[0],
                            left: pos[1],
                            right: pos[2],
                            bottom: pos[3],
                            child: const _Rivet(color: _copper),
                          ),
                        ),
                        // Steam puffs (animated on hover)
                        Positioned(
                          top: 4,
                          left: 8,
                          child: AnimatedBuilder(
                            animation: steamController,
                            builder: (_, __) => CustomPaint(
                              size: const Size(30, 20),
                              painter: SteamPainter(progress: steamController.value),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 8),

                    // ── Info chips ──────────────────────────────────────────
                    FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _BrassChip(
                              label: '${project.width}×${project.height}',
                            ),
                            const SizedBox(width: 6),
                            _BrassChip(
                              label: project.frames.length > 1
                                  ? '▶ ${project.frames.length.toString().padLeft(2, '0')}  ·  ${_formatLastEdited(context, project.editedAt)}'
                                  : _formatLastEdited(context, project.editedAt),
                            ),
                          ],
                        )),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static const _rivetPositions = [
    [3.0, 3.0, null, null], // top-left
    [3.0, null, 3.0, null], // top-right
    [null, 3.0, null, 3.0], // bottom-left
    [null, null, 3.0, 3.0], // bottom-right
  ];

  String _formatLastEdited(BuildContext context, DateTime lastEdited) {
    final diff = DateTime.now().difference(lastEdited);
    if (diff.inDays > 0) return '${diff.inDays}d';
    if (diff.inHours > 0) return '${diff.inHours}h';
    if (diff.inMinutes > 0) return '${diff.inMinutes}m';
    return Strings.of(context).justNow;
  }
}

// ── Sub-widgets ──────────────────────────────────────────────────────────────

class _Rivet extends StatelessWidget {
  final Color color;
  const _Rivet({required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 7,
      height: 7,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.5),
            blurRadius: 2,
            spreadRadius: 0.5,
          ),
        ],
      ),
      child: Transform.rotate(
        angle: -.7,
        child: const Center(child: SizedBox(width: 5, height: 1, child: ColoredBox(color: Atelier.iron))),
      ),
    );
  }
}

class _BrassChip extends StatelessWidget {
  final String label;
  const _BrassChip({required this.label});

  static const _copper = Atelier.paper;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        border: Border.all(color: _copper.withValues(alpha: 0.5)),
        borderRadius: BorderRadius.circular(3),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: _copper.withValues(alpha: 0.9),
          fontSize: 10,
          letterSpacing: 0.4,
        ),
      ),
    );
  }
}

class _GearPainter extends CustomPainter {
  final Color color;
  _GearPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    final center = Offset(size.width / 2, size.height / 2);
    final outerR = size.width * 0.45;
    final innerR = size.width * 0.28;
    const teeth = 8;

    final path = Path();
    for (int i = 0; i < teeth; i++) {
      final angleOuter = (i / teeth) * 2 * math.pi;
      final angleInner = ((i + 0.5) / teeth) * 2 * math.pi;
      final outer = center + Offset(math.cos(angleOuter) * outerR, math.sin(angleOuter) * outerR);
      final inner = center + Offset(math.cos(angleInner) * innerR, math.sin(angleInner) * innerR);
      if (i == 0) {
        path.moveTo(outer.dx, outer.dy);
      } else {
        path.lineTo(outer.dx, outer.dy);
      }
      path.lineTo(inner.dx, inner.dy);
    }
    path.close();
    canvas.drawPath(path, paint);
    canvas.drawCircle(center, innerR * 0.5, paint);
  }

  @override
  bool shouldRepaint(_) => false;
}
