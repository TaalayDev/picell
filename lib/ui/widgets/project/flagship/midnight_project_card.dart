import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_vector_icons/flutter_vector_icons.dart';
import 'package:picell/data.dart';

import '../../../../core.dart';
import '../../../../l10n/strings.dart';
import '../project_menu_button.dart';
import '../project_thumbnail.dart';

/// Midnight flagship card — Nocturnal Celestial Observatory & Crescent Plate.
/// Features: deep midnight-indigo plate, moonlit corner glow & astrolabe arc
/// filigree, custom-painted 16×16 silver crescent moon & north-star emblem,
/// compact mobile-safe `✦ SYNC` pill, unobscured starlight-bezel thumbnail,
/// 4-point star hairline divider, and WCAG AAA nocturnal metadata chips.
class MidnightProjectCard extends HookWidget {
  final Project project;
  final Function(Project)? onTapProject;
  final Function(Project)? onDeleteProject;
  final Function(Project)? onEditProject;
  final Function(Project)? onUploadProject;
  final Function(Project)? onUpdateProject;
  final Function(Project)? onDeleteCloudProject;

  const MidnightProjectCard({
    super.key,
    required this.project,
    this.onTapProject,
    this.onDeleteProject,
    this.onEditProject,
    this.onUploadProject,
    this.onUpdateProject,
    this.onDeleteCloudProject,
  });

  static const _indigoTop = Color(0xFF111B38);
  static const _indigoBottom = Color(0xFF090F22);
  static const _periwinkle = Color(0xFF95A8FF);
  static const _moonstone = Color(0xFF4CEAD6);
  static const _starWhite = Color(0xFFEEF3FF);
  static const _moonSlate = Color(0xFFB2C3E6);
  static const _rimRest = Color(0xFF283A66);

  // WCAG AAA Midnight chip & sync pill tokens on deep observatory indigo
  static const syncPillBg = Color(0xFF0A262E);
  static const syncPillInk = Color(0xFF6FF4E4);
  static const chipIndigoBg = Color(0xFF162044);
  static const chipIndigoInk = Color(0xFFB8C6FF);
  static const chipSlateBg = Color(0xFF131E3A);
  static const chipSlateInk = Color(0xFFDCE6FA);
  static const chipMoonstoneBg = Color(0xFF0B2530);
  static const chipMoonstoneInk = Color(0xFF6FF4E4);

  @override
  Widget build(BuildContext context) {
    final hovered = useState(false);
    final pressed = useState(false);
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final starController = useAnimationController(
      duration: const Duration(milliseconds: 2200),
    );

    useEffect(() {
      if (hovered.value && !reducedMotion) {
        starController.repeat(reverse: true);
      } else {
        starController.stop();
        starController.value = 0.0;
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
          borderRadius: BorderRadius.circular(14),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [_indigoTop, _indigoBottom],
          ),
          border: Border.all(
            color: isHovered ? _periwinkle.withValues(alpha: 0.80) : _rimRest,
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(
                alpha: isPressed ? 0.28 : (isHovered ? 0.48 : 0.34),
              ),
              blurRadius: isPressed ? 4 : (isHovered ? 16 : 8),
              offset: Offset(0, isPressed ? 1 : (isHovered ? 5 : 2)),
            ),
            if (isHovered)
              BoxShadow(
                color: _periwinkle.withValues(alpha: 0.22),
                blurRadius: 14,
              ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12.8),
          child: Stack(
            children: [
              // Moonlight corner wash & astrolabe arc accent
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: _ObservatoryCornerPainter(
                      isHovered: isHovered,
                      periwinkle: _periwinkle,
                      moonstone: _moonstone,
                    ),
                  ),
                ),
              ),
              Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(12.8),
                  splashColor: _periwinkle.withValues(alpha: 0.14),
                  highlightColor: _moonstone.withValues(alpha: 0.08),
                  hoverColor: Colors.transparent,
                  onHighlightChanged: (active) => pressed.value = active,
                  onTap: () => onTapProject?.call(project),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ── Celestial Header ────────────────────────────────
                        Row(
                          children: [
                            SizedBox(
                              width: 16,
                              height: 16,
                              child: AnimatedBuilder(
                                animation: starController,
                                builder: (_, __) => CustomPaint(
                                  painter: _CrescentStarEmblemPainter(
                                    pulse: starController.value,
                                    isHovered: isHovered,
                                    periwinkle: _periwinkle,
                                    moonstone: _moonstone,
                                    starWhite: _starWhite,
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
                                  color: _starWhite,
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
                                  borderRadius: BorderRadius.circular(5),
                                  border: Border.all(
                                    color: _moonstone.withValues(alpha: 0.44),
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
                              iconColor: _moonSlate,
                            ),
                          ],
                        ),

                        const SizedBox(height: 10),

                        // ── Unobscured Starlight-Bezel Thumbnail ────────────
                        DecoratedBox(
                          decoration: BoxDecoration(
                            color: const Color(0xFF060A17),
                            borderRadius: BorderRadius.circular(9),
                            border: Border.all(
                              color: isHovered
                                  ? _moonstone.withValues(alpha: 0.62)
                                  : _rimRest,
                              width: 1.0,
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(2),
                            child: AspectRatio(
                              aspectRatio: project.width / project.height,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(7),
                                child: ProjectThumbnailWidget(project: project),
                              ),
                            ),
                          ),
                        ),

                        // ── Constellation Hairline Divider ──────────────────
                        const SizedBox(height: 9),
                        SizedBox(
                          height: 7,
                          width: double.infinity,
                          child: CustomPaint(
                            painter: _StarlightDividerPainter(
                              isHovered: isHovered,
                              periwinkle: _periwinkle,
                              moonstone: _moonstone,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),

                        // ── Nocturnal Metadata Chips ────────────────────────
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            _MidnightChip(
                              icon: Feather.grid,
                              label: '${project.width}×${project.height}',
                              background: chipIndigoBg,
                              foreground: chipIndigoInk,
                              borderColor: _periwinkle.withValues(alpha: 0.34),
                            ),
                            _MidnightChip(
                              icon: Feather.clock,
                              label: _formatLastEdited(context, project.editedAt),
                              background: chipSlateBg,
                              foreground: chipSlateInk,
                              borderColor: _rimRest,
                            ),
                            if (project.frames.length > 1)
                              _MidnightChip(
                                icon: Feather.film,
                                label: '${project.frames.length}F',
                                background: chipMoonstoneBg,
                                foreground: chipMoonstoneInk,
                                borderColor: _moonstone.withValues(alpha: 0.34),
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

class _MidnightChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color background;
  final Color foreground;
  final Color borderColor;

  const _MidnightChip({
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
        borderRadius: BorderRadius.circular(7),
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

class _ObservatoryCornerPainter extends CustomPainter {
  final bool isHovered;
  final Color periwinkle;
  final Color moonstone;

  const _ObservatoryCornerPainter({
    required this.isHovered,
    required this.periwinkle,
    required this.moonstone,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final tlGlow = Paint()
      ..shader = RadialGradient(
        colors: [
          periwinkle.withValues(alpha: isHovered ? 0.16 : 0.06),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: Offset.zero, radius: 66));
    canvas.drawCircle(Offset.zero, 66, tlGlow);

    final brGlow = Paint()
      ..shader = RadialGradient(
        colors: [
          moonstone.withValues(alpha: isHovered ? 0.11 : 0.04),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: Offset(size.width, size.height), radius: 56));
    canvas.drawCircle(Offset(size.width, size.height), 56, brGlow);

    // Subtle astrolabe celestial arc in top-right outer corner
    final arcPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8
      ..strokeCap = StrokeCap.round
      ..color = periwinkle.withValues(alpha: isHovered ? 0.50 : 0.20);
    canvas.drawArc(
      Rect.fromCircle(center: Offset(size.width, 0), radius: 14),
      math.pi * 0.52,
      math.pi * 0.45,
      false,
      arcPaint,
    );
    canvas.drawCircle(
      Offset(size.width - 10, 10),
      1.2,
      Paint()..color = moonstone.withValues(alpha: isHovered ? 0.72 : 0.30),
    );
  }

  @override
  bool shouldRepaint(covariant _ObservatoryCornerPainter oldDelegate) =>
      oldDelegate.isHovered != isHovered;
}

class _CrescentStarEmblemPainter extends CustomPainter {
  final double pulse;
  final bool isHovered;
  final Color periwinkle;
  final Color moonstone;
  final Color starWhite;

  const _CrescentStarEmblemPainter({
    required this.pulse,
    required this.isHovered,
    required this.periwinkle,
    required this.moonstone,
    required this.starWhite,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width * 0.48;
    final cy = size.height * 0.52;

    // Soft lunar halo
    canvas.drawCircle(
      Offset(cx, cy),
      7.0,
      Paint()..color = periwinkle.withValues(alpha: isHovered ? 0.22 : 0.10),
    );

    // Silver crescent moon via smooth even-odd path difference
    final outerMoon = Path()
      ..addOval(Rect.fromCircle(center: Offset(cx, cy), radius: 5.2));
    final shadowCutout = Path()
      ..addOval(Rect.fromCircle(center: Offset(cx + 2.5, cy - 1.5), radius: 4.4));
    final crescent = Path.combine(PathOperation.difference, outerMoon, shadowCutout);
    canvas.drawPath(
      crescent,
      Paint()..color = isHovered ? starWhite : periwinkle,
    );

    // Tiny pulsing 4-point north star tucked beside the crescent
    final sx = size.width * 0.78;
    final sy = size.height * 0.26;
    final r = 2.1 + (isHovered ? pulse * 0.7 : 0.0);
    final star = Path()
      ..moveTo(sx, sy - r)
      ..lineTo(sx + r * 0.34, sy - r * 0.34)
      ..lineTo(sx + r, sy)
      ..lineTo(sx + r * 0.34, sy + r * 0.34)
      ..lineTo(sx, sy + r)
      ..lineTo(sx - r * 0.34, sy + r * 0.34)
      ..lineTo(sx - r, sy)
      ..lineTo(sx - r * 0.34, sy - r * 0.34)
      ..close();
    canvas.drawPath(
      star,
      Paint()..color = isHovered ? moonstone : starWhite.withValues(alpha: 0.85),
    );
  }

  @override
  bool shouldRepaint(covariant _CrescentStarEmblemPainter oldDelegate) =>
      oldDelegate.pulse != pulse || oldDelegate.isHovered != isHovered;
}

class _StarlightDividerPainter extends CustomPainter {
  final bool isHovered;
  final Color periwinkle;
  final Color moonstone;

  const _StarlightDividerPainter({
    required this.isHovered,
    required this.periwinkle,
    required this.moonstone,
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
          periwinkle.withValues(alpha: alpha),
          moonstone.withValues(alpha: alpha),
          periwinkle.withValues(alpha: alpha),
          Colors.transparent,
        ],
      ).createShader(Offset.zero & size);
    canvas.drawLine(Offset(0, cy), Offset(cx - 8, cy), line);
    canvas.drawLine(Offset(cx + 8, cy), Offset(size.width, cy), line);

    // Centered 4-point starlight diamond
    const r = 3.0;
    final star = Path()
      ..moveTo(cx, cy - r)
      ..lineTo(cx + r * 0.38, cy - r * 0.38)
      ..lineTo(cx + r, cy)
      ..lineTo(cx + r * 0.38, cy + r * 0.38)
      ..lineTo(cx, cy + r)
      ..lineTo(cx - r * 0.38, cy + r * 0.38)
      ..lineTo(cx - r, cy)
      ..lineTo(cx - r * 0.38, cy - r * 0.38)
      ..close();
    canvas.drawPath(
      star,
      Paint()..color = (isHovered ? moonstone : periwinkle).withValues(alpha: isHovered ? 0.96 : 0.82),
    );
  }

  @override
  bool shouldRepaint(covariant _StarlightDividerPainter oldDelegate) =>
      oldDelegate.isHovered != isHovered;
}
