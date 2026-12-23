import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_vector_icons/flutter_vector_icons.dart';
import 'package:picell/data.dart';

import '../../../../core.dart';
import '../../../../l10n/strings.dart';
import '../project_menu_button.dart';
import '../project_thumbnail.dart';

/// Light Mode flagship card — Daylight Porcelain & Studio Emerald Tile.
/// Features: pure porcelain plate, emerald-to-indigo top-edge daylight accent
/// sheen on hover, sunburst & pixel-spark header emblem, unobscured porcelain
/// bezel thumbnail, emerald-indigo hairline divider, and WCAG AA+ chips.
class LightModeProjectCard extends HookWidget {
  final Project project;
  final Function(Project)? onTapProject;
  final Function(Project)? onDeleteProject;
  final Function(Project)? onEditProject;
  final Function(Project)? onUploadProject;
  final Function(Project)? onUpdateProject;
  final Function(Project)? onDeleteCloudProject;

  const LightModeProjectCard({
    super.key,
    required this.project,
    this.onTapProject,
    this.onDeleteProject,
    this.onEditProject,
    this.onUploadProject,
    this.onUpdateProject,
    this.onDeleteCloudProject,
  });

  static const _porcelainTop = Color(0xFFFFFFFF);
  static const _porcelainBottom = Color(0xFFF4F8F7);
  static const _emerald = Color(0xFF0E7343);
  static const _indigo = Color(0xFF3B52B8);
  static const _ink = Color(0xFF15211E);
  static const _slateMuted = Color(0xFF465954);
  static const _rimRest = Color(0xFFD0DDD8);

  // WCAG AA+ Daylight chip & sync pill tokens (>= 7.0:1)
  static const syncPillBg = Color(0xFFDFF3E8);
  static const syncPillInk = Color(0xFF0B5934);
  static const chipEmeraldBg = Color(0xFFDFF3E8);
  static const chipEmeraldInk = Color(0xFF0B5934);
  static const chipPorcelainBg = Color(0xFFEBF1EF);
  static const chipPorcelainInk = Color(0xFF2E403B);
  static const chipIndigoBg = Color(0xFFE3E8F9);
  static const chipIndigoInk = Color(0xFF263A94);

  @override
  Widget build(BuildContext context) {
    final hovered = useState(false);
    final pressed = useState(false);
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final glowController = useAnimationController(
      duration: const Duration(milliseconds: 320),
    );

    useEffect(() {
      if (hovered.value && !reducedMotion) {
        glowController.forward();
      } else {
        glowController.reverse();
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
          borderRadius: BorderRadius.circular(12),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [_porcelainTop, _porcelainBottom],
          ),
          border: Border.all(
            color: isHovered ? _emerald : _rimRest,
            width: 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: _emerald.withValues(
                alpha: isPressed
                    ? 0.05
                    : isHovered
                        ? 0.16
                        : 0.06,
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
                color: _indigo.withValues(alpha: 0.08),
                blurRadius: 12,
              ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(11),
          child: Stack(
            children: [
              // Subtle top-edge emerald-to-indigo daylight accent line
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: IgnorePointer(
                  child: AnimatedOpacity(
                    duration: animDuration,
                    opacity: isHovered ? 0.90 : 0.30,
                    child: Container(
                      height: 1.5,
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.transparent,
                            _emerald,
                            _indigo,
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(11),
                  splashColor: _emerald.withValues(alpha: 0.12),
                  highlightColor: _indigo.withValues(alpha: 0.06),
                  hoverColor: Colors.transparent,
                  onHighlightChanged: (active) => pressed.value = active,
                  onTap: () => onTapProject?.call(project),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ── Daylight Studio Header ──────────────────────────
                        Row(
                          children: [
                            SizedBox(
                              width: 16,
                              height: 16,
                              child: AnimatedBuilder(
                                animation: glowController,
                                builder: (_, __) => CustomPaint(
                                  painter: _SunburstPixelEmblemPainter(
                                    glow: glowController.value,
                                    emerald: _emerald,
                                    indigo: _indigo,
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
                                  color: _ink,
                                  fontSize: MediaQuery.sizeOf(context).adaptiveValue(
                                    12.0,
                                    {ScreenSize.md: 13.5, ScreenSize.lg: 14.5},
                                  ),
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 0.15,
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
                                    color: _emerald.withValues(alpha: 0.40),
                                    width: 0.85,
                                  ),
                                ),
                                child: const Text(
                                  '● SYNC',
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
                              iconColor: _slateMuted,
                            ),
                          ],
                        ),

                        const SizedBox(height: 10),

                        // ── Unobscured Porcelain-Bezel Thumbnail ────────────
                        DecoratedBox(
                          decoration: BoxDecoration(
                            color: const Color(0xFFF7FAF9),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: isHovered
                                  ? _emerald.withValues(alpha: 0.55)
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

                        // ── Emerald-Indigo Hairline Divider ─────────────────
                        const SizedBox(height: 9),
                        SizedBox(
                          height: 5,
                          width: double.infinity,
                          child: CustomPaint(
                            painter: _DaylightHairlineDividerPainter(
                              isHovered: isHovered,
                              emerald: _emerald,
                              indigo: _indigo,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),

                        // ── Daylight Studio Metadata Chips ──────────────────
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            _DaylightChip(
                              icon: Feather.grid,
                              label: '${project.width}×${project.height}',
                              background: chipEmeraldBg,
                              foreground: chipEmeraldInk,
                              borderColor: _emerald.withValues(alpha: 0.28),
                            ),
                            _DaylightChip(
                              icon: Feather.clock,
                              label: _formatLastEdited(context, project.editedAt),
                              background: chipPorcelainBg,
                              foreground: chipPorcelainInk,
                              borderColor: _rimRest,
                            ),
                            if (project.frames.length > 1)
                              _DaylightChip(
                                icon: Feather.film,
                                label: '${project.frames.length}F',
                                background: chipIndigoBg,
                                foreground: chipIndigoInk,
                                borderColor: _indigo.withValues(alpha: 0.30),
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

class _DaylightChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color background;
  final Color foreground;
  final Color borderColor;

  const _DaylightChip({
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

class _SunburstPixelEmblemPainter extends CustomPainter {
  final double glow;
  final Color emerald;
  final Color indigo;

  const _SunburstPixelEmblemPainter({
    required this.glow,
    required this.emerald,
    required this.indigo,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width * 0.5, size.height * 0.5);
    final coreR = size.shortestSide * 0.22;
    final rayInner = coreR + 1.4;
    final rayOuter = size.shortestSide * (0.43 + glow * 0.04);

    canvas.drawCircle(c, coreR, Paint()..color = emerald);

    final rayPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 1.15
      ..color = Color.lerp(emerald.withValues(alpha: 0.72), indigo, glow * 0.45)!;

    for (var i = 0; i < 8; i++) {
      final a = (i / 8) * math.pi * 2.0 + glow * 0.35;
      canvas.drawLine(
        c + Offset(math.cos(a) * rayInner, math.sin(a) * rayInner),
        c + Offset(math.cos(a) * rayOuter, math.sin(a) * rayOuter),
        rayPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SunburstPixelEmblemPainter oldDelegate) =>
      oldDelegate.glow != glow;
}

class _DaylightHairlineDividerPainter extends CustomPainter {
  final bool isHovered;
  final Color emerald;
  final Color indigo;

  const _DaylightHairlineDividerPainter({
    required this.isHovered,
    required this.emerald,
    required this.indigo,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0) return;
    final cx = size.width * 0.5;
    final cy = size.height * 0.5;
    final alpha = isHovered ? 0.72 : 0.34;

    final line = Paint()
      ..strokeWidth = 0.95
      ..shader = LinearGradient(
        colors: [
          Colors.transparent,
          emerald.withValues(alpha: alpha),
          indigo.withValues(alpha: alpha),
          Colors.transparent,
        ],
      ).createShader(Offset.zero & size);
    canvas.drawLine(Offset(0, cy), Offset(size.width, cy), line);

    // Center emerald pixel square
    canvas.drawRect(
      Rect.fromCenter(center: Offset(cx, cy), width: 3.0, height: 3.0),
      Paint()..color = emerald.withValues(alpha: isHovered ? 0.92 : 0.55),
    );
  }

  @override
  bool shouldRepaint(covariant _DaylightHairlineDividerPainter oldDelegate) =>
      oldDelegate.isHovered != isHovered;
}
