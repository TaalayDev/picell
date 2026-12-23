import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_vector_icons/flutter_vector_icons.dart';
import 'package:picell/data.dart';

import '../../../../core.dart';
import '../../../../l10n/strings.dart';
import '../project_menu_button.dart';
import '../project_thumbnail.dart';

/// Pastel flagship card — Whipped Meringue & Macaron Meadow Plate.
/// Features: meringue-white to soft-lilac plate, pastel lilac/mint corner wash
/// & scalloped bunting accent, custom-painted 16×16 bobbing pastel hot-air
/// balloon header emblem, compact mobile-safe `✦ SYNC` pill, unobscured
/// macaron-bezel thumbnail, blossom-diamond hairline divider, and WCAG AAA
/// pastel storybook chips.
class PastelProjectCard extends HookWidget {
  final Project project;
  final Function(Project)? onTapProject;
  final Function(Project)? onDeleteProject;
  final Function(Project)? onEditProject;
  final Function(Project)? onUploadProject;
  final Function(Project)? onUpdateProject;
  final Function(Project)? onDeleteCloudProject;

  const PastelProjectCard({
    super.key,
    required this.project,
    this.onTapProject,
    this.onDeleteProject,
    this.onEditProject,
    this.onUploadProject,
    this.onUpdateProject,
    this.onDeleteCloudProject,
  });

  static const _meringueTop = Color(0xFFFFFEFF);
  static const _lilacBottom = Color(0xFFF6EFF9);
  static const _wisteria = Color(0xFF5D4396);
  static const _berryRose = Color(0xFF9E375C);
  static const _macaronLilac = Color(0xFFBFA8E8);
  static const _macaronPink = Color(0xFFF4B3C4);
  static const _pistachioMint = Color(0xFF9DD9B9);
  static const _plumCharcoal = Color(0xFF2D223D);
  static const _irisSlate = Color(0xFF5C4E70);
  static const _rimRest = Color(0xFFDDD0E6);

  // WCAG AAA Pastel chip & sync pill tokens on whipped meringue
  static const syncPillBg = Color(0xFFEDE5F8);
  static const syncPillInk = Color(0xFF412B73);
  static const chipWisteriaBg = Color(0xFFEFE8FA);
  static const chipWisteriaInk = Color(0xFF412B73);
  static const chipCreamBg = Color(0xFFF5EFF7);
  static const chipCreamInk = Color(0xFF3E3154);
  static const chipBerryBg = Color(0xFFFCE9F0);
  static const chipBerryInk = Color(0xFF752140);

  @override
  Widget build(BuildContext context) {
    final hovered = useState(false);
    final pressed = useState(false);
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final bobController = useAnimationController(
      duration: const Duration(milliseconds: 2200),
    );

    useEffect(() {
      if (hovered.value && !reducedMotion) {
        bobController.repeat(reverse: true);
      } else {
        bobController.stop();
        bobController.value = 0.0;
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
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [_meringueTop, _lilacBottom],
          ),
          border: Border.all(
            color: isHovered ? _wisteria : _rimRest,
            width: 1.15,
          ),
          boxShadow: [
            BoxShadow(
              color: _wisteria.withValues(
                alpha: isPressed ? 0.05 : (isHovered ? 0.16 : 0.06),
              ),
              blurRadius: isPressed ? 4 : (isHovered ? 15 : 6),
              offset: Offset(0, isPressed ? 1 : (isHovered ? 4 : 2)),
            ),
            if (isHovered)
              BoxShadow(
                color: _macaronPink.withValues(alpha: 0.22),
                blurRadius: 12,
              ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(14.85),
          child: Stack(
            children: [
              // Pastel lilac/mint corner wash & scalloped bunting arc
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: _MacaronCornerPainter(
                      isHovered: isHovered,
                      macaronLilac: _macaronLilac,
                      pistachioMint: _pistachioMint,
                      macaronPink: _macaronPink,
                    ),
                  ),
                ),
              ),
              Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(14.85),
                  splashColor: _wisteria.withValues(alpha: 0.12),
                  highlightColor: _macaronPink.withValues(alpha: 0.10),
                  hoverColor: Colors.transparent,
                  onHighlightChanged: (active) => pressed.value = active,
                  onTap: () => onTapProject?.call(project),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ── Macaron Header ──────────────────────────────────
                        Row(
                          children: [
                            SizedBox(
                              width: 16,
                              height: 16,
                              child: AnimatedBuilder(
                                animation: bobController,
                                builder: (_, __) => CustomPaint(
                                  painter: _BalloonEmblemPainter(
                                    pulse: bobController.value,
                                    isHovered: isHovered,
                                    wisteria: _wisteria,
                                    macaronPink: _macaronPink,
                                    berryRose: _berryRose,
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
                                  color: _plumCharcoal,
                                  fontSize: MediaQuery.sizeOf(context).adaptiveValue(
                                    12.0,
                                    {ScreenSize.md: 13.5, ScreenSize.lg: 14.5},
                                  ),
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.2,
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
                                  borderRadius: BorderRadius.circular(5),
                                  border: Border.all(
                                    color: _wisteria.withValues(alpha: 0.36),
                                    width: 0.85,
                                  ),
                                ),
                                child: const Text(
                                  '✦ SYNC',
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
                              iconColor: _irisSlate,
                            ),
                          ],
                        ),

                        const SizedBox(height: 10),

                        // ── Unobscured Macaron-Bezel Thumbnail ──────────────
                        DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: isHovered
                                  ? _berryRose.withValues(alpha: 0.52)
                                  : _rimRest,
                              width: 1.0,
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(2),
                            child: AspectRatio(
                              aspectRatio: project.width / project.height,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: ProjectThumbnailWidget(project: project),
                              ),
                            ),
                          ),
                        ),

                        // ── Pastel-Ribbon Hairline Divider ──────────────────
                        const SizedBox(height: 9),
                        SizedBox(
                          height: 7,
                          width: double.infinity,
                          child: CustomPaint(
                            painter: _PastelRibbonDividerPainter(
                              isHovered: isHovered,
                              wisteria: _wisteria,
                              macaronPink: _macaronPink,
                              pistachioMint: _pistachioMint,
                              berryRose: _berryRose,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),

                        // ── Storybook Metadata Chips ────────────────────────
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            _PastelChip(
                              icon: Feather.grid,
                              label: '${project.width}×${project.height}',
                              background: chipWisteriaBg,
                              foreground: chipWisteriaInk,
                              borderColor: _wisteria.withValues(alpha: 0.30),
                            ),
                            _PastelChip(
                              icon: Feather.clock,
                              label: _formatLastEdited(context, project.editedAt),
                              background: chipCreamBg,
                              foreground: chipCreamInk,
                              borderColor: _rimRest,
                            ),
                            if (project.frames.length > 1)
                              _PastelChip(
                                icon: Feather.film,
                                label: '${project.frames.length}F',
                                background: chipBerryBg,
                                foreground: chipBerryInk,
                                borderColor: _berryRose.withValues(alpha: 0.28),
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

class _PastelChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color background;
  final Color foreground;
  final Color borderColor;

  const _PastelChip({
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

class _MacaronCornerPainter extends CustomPainter {
  final bool isHovered;
  final Color macaronLilac;
  final Color pistachioMint;
  final Color macaronPink;

  const _MacaronCornerPainter({
    required this.isHovered,
    required this.macaronLilac,
    required this.pistachioMint,
    required this.macaronPink,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final tlGlow = Paint()
      ..shader = RadialGradient(
        colors: [
          macaronLilac.withValues(alpha: isHovered ? 0.22 : 0.10),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: Offset.zero, radius: 66));
    canvas.drawCircle(Offset.zero, 66, tlGlow);

    final brGlow = Paint()
      ..shader = RadialGradient(
        colors: [
          pistachioMint.withValues(alpha: isHovered ? 0.20 : 0.08),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: Offset(size.width, size.height), radius: 56));
    canvas.drawCircle(Offset(size.width, size.height), 56, brGlow);

    // Delicate scalloped pastel arc in top-right outer corner
    final arcPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9
      ..strokeCap = StrokeCap.round
      ..color = macaronPink.withValues(alpha: isHovered ? 0.72 : 0.34);
    canvas.drawArc(
      Rect.fromCircle(center: Offset(size.width, 0), radius: 13),
      math.pi * 0.52,
      math.pi * 0.45,
      false,
      arcPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _MacaronCornerPainter oldDelegate) =>
      oldDelegate.isHovered != isHovered;
}

class _BalloonEmblemPainter extends CustomPainter {
  final double pulse;
  final bool isHovered;
  final Color wisteria;
  final Color macaronPink;
  final Color berryRose;

  const _BalloonEmblemPainter({
    required this.pulse,
    required this.isHovered,
    required this.wisteria,
    required this.macaronPink,
    required this.berryRose,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width * 0.5;
    final lift = isHovered ? -pulse * 1.1 : 0.0;
    final cy = 6.2 + lift;

    // Hot-air balloon envelope
    final envelope = Path()
      ..moveTo(cx, cy - 4.4)
      ..cubicTo(cx + 5.2, cy - 4.2, cx + 5.0, cy + 1.8, cx + 1.8, cy + 4.4)
      ..lineTo(cx - 1.8, cy + 4.4)
      ..cubicTo(cx - 5.0, cy + 1.8, cx - 5.2, cy - 4.2, cx, cy - 4.4)
      ..close();
    canvas.drawPath(
      envelope,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            isHovered ? berryRose : wisteria,
            macaronPink,
          ],
        ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: 5)),
    );

    // Center cream highlight stripe
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, cy - 0.2), width: 3.0, height: 7.4),
      Paint()..color = Colors.white.withValues(alpha: 0.48),
    );

    // Rigging strings & wicker basket
    final ropePaint = Paint()
      ..strokeWidth = 0.7
      ..color = wisteria.withValues(alpha: 0.72);
    canvas.drawLine(Offset(cx - 1.2, cy + 4.4), Offset(cx - 1.0, cy + 6.2), ropePaint);
    canvas.drawLine(Offset(cx + 1.2, cy + 4.4), Offset(cx + 1.0, cy + 6.2), ropePaint);

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(cx, cy + 7.2), width: 3.4, height: 2.2),
        const Radius.circular(0.8),
      ),
      Paint()..color = berryRose.withValues(alpha: 0.85),
    );
  }

  @override
  bool shouldRepaint(covariant _BalloonEmblemPainter oldDelegate) =>
      oldDelegate.pulse != pulse || oldDelegate.isHovered != isHovered;
}

class _PastelRibbonDividerPainter extends CustomPainter {
  final bool isHovered;
  final Color wisteria;
  final Color macaronPink;
  final Color pistachioMint;
  final Color berryRose;

  const _PastelRibbonDividerPainter({
    required this.isHovered,
    required this.wisteria,
    required this.macaronPink,
    required this.pistachioMint,
    required this.berryRose,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0) return;
    final cx = size.width * 0.5;
    final cy = size.height * 0.5;
    final alpha = isHovered ? 0.78 : 0.44;

    final line = Paint()
      ..strokeWidth = 0.95
      ..shader = LinearGradient(
        colors: [
          Colors.transparent,
          wisteria.withValues(alpha: alpha),
          macaronPink.withValues(alpha: alpha),
          pistachioMint.withValues(alpha: alpha),
          Colors.transparent,
        ],
      ).createShader(Offset.zero & size);
    canvas.drawLine(Offset(0, cy), Offset(cx - 8, cy), line);
    canvas.drawLine(Offset(cx + 8, cy), Offset(size.width, cy), line);

    // Centered pastel blossom diamond
    final diamond = Path()
      ..moveTo(cx, cy - 2.8)
      ..lineTo(cx + 3.2, cy)
      ..lineTo(cx, cy + 2.8)
      ..lineTo(cx - 3.2, cy)
      ..close();
    canvas.drawPath(
      diamond,
      Paint()..color = (isHovered ? berryRose : wisteria).withValues(alpha: isHovered ? 0.92 : 0.78),
    );
  }

  @override
  bool shouldRepaint(covariant _PastelRibbonDividerPainter oldDelegate) =>
      oldDelegate.isHovered != isHovered;
}
