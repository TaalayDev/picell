import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_vector_icons/flutter_vector_icons.dart';
import 'package:picell/data.dart';

import '../../../../core.dart';
import '../../../../l10n/strings.dart';
import '../project_menu_button.dart';
import '../project_thumbnail.dart';

/// Toxic Waste flagship card — Armored Bio-Containment Lab & Isotope Tile.
/// Features: deep lab-steel plate, subtle diagonal caution-stripe corner
/// detail & radioactive hover glow, rotating biohazard trefoil header emblem,
/// unobscured containment-bezel thumbnail, industrial hazard-chevron divider,
/// and WCAG AAA bio-lab chips.
class ToxicWasteProjectCard extends HookWidget {
  final Project project;
  final Function(Project)? onTapProject;
  final Function(Project)? onDeleteProject;
  final Function(Project)? onEditProject;
  final Function(Project)? onUploadProject;
  final Function(Project)? onUpdateProject;
  final Function(Project)? onDeleteCloudProject;

  const ToxicWasteProjectCard({
    super.key,
    required this.project,
    this.onTapProject,
    this.onDeleteProject,
    this.onEditProject,
    this.onUploadProject,
    this.onUpdateProject,
    this.onDeleteCloudProject,
  });

  static const _steelTop = Color(0xFF15201A);
  static const _steelBottom = Color(0xFF0E1612);
  static const _acidLime = Color(0xFF6CFF52);
  static const _cautionYellow = Color(0xFFF5E24B);
  static const _phosphorMist = Color(0xFFECF7EC);
  static const _acidSlate = Color(0xFFA9C7AC);
  static const _rimRest = Color(0xFF2E4537);

  // WCAG AAA Bio-Containment chip & sync pill tokens (>= 11.0:1)
  static const syncPillBg = Color(0xFF2B270B);
  static const syncPillInk = Color(0xFFFAF082);
  static const chipAcidBg = Color(0xFF132C15);
  static const chipAcidInk = Color(0xFF9BFF88);
  static const chipSteelBg = Color(0xFF1B2620);
  static const chipSteelInk = Color(0xFFD1E5D3);
  static const chipHazardBg = Color(0xFF2B270B);
  static const chipHazardInk = Color(0xFFFAF082);

  @override
  Widget build(BuildContext context) {
    final hovered = useState(false);
    final pressed = useState(false);
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final trefoilController = useAnimationController(
      duration: const Duration(seconds: 5),
    );

    useEffect(() {
      if (hovered.value && !reducedMotion) {
        trefoilController.repeat();
      } else {
        trefoilController.stop();
      }
      return null;
    }, [hovered.value, reducedMotion]);

    final isHovered = hovered.value;
    final isPressed = pressed.value;
    final animDuration =
        reducedMotion ? Duration.zero : const Duration(milliseconds: 160);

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
          borderRadius: BorderRadius.circular(8),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [_steelTop, _steelBottom],
          ),
          border: Border.all(
            color: isHovered ? _acidLime : _rimRest,
            width: 1.25,
          ),
          boxShadow: [
            BoxShadow(
              color: _acidLime.withValues(
                alpha: isPressed
                    ? 0.06
                    : isHovered
                        ? 0.22
                        : 0.07,
              ),
              blurRadius: isPressed
                  ? 4
                  : isHovered
                      ? 15
                      : 6,
              offset: Offset(0, isPressed ? 1 : (isHovered ? 4 : 2)),
            ),
            if (isHovered)
              BoxShadow(
                color: _cautionYellow.withValues(alpha: 0.14),
                blurRadius: 11,
              ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(6.75),
          child: Stack(
            children: [
              // Subtle industrial caution corner accent & isotope glow
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: _BioContainmentCornerPainter(
                      isHovered: isHovered,
                      acidLime: _acidLime,
                      cautionYellow: _cautionYellow,
                    ),
                  ),
                ),
              ),
              Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(6.75),
                  splashColor: _acidLime.withValues(alpha: 0.16),
                  highlightColor: _cautionYellow.withValues(alpha: 0.08),
                  hoverColor: Colors.transparent,
                  onHighlightChanged: (active) => pressed.value = active,
                  onTap: () => onTapProject?.call(project),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ── Bio-Lab Header ──────────────────────────────────
                        Row(
                          children: [
                            SizedBox(
                              width: 16,
                              height: 16,
                              child: AnimatedBuilder(
                                animation: trefoilController,
                                builder: (_, __) => CustomPaint(
                                  painter: _BiohazardTrefoilEmblemPainter(
                                    progress: trefoilController.value,
                                    isHovered: isHovered,
                                    acidLime: _acidLime,
                                    cautionYellow: _cautionYellow,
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
                                  color: _phosphorMist,
                                  fontSize: MediaQuery.sizeOf(context).adaptiveValue(
                                    12.0,
                                    {ScreenSize.md: 13.5, ScreenSize.lg: 14.5},
                                  ),
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.35,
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
                                  borderRadius: BorderRadius.circular(4),
                                  border: Border.all(
                                    color: _cautionYellow.withValues(alpha: 0.62),
                                    width: 0.85,
                                  ),
                                ),
                                child: const Text(
                                  '▲ SYNC',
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
                              iconColor: _acidSlate,
                            ),
                          ],
                        ),

                        const SizedBox(height: 10),

                        // ── Unobscured Containment-Bezel Thumbnail ──────────
                        DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: isHovered
                                  ? _cautionYellow.withValues(alpha: 0.78)
                                  : _rimRest,
                              width: 1.0,
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(2),
                            child: AspectRatio(
                              aspectRatio: project.width / project.height,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(4),
                                child: ProjectThumbnailWidget(project: project),
                              ),
                            ),
                          ),
                        ),

                        // ── Hazard-Chevron Hairline Divider ─────────────────
                        const SizedBox(height: 9),
                        SizedBox(
                          height: 7,
                          width: double.infinity,
                          child: CustomPaint(
                            painter: _ToxicChevronDividerPainter(
                              isHovered: isHovered,
                              acidLime: _acidLime,
                              cautionYellow: _cautionYellow,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),

                        // ── Bio-Containment Metadata Chips ──────────────────
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            _ToxicChip(
                              icon: Feather.grid,
                              label: '${project.width}×${project.height}',
                              background: chipAcidBg,
                              foreground: chipAcidInk,
                              borderColor: _acidLime.withValues(alpha: 0.42),
                            ),
                            _ToxicChip(
                              icon: Feather.clock,
                              label: _formatLastEdited(context, project.editedAt),
                              background: chipSteelBg,
                              foreground: chipSteelInk,
                              borderColor: _rimRest,
                            ),
                            if (project.frames.length > 1)
                              _ToxicChip(
                                icon: Feather.film,
                                label: '${project.frames.length}F',
                                background: chipHazardBg,
                                foreground: chipHazardInk,
                                borderColor: _cautionYellow.withValues(alpha: 0.48),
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

class _ToxicChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color background;
  final Color foreground;
  final Color borderColor;

  const _ToxicChip({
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
        borderRadius: BorderRadius.circular(5),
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
              letterSpacing: 0.25,
            ),
          ),
        ],
      ),
    );
  }
}

class _BioContainmentCornerPainter extends CustomPainter {
  final bool isHovered;
  final Color acidLime;
  final Color cautionYellow;

  const _BioContainmentCornerPainter({
    required this.isHovered,
    required this.acidLime,
    required this.cautionYellow,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Soft reactor-lime bottom-left glow & caution-yellow top-right tint
    final blGlow = Paint()
      ..shader = RadialGradient(
        colors: [
          acidLime.withValues(alpha: isHovered ? 0.13 : 0.05),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: Offset(0, size.height), radius: 56));
    canvas.drawCircle(Offset(0, size.height), 56, blGlow);

    final trGlow = Paint()
      ..shader = RadialGradient(
        colors: [
          cautionYellow.withValues(alpha: isHovered ? 0.12 : 0.04),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: Offset(size.width, 0), radius: 52));
    canvas.drawCircle(Offset(size.width, 0), 52, trGlow);

    // Subtle industrial caution hash lines in top-right outer corner
    final stripe = Paint()
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round
      ..color = cautionYellow.withValues(alpha: isHovered ? 0.44 : 0.18);
    canvas.drawLine(Offset(size.width - 14, 3), Offset(size.width - 6, 11), stripe);
    canvas.drawLine(Offset(size.width - 8, 3), Offset(size.width - 3, 8), stripe);
  }

  @override
  bool shouldRepaint(covariant _BioContainmentCornerPainter oldDelegate) =>
      oldDelegate.isHovered != isHovered;
}

class _BiohazardTrefoilEmblemPainter extends CustomPainter {
  final double progress;
  final bool isHovered;
  final Color acidLime;
  final Color cautionYellow;

  const _BiohazardTrefoilEmblemPainter({
    required this.progress,
    required this.isHovered,
    required this.acidLime,
    required this.cautionYellow,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width * 0.5, size.height * 0.5);
    final rot = progress * math.pi * 2.0;
    const twoPiThird = math.pi * 2.0 / 3.0;

    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.25
      ..color = isHovered ? cautionYellow : acidLime.withValues(alpha: 0.90);

    for (var i = 0; i < 3; i++) {
      final a = rot + i * twoPiThird - math.pi * 0.5;
      final lobe = c + Offset(math.cos(a) * 3.1, math.sin(a) * 3.1);
      canvas.drawCircle(lobe, 2.7, ringPaint);
    }

    canvas.drawCircle(
      c,
      1.6,
      Paint()..color = isHovered ? acidLime : cautionYellow,
    );
  }

  @override
  bool shouldRepaint(covariant _BiohazardTrefoilEmblemPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.isHovered != isHovered;
}

class _ToxicChevronDividerPainter extends CustomPainter {
  final bool isHovered;
  final Color acidLime;
  final Color cautionYellow;

  const _ToxicChevronDividerPainter({
    required this.isHovered,
    required this.acidLime,
    required this.cautionYellow,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0) return;
    final cx = size.width * 0.5;
    final cy = size.height * 0.5;
    final alpha = isHovered ? 0.78 : 0.42;

    final line = Paint()
      ..strokeWidth = 0.95
      ..shader = LinearGradient(
        colors: [
          Colors.transparent,
          acidLime.withValues(alpha: alpha),
          cautionYellow.withValues(alpha: alpha),
          acidLime.withValues(alpha: alpha),
          Colors.transparent,
        ],
      ).createShader(Offset.zero & size);
    canvas.drawLine(Offset(0, cy), Offset(cx - 11, cy), line);
    canvas.drawLine(Offset(cx + 11, cy), Offset(size.width, cy), line);

    // Three tiny industrial hazard chevrons centered
    final chevPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.15
      ..strokeCap = StrokeCap.round
      ..color = (isHovered ? cautionYellow : acidLime).withValues(alpha: isHovered ? 0.92 : 0.70);
    for (final dx in const [-5.0, 0.0, 5.0]) {
      canvas.drawLine(Offset(cx + dx - 1.4, cy + 2.4), Offset(cx + dx + 1.4, cy - 2.4), chevPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _ToxicChevronDividerPainter oldDelegate) =>
      oldDelegate.isHovered != isHovered;
}
