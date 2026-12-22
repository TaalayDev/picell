import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_vector_icons/flutter_vector_icons.dart';
import 'package:picell/data.dart';

import '../../../../core.dart';
import '../../../../l10n/strings.dart';
import '../project_menu_button.dart';
import '../project_thumbnail.dart';

/// Coral Reef flagship card — Sunlit Tropical Lagoon & Sea-Glass Plate.
/// Features: luminous seafoam pearl plate, caustic top water sheen + delicate
/// corner coral/bubble accents, swaying coral-branch header emblem on hover,
/// unobscured aqua-bezel thumbnail, ocean-wave hairline divider, and WCAG AA+ chips.
class CoralReefProjectCard extends HookWidget {
  final Project project;
  final Function(Project)? onTapProject;
  final Function(Project)? onDeleteProject;
  final Function(Project)? onEditProject;
  final Function(Project)? onUploadProject;
  final Function(Project)? onUpdateProject;
  final Function(Project)? onDeleteCloudProject;

  const CoralReefProjectCard({
    super.key,
    required this.project,
    this.onTapProject,
    this.onDeleteProject,
    this.onEditProject,
    this.onUploadProject,
    this.onUpdateProject,
    this.onDeleteCloudProject,
  });

  static const _pearlTop = Color(0xFFF7FEFE);
  static const _pearlBottom = Color(0xFFE4F6F8);
  static const _coral = Color(0xFFBD3B23);
  static const _coralBright = Color(0xFFFF7F50);
  static const _lagoon = Color(0xFF0E6F78);
  static const _turquoise = Color(0xFF2EC4B6);
  static const _kelp = Color(0xFF3AA87A);
  static const _abyssInk = Color(0xFF0B3A42);
  static const _reefMuted = Color(0xFF255D66);
  static const _rimRest = Color(0xFFB2DCE1);

  // WCAG AA+ Lagoon chip & sync pill tokens (>= 6.5:1)
  static const syncPillBg = Color(0xFFD3F1F4);
  static const syncPillInk = Color(0xFF0A4D56);
  static const chipCoralBg = Color(0xFFFDE7E1);
  static const chipCoralInk = Color(0xFF962916);
  static const chipLagoonBg = Color(0xFFDCF3F5);
  static const chipLagoonInk = Color(0xFF124C54);
  static const chipKelpBg = Color(0xFFDBF3E8);
  static const chipKelpInk = Color(0xFF15563B);

  @override
  Widget build(BuildContext context) {
    final hovered = useState(false);
    final pressed = useState(false);
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final swayController = useAnimationController(
      duration: const Duration(milliseconds: 2400),
    );

    useEffect(() {
      if (hovered.value && !reducedMotion) {
        swayController.repeat();
      } else {
        swayController.stop();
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
                ? Matrix4.translationValues(0.0, -2.5, 0.0)
                : Matrix4.identity(),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [_pearlTop, _pearlBottom],
          ),
          border: Border.all(
            color: isHovered ? _lagoon : _rimRest,
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: _lagoon.withValues(
                alpha: isPressed
                    ? 0.06
                    : isHovered
                        ? 0.20
                        : 0.08,
              ),
              blurRadius: isPressed
                  ? 4
                  : isHovered
                      ? 16
                      : 7,
              offset: Offset(0, isPressed ? 1 : (isHovered ? 4 : 2)),
            ),
            if (isHovered)
              BoxShadow(
                color: _coralBright.withValues(alpha: 0.12),
                blurRadius: 12,
              ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(14.8),
          child: Stack(
            children: [
              // Subtle caustic top sheen + delicate corner pearl bubbles & coral sprig
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: _SeaGlassReefCornerPainter(
                      isHovered: isHovered,
                      turquoise: _turquoise,
                      coral: _coralBright,
                    ),
                  ),
                ),
              ),
              Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(14.8),
                  splashColor: _turquoise.withValues(alpha: 0.16),
                  highlightColor: _coralBright.withValues(alpha: 0.08),
                  hoverColor: Colors.transparent,
                  onHighlightChanged: (active) => pressed.value = active,
                  onTap: () => onTapProject?.call(project),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ── Lagoon Header ───────────────────────────────────
                        Row(
                          children: [
                            SizedBox(
                              width: 16,
                              height: 16,
                              child: AnimatedBuilder(
                                animation: swayController,
                                builder: (_, __) => CustomPaint(
                                  painter: _CoralBranchEmblemPainter(
                                    progress: swayController.value,
                                    isHovered: isHovered,
                                    coral: _coral,
                                    turquoise: _turquoise,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 5),
                            Expanded(
                              child: Text(
                                project.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: _abyssInk,
                                  fontSize: MediaQuery.sizeOf(context).adaptiveValue(
                                    12.0,
                                    {ScreenSize.md: 13.5, ScreenSize.lg: 14.5},
                                  ),
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.25,
                                ),
                              ),
                            ),
                            if (project.isCloudSynced)
                              Container(
                                margin: const EdgeInsets.only(left: 3, right: 1),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 5,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: syncPillBg,
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(
                                    color: _lagoon.withValues(alpha: 0.40),
                                    width: 0.85,
                                  ),
                                ),
                                child: const Text(
                                  '≈ SYNC',
                                  style: TextStyle(
                                    color: syncPillInk,
                                    fontSize: 8.0,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.4,
                                  ),
                                ),
                              ),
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
                              iconColor: _reefMuted,
                            ),
                          ],
                        ),

                        const SizedBox(height: 10),

                        // ── Unobscured Sea-Glass Thumbnail ──────────────────
                        DecoratedBox(
                          decoration: BoxDecoration(
                            color: const Color(0xFFF2FCFD),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: isHovered
                                  ? _turquoise.withValues(alpha: 0.80)
                                  : _rimRest,
                              width: 1.0,
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(2.5),
                            child: AspectRatio(
                              aspectRatio: project.width / project.height,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: ProjectThumbnailWidget(project: project),
                              ),
                            ),
                          ),
                        ),

                        // ── Turquoise-to-Coral Wave Divider ─────────────────
                        const SizedBox(height: 9),
                        SizedBox(
                          height: 6,
                          width: double.infinity,
                          child: CustomPaint(
                            painter: _LagoonWaveDividerPainter(
                              isHovered: isHovered,
                              turquoise: _turquoise,
                              coral: _coralBright,
                              kelp: _kelp,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),

                        // ── Reef Metadata Chips ─────────────────────────────
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            _ReefChip(
                              icon: Feather.grid,
                              label: '${project.width}×${project.height}',
                              background: chipCoralBg,
                              foreground: chipCoralInk,
                              borderColor: _coral.withValues(alpha: 0.30),
                            ),
                            _ReefChip(
                              icon: Feather.clock,
                              label: _formatLastEdited(context, project.editedAt),
                              background: chipLagoonBg,
                              foreground: chipLagoonInk,
                              borderColor: _rimRest,
                            ),
                            if (project.frames.length > 1)
                              _ReefChip(
                                icon: Feather.film,
                                label: '${project.frames.length}F',
                                background: chipKelpBg,
                                foreground: chipKelpInk,
                                borderColor: _kelp.withValues(alpha: 0.36),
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

  String _formatLastEdited(BuildContext context, DateTime lastEdited) {
    final diff = DateTime.now().difference(lastEdited);
    if (diff.inDays > 0) return '${diff.inDays}d';
    if (diff.inHours > 0) return '${diff.inHours}h';
    if (diff.inMinutes > 0) return '${diff.inMinutes}m';
    return Strings.of(context).justNow;
  }
}

class _ReefChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color background;
  final Color foreground;
  final Color borderColor;

  const _ReefChip({
    required this.icon,
    required this.label,
    required this.background,
    required this.foreground,
    required this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3.5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: borderColor, width: 0.85),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 10, color: foreground),
          const SizedBox(width: 4),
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
    );
  }
}

class _SeaGlassReefCornerPainter extends CustomPainter {
  final bool isHovered;
  final Color turquoise;
  final Color coral;

  const _SeaGlassReefCornerPainter({
    required this.isHovered,
    required this.turquoise,
    required this.coral,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Soft sunlit caustic glow at top-right & coral warmth at bottom-left
    final trWash = Paint()
      ..shader = RadialGradient(
        colors: [
          turquoise.withValues(alpha: isHovered ? 0.16 : 0.08),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: Offset(size.width, 0), radius: 58));
    canvas.drawCircle(Offset(size.width, 0), 58, trWash);

    final blWash = Paint()
      ..shader = RadialGradient(
        colors: [
          coral.withValues(alpha: isHovered ? 0.12 : 0.06),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: Offset(0, size.height), radius: 52));
    canvas.drawCircle(Offset(0, size.height), 52, blWash);

    // Subtle rising pearl bubbles in top-right outer margin
    final bubbleStroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.85
      ..color = turquoise.withValues(alpha: isHovered ? 0.55 : 0.30);
    canvas.drawCircle(Offset(size.width - 9, 9), 2.4, bubbleStroke);
    canvas.drawCircle(Offset(size.width - 15, 6), 1.4, bubbleStroke);
    canvas.drawCircle(Offset(10, size.height - 9), 2.0, bubbleStroke);
  }

  @override
  bool shouldRepaint(covariant _SeaGlassReefCornerPainter oldDelegate) =>
      oldDelegate.isHovered != isHovered;
}

class _CoralBranchEmblemPainter extends CustomPainter {
  final double progress;
  final bool isHovered;
  final Color coral;
  final Color turquoise;

  const _CoralBranchEmblemPainter({
    required this.progress,
    required this.isHovered,
    required this.coral,
    required this.turquoise,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final sway = isHovered ? math.sin(progress * math.pi * 2.0) * 1.1 : 0.0;
    final stem = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 1.65
      ..color = coral;

    final base = Offset(size.width * 0.5, size.height * 0.88);
    final mid = Offset(size.width * 0.5 + sway * 0.4, size.height * 0.46);
    final top = Offset(size.width * 0.5 + sway, size.height * 0.14);
    final leftTip = Offset(size.width * 0.18 + sway * 0.7, size.height * 0.28);
    final rightTip = Offset(size.width * 0.82 + sway * 0.7, size.height * 0.34);

    canvas.drawLine(base, mid, stem);
    canvas.drawLine(mid, top, stem);
    canvas.drawLine(mid, leftTip, stem);
    canvas.drawLine(Offset(size.width * 0.5 + sway * 0.25, size.height * 0.62), rightTip, stem);

    // Tiny turquoise pearl bubble beside the coral branch
    canvas.drawCircle(
      Offset(size.width * 0.84, size.height * 0.16),
      1.6,
      Paint()..color = turquoise.withValues(alpha: isHovered ? 0.95 : 0.70),
    );
  }

  @override
  bool shouldRepaint(covariant _CoralBranchEmblemPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.isHovered != isHovered;
}

class _LagoonWaveDividerPainter extends CustomPainter {
  final bool isHovered;
  final Color turquoise;
  final Color coral;
  final Color kelp;

  const _LagoonWaveDividerPainter({
    required this.isHovered,
    required this.turquoise,
    required this.coral,
    required this.kelp,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0) return;
    final cy = size.height * 0.5;
    final path = Path()..moveTo(2, cy);
    for (var x = 2.0; x <= size.width - 2.0; x += 4.0) {
      final y = cy + math.sin((x / 20.0) * math.pi * 2.0) * 1.4;
      path.lineTo(x, y);
    }

    final alpha = isHovered ? 0.82 : 0.48;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.05
      ..strokeCap = StrokeCap.round
      ..shader = LinearGradient(
        colors: [
          turquoise.withValues(alpha: alpha),
          kelp.withValues(alpha: alpha),
          coral.withValues(alpha: alpha),
          turquoise.withValues(alpha: alpha),
        ],
      ).createShader(Offset.zero & size);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _LagoonWaveDividerPainter oldDelegate) =>
      oldDelegate.isHovered != isHovered;
}
