import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_vector_icons/flutter_vector_icons.dart';
import 'package:picell/data.dart';

import '../../../../core.dart';
import '../../../../l10n/strings.dart';
import '../project_menu_button.dart';
import '../project_thumbnail.dart';

/// Golden Hour flagship card — Sunlit Champagne Terrace & Horizon Sun Tile.
/// Features: sunlit champagne-ivory plate, warm upper-left sunbeam wash &
/// honey-amber hover aura, custom-painted radiating rising-sun header emblem,
/// unobscured sun-bezel thumbnail, horizon-sun hairline divider, and WCAG AAA
/// golden-hour chips.
class GoldenHourProjectCard extends HookWidget {
  final Project project;
  final Function(Project)? onTapProject;
  final Function(Project)? onDeleteProject;
  final Function(Project)? onEditProject;
  final Function(Project)? onUploadProject;
  final Function(Project)? onUpdateProject;
  final Function(Project)? onDeleteCloudProject;

  const GoldenHourProjectCard({
    super.key,
    required this.project,
    this.onTapProject,
    this.onDeleteProject,
    this.onEditProject,
    this.onUploadProject,
    this.onUpdateProject,
    this.onDeleteCloudProject,
  });

  static const _champagneTop = Color(0xFFFFFEFA);
  static const _champagneBottom = Color(0xFFFAF0DE);
  static const _amberBronze = Color(0xFF945308);
  static const _terracotta = Color(0xFFAC362B);
  static const _honeyGold = Color(0xFFEAAB36);
  static const _espressoUmber = Color(0xFF342110);
  static const _sienna = Color(0xFF66492F);
  static const _rimRest = Color(0xFFE7D0B0);

  // WCAG AAA Golden Hour chip & sync pill tokens on sunlit ivory
  static const syncPillBg = Color(0xFFFDE9DC);
  static const syncPillInk = Color(0xFF8C271E);
  static const chipAmberBg = Color(0xFFFDF0D6);
  static const chipAmberInk = Color(0xFF7A4204);
  static const chipSandBg = Color(0xFFF5E9D6);
  static const chipSandInk = Color(0xFF4A311A);
  static const chipRoseBg = Color(0xFFFCEAE6);
  static const chipRoseInk = Color(0xFF8C271E);

  @override
  Widget build(BuildContext context) {
    final hovered = useState(false);
    final pressed = useState(false);
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final sunController = useAnimationController(
      duration: const Duration(milliseconds: 2000),
    );

    useEffect(() {
      if (hovered.value && !reducedMotion) {
        sunController.repeat(reverse: true);
      } else {
        sunController.stop();
        sunController.value = 0.0;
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
            colors: [_champagneTop, _champagneBottom],
          ),
          border: Border.all(
            color: isHovered ? _amberBronze : _rimRest,
            width: 1.15,
          ),
          boxShadow: [
            BoxShadow(
              color: _amberBronze.withValues(
                alpha: isPressed
                    ? 0.05
                    : isHovered
                        ? 0.16
                        : 0.06,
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
                color: _honeyGold.withValues(alpha: 0.16),
                blurRadius: 11,
              ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12.85),
          child: Stack(
            children: [
              // Warm upper-left sunbeam corner wash & delicate sunset ray accent
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: _SunbeamCornerPainter(
                      isHovered: isHovered,
                      honeyGold: _honeyGold,
                      terracotta: _terracotta,
                    ),
                  ),
                ),
              ),
              Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(12.85),
                  splashColor: _amberBronze.withValues(alpha: 0.12),
                  highlightColor: _honeyGold.withValues(alpha: 0.09),
                  hoverColor: Colors.transparent,
                  onHighlightChanged: (active) => pressed.value = active,
                  onTap: () => onTapProject?.call(project),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ── Sunlit Header ───────────────────────────────────
                        Row(
                          children: [
                            SizedBox(
                              width: 16,
                              height: 16,
                              child: AnimatedBuilder(
                                animation: sunController,
                                builder: (_, __) => CustomPaint(
                                  painter: _HorizonSunEmblemPainter(
                                    pulse: sunController.value,
                                    isHovered: isHovered,
                                    amberBronze: _amberBronze,
                                    terracotta: _terracotta,
                                    honeyGold: _honeyGold,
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
                                  color: _espressoUmber,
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
                                    color: _terracotta.withValues(alpha: 0.36),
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
                              iconColor: _sienna,
                            ),
                          ],
                        ),

                        const SizedBox(height: 10),

                        // ── Unobscured Sun-Bezel Thumbnail ──────────────────
                        DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(9),
                            border: Border.all(
                              color: isHovered
                                  ? _terracotta.withValues(alpha: 0.58)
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

                        // ── Horizon-Sun Hairline Divider ────────────────────
                        const SizedBox(height: 9),
                        SizedBox(
                          height: 7,
                          width: double.infinity,
                          child: CustomPaint(
                            painter: _HorizonSunDividerPainter(
                              isHovered: isHovered,
                              amberBronze: _amberBronze,
                              terracotta: _terracotta,
                              honeyGold: _honeyGold,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),

                        // ── Golden-Hour Metadata Chips ──────────────────────
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            _GoldenChip(
                              icon: Feather.grid,
                              label: '${project.width}×${project.height}',
                              background: chipAmberBg,
                              foreground: chipAmberInk,
                              borderColor: _amberBronze.withValues(alpha: 0.30),
                            ),
                            _GoldenChip(
                              icon: Feather.clock,
                              label: _formatLastEdited(context, project.editedAt),
                              background: chipSandBg,
                              foreground: chipSandInk,
                              borderColor: _rimRest,
                            ),
                            if (project.frames.length > 1)
                              _GoldenChip(
                                icon: Feather.film,
                                label: '${project.frames.length}F',
                                background: chipRoseBg,
                                foreground: chipRoseInk,
                                borderColor: _terracotta.withValues(alpha: 0.28),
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

class _GoldenChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color background;
  final Color foreground;
  final Color borderColor;

  const _GoldenChip({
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

class _SunbeamCornerPainter extends CustomPainter {
  final bool isHovered;
  final Color honeyGold;
  final Color terracotta;

  const _SunbeamCornerPainter({
    required this.isHovered,
    required this.honeyGold,
    required this.terracotta,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final tlSun = Paint()
      ..shader = RadialGradient(
        colors: [
          honeyGold.withValues(alpha: isHovered ? 0.18 : 0.08),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: Offset.zero, radius: 64));
    canvas.drawCircle(Offset.zero, 64, tlSun);

    final brRose = Paint()
      ..shader = RadialGradient(
        colors: [
          terracotta.withValues(alpha: isHovered ? 0.10 : 0.04),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: Offset(size.width, size.height), radius: 54));
    canvas.drawCircle(Offset(size.width, size.height), 54, brRose);

    // Subtle sunlit arc in top-right outer corner
    final ray = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.85
      ..strokeCap = StrokeCap.round
      ..color = honeyGold.withValues(alpha: isHovered ? 0.56 : 0.24);
    canvas.drawArc(
      Rect.fromCircle(center: Offset(size.width, 0), radius: 13),
      math.pi * 0.52,
      math.pi * 0.46,
      false,
      ray,
    );
  }

  @override
  bool shouldRepaint(covariant _SunbeamCornerPainter oldDelegate) =>
      oldDelegate.isHovered != isHovered;
}

class _HorizonSunEmblemPainter extends CustomPainter {
  final double pulse;
  final bool isHovered;
  final Color amberBronze;
  final Color terracotta;
  final Color honeyGold;

  const _HorizonSunEmblemPainter({
    required this.pulse,
    required this.isHovered,
    required this.amberBronze,
    required this.terracotta,
    required this.honeyGold,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width * 0.5;
    final horizonY = size.height * 0.72;
    final rayLen = 2.2 + (isHovered ? pulse * 1.0 : 0.0);

    // Horizon line
    canvas.drawLine(
      Offset(1.4, horizonY),
      Offset(size.width - 1.4, horizonY),
      Paint()
        ..strokeWidth = 1.0
        ..strokeCap = StrokeCap.round
        ..color = isHovered ? terracotta : amberBronze,
    );

    // Rising golden half-sun dome
    canvas.drawArc(
      Rect.fromCircle(center: Offset(cx, horizonY), radius: 4.0),
      math.pi,
      math.pi,
      true,
      Paint()..color = isHovered ? terracotta : honeyGold,
    );

    // Five delicate sunbeams radiating above horizon
    final rayPaint = Paint()
      ..strokeWidth = 0.95
      ..strokeCap = StrokeCap.round
      ..color = isHovered ? amberBronze : terracotta.withValues(alpha: 0.78);
    for (var i = 0; i < 5; i++) {
      final a = math.pi + (i + 1) * (math.pi / 6.0);
      final p1 = Offset(cx + math.cos(a) * 5.0, horizonY + math.sin(a) * 5.0);
      final p2 = Offset(cx + math.cos(a) * (5.0 + rayLen), horizonY + math.sin(a) * (5.0 + rayLen));
      canvas.drawLine(p1, p2, rayPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _HorizonSunEmblemPainter oldDelegate) =>
      oldDelegate.pulse != pulse || oldDelegate.isHovered != isHovered;
}

class _HorizonSunDividerPainter extends CustomPainter {
  final bool isHovered;
  final Color amberBronze;
  final Color terracotta;
  final Color honeyGold;

  const _HorizonSunDividerPainter({
    required this.isHovered,
    required this.amberBronze,
    required this.terracotta,
    required this.honeyGold,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0) return;
    final cx = size.width * 0.5;
    final cy = size.height * 0.65;
    final alpha = isHovered ? 0.74 : 0.42;

    final line = Paint()
      ..strokeWidth = 0.95
      ..shader = LinearGradient(
        colors: [
          Colors.transparent,
          amberBronze.withValues(alpha: alpha),
          terracotta.withValues(alpha: alpha),
          amberBronze.withValues(alpha: alpha),
          Colors.transparent,
        ],
      ).createShader(Offset.zero & size);
    canvas.drawLine(Offset(0, cy), Offset(cx - 8, cy), line);
    canvas.drawLine(Offset(cx + 8, cy), Offset(size.width, cy), line);

    // Centered rising half-sun arch
    canvas.drawArc(
      Rect.fromCircle(center: Offset(cx, cy), radius: 3.4),
      math.pi,
      math.pi,
      true,
      Paint()..color = (isHovered ? terracotta : honeyGold).withValues(alpha: isHovered ? 0.92 : 0.80),
    );
  }

  @override
  bool shouldRepaint(covariant _HorizonSunDividerPainter oldDelegate) =>
      oldDelegate.isHovered != isHovered;
}
