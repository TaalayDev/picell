import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_vector_icons/flutter_vector_icons.dart';
import 'package:picell/data.dart';

import '../../../../core.dart';
import '../../../../l10n/strings.dart';
import '../project_menu_button.dart';
import '../project_thumbnail.dart';

/// Monochrome flagship card — Silver-Gelatin Darkroom Contact-Sheet Tile.
/// Features: pure achromatic darkroom-graphite plate, photographic corner crop
/// marks & soft platinum skylight aura on hover, custom-painted rotating
/// aperture-shutter header emblem, unobscured gallery-mat thumbnail, Swiss
/// registration hairline divider, and WCAG AAA pure-monochrome chips.
class MonochromeProjectCard extends HookWidget {
  final Project project;
  final Function(Project)? onTapProject;
  final Function(Project)? onDeleteProject;
  final Function(Project)? onEditProject;
  final Function(Project)? onUploadProject;
  final Function(Project)? onUpdateProject;
  final Function(Project)? onDeleteCloudProject;

  const MonochromeProjectCard({
    super.key,
    required this.project,
    this.onTapProject,
    this.onDeleteProject,
    this.onEditProject,
    this.onUploadProject,
    this.onUpdateProject,
    this.onDeleteCloudProject,
  });

  static const _graphiteTop = Color(0xFF18181B);
  static const _graphiteBottom = Color(0xFF101012);
  static const _platinum = Color(0xFFE2E2E6);
  static const _pureWhite = Color(0xFFFFFFFF);
  static const _fiberWhite = Color(0xFFF7F7F9);
  static const _silverMid = Color(0xFFB2B2BA);
  static const _rimRest = Color(0xFF35353A);

  // WCAG AAA Pure-Monochrome chip & sync pill tokens (>= 10.5:1)
  static const syncPillBg = Color(0xFF2A2A2E);
  static const syncPillInk = Color(0xFFFFFFFF);
  static const chipSilverBg = Color(0xFF242428);
  static const chipSilverInk = Color(0xFFECECF0);
  static const chipGraphiteBg = Color(0xFF1C1C20);
  static const chipGraphiteInk = Color(0xFFD0D0D8);
  static const chipWhiteBg = Color(0xFF303036);
  static const chipWhiteInk = Color(0xFFFFFFFF);

  @override
  Widget build(BuildContext context) {
    final hovered = useState(false);
    final pressed = useState(false);
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final apertureController = useAnimationController(
      duration: const Duration(seconds: 4),
    );

    useEffect(() {
      if (hovered.value && !reducedMotion) {
        apertureController.repeat();
      } else {
        apertureController.stop();
      }
      return null;
    }, [hovered.value, reducedMotion]);

    final isHovered = hovered.value;
    final isPressed = pressed.value;
    final animDuration =
        reducedMotion ? Duration.zero : const Duration(milliseconds: 150);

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
          borderRadius: BorderRadius.circular(4),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [_graphiteTop, _graphiteBottom],
          ),
          border: Border.all(
            color: isHovered ? _pureWhite : _rimRest,
            width: 1.15,
          ),
          boxShadow: [
            BoxShadow(
              color: _pureWhite.withValues(
                alpha: isPressed
                    ? 0.04
                    : isHovered
                        ? 0.16
                        : 0.04,
              ),
              blurRadius: isPressed
                  ? 3
                  : isHovered
                      ? 14
                      : 5,
              offset: Offset(0, isPressed ? 1 : (isHovered ? 3 : 2)),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(2.85),
          child: Stack(
            children: [
              // Subtle skylight sheen & photographic contact-sheet crop marks
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: _DarkroomCropMarksPainter(
                      isHovered: isHovered,
                      platinum: _platinum,
                      pureWhite: _pureWhite,
                    ),
                  ),
                ),
              ),
              Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(2.85),
                  splashColor: _pureWhite.withValues(alpha: 0.12),
                  highlightColor: _platinum.withValues(alpha: 0.06),
                  hoverColor: Colors.transparent,
                  onHighlightChanged: (active) => pressed.value = active,
                  onTap: () => onTapProject?.call(project),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ── Contact-Sheet Header ────────────────────────────
                        Row(
                          children: [
                            SizedBox(
                              width: 16,
                              height: 16,
                              child: AnimatedBuilder(
                                animation: apertureController,
                                builder: (_, __) => CustomPaint(
                                  painter: _ApertureShutterEmblemPainter(
                                    progress: apertureController.value,
                                    isHovered: isHovered,
                                    platinum: _platinum,
                                    pureWhite: _pureWhite,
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
                                  color: _fiberWhite,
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
                                  borderRadius: BorderRadius.circular(3),
                                  border: Border.all(
                                    color: _platinum.withValues(alpha: 0.55),
                                    width: 0.85,
                                  ),
                                ),
                                child: const Text(
                                  '◇ SYNC',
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
                              iconColor: _silverMid,
                            ),
                          ],
                        ),

                        const SizedBox(height: 10),

                        // ── Unobscured Gallery-Mat Thumbnail ────────────────
                        DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(3),
                            border: Border.all(
                              color: isHovered
                                  ? _pureWhite.withValues(alpha: 0.72)
                                  : _rimRest,
                              width: 1.0,
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(2),
                            child: AspectRatio(
                              aspectRatio: project.width / project.height,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(2),
                                child: ProjectThumbnailWidget(project: project),
                              ),
                            ),
                          ),
                        ),

                        // ── Swiss Registration Hairline Divider ─────────────
                        const SizedBox(height: 9),
                        SizedBox(
                          height: 7,
                          width: double.infinity,
                          child: CustomPaint(
                            painter: _MonochromeRegistrationDividerPainter(
                              isHovered: isHovered,
                              platinum: _platinum,
                              pureWhite: _pureWhite,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),

                        // ── Monochrome Metadata Chips ───────────────────────
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            _MonoChip(
                              icon: Feather.grid,
                              label: '${project.width}×${project.height}',
                              background: chipSilverBg,
                              foreground: chipSilverInk,
                              borderColor: _platinum.withValues(alpha: 0.34),
                            ),
                            _MonoChip(
                              icon: Feather.clock,
                              label: _formatLastEdited(context, project.editedAt),
                              background: chipGraphiteBg,
                              foreground: chipGraphiteInk,
                              borderColor: _rimRest,
                            ),
                            if (project.frames.length > 1)
                              _MonoChip(
                                icon: Feather.film,
                                label: '${project.frames.length}F',
                                background: chipWhiteBg,
                                foreground: chipWhiteInk,
                                borderColor: _pureWhite.withValues(alpha: 0.42),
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

class _MonoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color background;
  final Color foreground;
  final Color borderColor;

  const _MonoChip({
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
        borderRadius: BorderRadius.circular(3),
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
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }
}

class _DarkroomCropMarksPainter extends CustomPainter {
  final bool isHovered;
  final Color platinum;
  final Color pureWhite;

  const _DarkroomCropMarksPainter({
    required this.isHovered,
    required this.platinum,
    required this.pureWhite,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final tlKey = Paint()
      ..shader = RadialGradient(
        colors: [
          pureWhite.withValues(alpha: isHovered ? 0.10 : 0.04),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: Offset.zero, radius: 64));
    canvas.drawCircle(Offset.zero, 64, tlKey);

    // Subtle photographic contact-sheet crop ticks
    final tick = Paint()
      ..strokeWidth = 0.9
      ..color = (isHovered ? pureWhite : platinum).withValues(alpha: isHovered ? 0.56 : 0.24);
    const inset = 3.5;
    const len = 7.0;

    canvas.drawLine(Offset(size.width - inset - len, inset), Offset(size.width - inset, inset), tick);
    canvas.drawLine(Offset(size.width - inset, inset), Offset(size.width - inset, inset + len), tick);

    canvas.drawLine(Offset(inset, size.height - inset - len), Offset(inset, size.height - inset), tick);
    canvas.drawLine(Offset(inset, size.height - inset), Offset(inset + len, size.height - inset), tick);
  }

  @override
  bool shouldRepaint(covariant _DarkroomCropMarksPainter oldDelegate) =>
      oldDelegate.isHovered != isHovered;
}

class _ApertureShutterEmblemPainter extends CustomPainter {
  final double progress;
  final bool isHovered;
  final Color platinum;
  final Color pureWhite;

  const _ApertureShutterEmblemPainter({
    required this.progress,
    required this.isHovered,
    required this.platinum,
    required this.pureWhite,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width * 0.5, size.height * 0.5);
    const r = 6.2;
    final rot = progress * math.pi * 2.0;

    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.05
      ..color = isHovered ? pureWhite : platinum;
    canvas.drawCircle(c, r, ring);

    // 6 minimalist aperture shutter blades
    const bladeStep = math.pi / 3.0;
    final bladePaint = Paint()
      ..strokeWidth = 0.85
      ..color = (isHovered ? pureWhite : platinum).withValues(alpha: 0.78);
    for (var i = 0; i < 6; i++) {
      final a = rot + i * bladeStep;
      final p1 = c + Offset(math.cos(a) * 2.1, math.sin(a) * 2.1);
      final p2 = c + Offset(math.cos(a + 0.62) * (r - 0.6), math.sin(a + 0.62) * (r - 0.6));
      canvas.drawLine(p1, p2, bladePaint);
    }

    canvas.drawCircle(c, 1.5, Paint()..color = isHovered ? pureWhite : platinum);
  }

  @override
  bool shouldRepaint(covariant _ApertureShutterEmblemPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.isHovered != isHovered;
}

class _MonochromeRegistrationDividerPainter extends CustomPainter {
  final bool isHovered;
  final Color platinum;
  final Color pureWhite;

  const _MonochromeRegistrationDividerPainter({
    required this.isHovered,
    required this.platinum,
    required this.pureWhite,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0) return;
    final cx = size.width * 0.5;
    final cy = size.height * 0.5;
    final alpha = isHovered ? 0.74 : 0.36;

    final line = Paint()
      ..strokeWidth = 0.9
      ..shader = LinearGradient(
        colors: [
          Colors.transparent,
          platinum.withValues(alpha: alpha),
          pureWhite.withValues(alpha: alpha),
          platinum.withValues(alpha: alpha),
          Colors.transparent,
        ],
      ).createShader(Offset.zero & size);
    canvas.drawLine(Offset(0, cy), Offset(cx - 8, cy), line);
    canvas.drawLine(Offset(cx + 8, cy), Offset(size.width, cy), line);

    // Centered darkroom registration diamond
    final diamond = Path()
      ..moveTo(cx, cy - 2.8)
      ..lineTo(cx + 3.8, cy)
      ..lineTo(cx, cy + 2.8)
      ..lineTo(cx - 3.8, cy)
      ..close();
    canvas.drawPath(
      diamond,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0
        ..color = (isHovered ? pureWhite : platinum).withValues(alpha: isHovered ? 0.92 : 0.72),
    );
  }

  @override
  bool shouldRepaint(covariant _MonochromeRegistrationDividerPainter oldDelegate) =>
      oldDelegate.isHovered != isHovered;
}
