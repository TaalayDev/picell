import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_vector_icons/flutter_vector_icons.dart';
import 'package:picell/data.dart';

import '../../../../core.dart';
import '../../../../l10n/strings.dart';
import '../project_menu_button.dart';
import '../project_thumbnail.dart';

/// Lofi Night flagship card — Rainy Midnight Study & Cassette Deck Tile.
/// Features: deep twilight indigo plate, subtle rain-glass top-right sheen &
/// warm study-lamp corner glow on hover, twin spinning cassette-tape reels
/// header emblem, unobscured cassette-window thumbnail, audio waveform
/// equalizer divider, and WCAG AAA twilight chips.
class LofiNightProjectCard extends HookWidget {
  final Project project;
  final Function(Project)? onTapProject;
  final Function(Project)? onDeleteProject;
  final Function(Project)? onEditProject;
  final Function(Project)? onUploadProject;
  final Function(Project)? onUpdateProject;
  final Function(Project)? onDeleteCloudProject;

  const LofiNightProjectCard({
    super.key,
    required this.project,
    this.onTapProject,
    this.onDeleteProject,
    this.onEditProject,
    this.onUploadProject,
    this.onUpdateProject,
    this.onDeleteCloudProject,
  });

  static const _duskTop = Color(0xFF1D1B32);
  static const _duskBottom = Color(0xFF141325);
  static const _lavender = Color(0xFFAE9BFF);
  static const _amber = Color(0xFFF7C36A);
  static const _paperMist = Color(0xFFEEEBF8);
  static const _rainMist = Color(0xFFB7B3CE);
  static const _rimRest = Color(0xFF383559);

  // WCAG AAA Lo-Fi chip & sync pill tokens (>= 10.0:1)
  static const syncPillBg = Color(0xFF2E2514);
  static const syncPillInk = Color(0xFFFFD98E);
  static const chipLavenderBg = Color(0xFF251F42);
  static const chipLavenderInk = Color(0xFFCFC4FF);
  static const chipSlateBg = Color(0xFF212038);
  static const chipSlateInk = Color(0xFFD5D2EB);
  static const chipAmberBg = Color(0xFF2E2514);
  static const chipAmberInk = Color(0xFFFFD98E);

  @override
  Widget build(BuildContext context) {
    final hovered = useState(false);
    final pressed = useState(false);
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final reelController = useAnimationController(
      duration: const Duration(seconds: 4),
    );

    useEffect(() {
      if (hovered.value && !reducedMotion) {
        reelController.repeat();
      } else {
        reelController.stop();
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
          borderRadius: BorderRadius.circular(12),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [_duskTop, _duskBottom],
          ),
          border: Border.all(
            color: isHovered ? _lavender : _rimRest,
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: _lavender.withValues(
                alpha: isPressed
                    ? 0.06
                    : isHovered
                        ? 0.24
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
                color: _amber.withValues(alpha: 0.14),
                blurRadius: 12,
              ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(10.8),
          child: Stack(
            children: [
              // Warm study-lamp corner glow + subtle slanted rain-glass streaks
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: _RainyWindowCornerPainter(
                      isHovered: isHovered,
                      amber: _amber,
                      lavender: _lavender,
                    ),
                  ),
                ),
              ),
              Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(10.8),
                  splashColor: _lavender.withValues(alpha: 0.16),
                  highlightColor: _amber.withValues(alpha: 0.08),
                  hoverColor: Colors.transparent,
                  onHighlightChanged: (active) => pressed.value = active,
                  onTap: () => onTapProject?.call(project),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ── Cassette Deck Header ────────────────────────────
                        Row(
                          children: [
                            SizedBox(
                              width: 16,
                              height: 16,
                              child: AnimatedBuilder(
                                animation: reelController,
                                builder: (_, __) => CustomPaint(
                                  painter: _CassetteReelsEmblemPainter(
                                    progress: reelController.value,
                                    isHovered: isHovered,
                                    lavender: _lavender,
                                    amber: _amber,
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
                                  color: _paperMist,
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
                                    color: _amber.withValues(alpha: 0.58),
                                    width: 0.85,
                                  ),
                                ),
                                child: const Text(
                                  '♪ SYNC',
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
                              iconColor: _rainMist,
                            ),
                          ],
                        ),

                        const SizedBox(height: 10),

                        // ── Unobscured Cassette-Window Thumbnail ────────────
                        DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: isHovered
                                  ? _amber.withValues(alpha: 0.72)
                                  : _rimRest,
                              width: 1.0,
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(2),
                            child: AspectRatio(
                              aspectRatio: project.width / project.height,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(6),
                                child: ProjectThumbnailWidget(project: project),
                              ),
                            ),
                          ),
                        ),

                        // ── Lo-Fi Equalizer Waveform Divider ────────────────
                        const SizedBox(height: 9),
                        SizedBox(
                          height: 7,
                          width: double.infinity,
                          child: CustomPaint(
                            painter: _LofiWaveformDividerPainter(
                              isHovered: isHovered,
                              lavender: _lavender,
                              amber: _amber,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),

                        // ── Lo-Fi Metadata Chips ────────────────────────────
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            _LofiChip(
                              icon: Feather.grid,
                              label: '${project.width}×${project.height}',
                              background: chipLavenderBg,
                              foreground: chipLavenderInk,
                              borderColor: _lavender.withValues(alpha: 0.45),
                            ),
                            _LofiChip(
                              icon: Feather.clock,
                              label: _formatLastEdited(context, project.editedAt),
                              background: chipSlateBg,
                              foreground: chipSlateInk,
                              borderColor: _rimRest,
                            ),
                            if (project.frames.length > 1)
                              _LofiChip(
                                icon: Feather.film,
                                label: '${project.frames.length}F',
                                background: chipAmberBg,
                                foreground: chipAmberInk,
                                borderColor: _amber.withValues(alpha: 0.50),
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

class _LofiChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color background;
  final Color foreground;
  final Color borderColor;

  const _LofiChip({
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
        borderRadius: BorderRadius.circular(6),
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

class _RainyWindowCornerPainter extends CustomPainter {
  final bool isHovered;
  final Color amber;
  final Color lavender;

  const _RainyWindowCornerPainter({
    required this.isHovered,
    required this.amber,
    required this.lavender,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Warm study-lamp glow from bottom-left + lavender night mist top-right
    final blLamp = Paint()
      ..shader = RadialGradient(
        colors: [
          amber.withValues(alpha: isHovered ? 0.14 : 0.06),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: Offset(0, size.height), radius: 56));
    canvas.drawCircle(Offset(0, size.height), 56, blLamp);

    final trMist = Paint()
      ..shader = RadialGradient(
        colors: [
          lavender.withValues(alpha: isHovered ? 0.14 : 0.06),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: Offset(size.width, 0), radius: 54));
    canvas.drawCircle(Offset(size.width, 0), 54, trMist);

    // Subtle slanted rain streaks in top-right outer corner
    final rain = Paint()
      ..strokeWidth = 0.85
      ..strokeCap = StrokeCap.round
      ..color = lavender.withValues(alpha: isHovered ? 0.38 : 0.18);
    canvas.drawLine(Offset(size.width - 10, 4), Offset(size.width - 13, 13), rain);
    canvas.drawLine(Offset(size.width - 17, 6), Offset(size.width - 19, 12), rain);
  }

  @override
  bool shouldRepaint(covariant _RainyWindowCornerPainter oldDelegate) =>
      oldDelegate.isHovered != isHovered;
}

class _CassetteReelsEmblemPainter extends CustomPainter {
  final double progress;
  final bool isHovered;
  final Color lavender;
  final Color amber;

  const _CassetteReelsEmblemPainter({
    required this.progress,
    required this.isHovered,
    required this.lavender,
    required this.amber,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rot = progress * math.pi * 2.0;

    // Mini cassette shell outline
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0.8, 2.5, size.width - 1.6, size.height - 5.0),
        const Radius.circular(2.2),
      ),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0
        ..color = isHovered ? amber : lavender.withValues(alpha: 0.85),
    );

    void drawReel(Offset c) {
      final stroke = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.9
        ..color = isHovered ? lavender : amber;
      canvas.drawCircle(c, 2.5, stroke);
      for (var i = 0; i < 3; i++) {
        final a = rot + i * (math.pi * 2.0 / 3);
        canvas.drawLine(c, c + Offset(math.cos(a) * 2.1, math.sin(a) * 2.1), stroke);
      }
    }

    drawReel(Offset(size.width * 0.32, size.height * 0.5));
    drawReel(Offset(size.width * 0.68, size.height * 0.5));
  }

  @override
  bool shouldRepaint(covariant _CassetteReelsEmblemPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.isHovered != isHovered;
}

class _LofiWaveformDividerPainter extends CustomPainter {
  final bool isHovered;
  final Color lavender;
  final Color amber;

  const _LofiWaveformDividerPainter({
    required this.isHovered,
    required this.lavender,
    required this.amber,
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
          lavender.withValues(alpha: alpha),
          amber.withValues(alpha: alpha),
          lavender.withValues(alpha: alpha),
          Colors.transparent,
        ],
      ).createShader(Offset.zero & size);
    canvas.drawLine(Offset(0, cy), Offset(cx - 12, cy), line);
    canvas.drawLine(Offset(cx + 12, cy), Offset(size.width, cy), line);

    // Tiny centered equalizer level bars
    const heights = [2.4, 5.2, 3.6, 5.8, 2.8];
    final barPaint = Paint()
      ..strokeWidth = 1.3
      ..strokeCap = StrokeCap.round
      ..color = (isHovered ? amber : lavender).withValues(alpha: isHovered ? 0.92 : 0.68);
    for (var i = 0; i < heights.length; i++) {
      final bx = cx - 8.0 + i * 4.0;
      final hh = heights[i] * 0.5;
      canvas.drawLine(Offset(bx, cy - hh), Offset(bx, cy + hh), barPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _LofiWaveformDividerPainter oldDelegate) =>
      oldDelegate.isHovered != isHovered;
}
