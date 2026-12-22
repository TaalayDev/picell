import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_vector_icons/flutter_vector_icons.dart';
import 'package:picell/data.dart';

import '../../../../core.dart';
import '../../../../l10n/strings.dart';
import '../project_menu_button.dart';
import '../project_thumbnail.dart';

/// Prismatic flagship card — Optical Obsidian & Dichroic Glass.
/// Features: deep obsidian glass surface, custom-painted iridescent spectral
/// rim that sweeps on hover, animated faceted micro-prism emblem, full-spectrum
/// hairline divider, unobscured thumbnail, and WCAG AA+ refracted chips.
class PrismaticProjectCard extends HookWidget {
  final Project project;
  final Function(Project)? onTapProject;
  final Function(Project)? onDeleteProject;
  final Function(Project)? onEditProject;
  final Function(Project)? onUploadProject;
  final Function(Project)? onUpdateProject;
  final Function(Project)? onDeleteCloudProject;

  const PrismaticProjectCard({
    super.key,
    required this.project,
    this.onTapProject,
    this.onDeleteProject,
    this.onEditProject,
    this.onUploadProject,
    this.onUpdateProject,
    this.onDeleteCloudProject,
  });

  static const _glassTop = Color(0xFF16192C);
  static const _glassBottom = Color(0xFF101222);
  static const _orchid = Color(0xFFE864D4);
  static const _cyan = Color(0xFF38E4FF);
  static const _white = Color(0xFFF7F8FF);
  static const _mist = Color(0xFFC8CEEA);
  static const _rimDim = Color(0xFF343B61);

  static const List<Color> _spectrum = [
    Color(0xFFFF5B7F),
    Color(0xFFFFAE42),
    Color(0xFFFFE45E),
    Color(0xFF4AE396),
    Color(0xFF38E4FF),
    Color(0xFF7B8CFF),
    Color(0xFFE864D4),
    Color(0xFFFF5B7F),
  ];

  // WCAG AA+ refracted chip & sync pill tokens (>= 8.5:1)
  static const syncPillBg = Color(0xFF102836);
  static const syncPillInk = Color(0xFF7AE8FF);
  static const chipOrchidBg = Color(0xFF2C1630);
  static const chipOrchidInk = Color(0xFFF8A8EC);
  static const chipMistBg = Color(0xFF1A2036);
  static const chipMistInk = Color(0xFFD3DAF6);
  static const chipCyanBg = Color(0xFF102935);
  static const chipCyanInk = Color(0xFF7CEBFF);

  @override
  Widget build(BuildContext context) {
    final hovered = useState(false);
    final pressed = useState(false);
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final sheenController = useAnimationController(
      duration: const Duration(milliseconds: 2200),
    );

    useEffect(() {
      if (hovered.value && !reducedMotion) {
        sheenController.repeat();
      } else {
        sheenController.stop();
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
          borderRadius: BorderRadius.circular(14),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [_glassTop, _glassBottom],
          ),
          boxShadow: [
            BoxShadow(
              color: _orchid.withValues(
                alpha: isPressed
                    ? 0.08
                    : isHovered
                        ? 0.28
                        : 0.10,
              ),
              blurRadius: isPressed
                  ? 4
                  : isHovered
                      ? 18
                      : 8,
              offset: Offset(0, isPressed ? 1 : (isHovered ? 4 : 2)),
            ),
            if (isHovered)
              BoxShadow(
                color: _cyan.withValues(alpha: 0.16),
                blurRadius: 14,
              ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: Stack(
            children: [
              // Subtle iridescent dichroic corner sheen + animated spectral border
              Positioned.fill(
                child: IgnorePointer(
                  child: AnimatedBuilder(
                    animation: sheenController,
                    builder: (_, __) => CustomPaint(
                      painter: _DichroicGlassRimPainter(
                        progress: sheenController.value,
                        isHovered: isHovered,
                        dimBorder: _rimDim,
                        spectrum: _spectrum,
                      ),
                    ),
                  ),
                ),
              ),
              Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  splashColor: _orchid.withValues(alpha: 0.16),
                  highlightColor: _cyan.withValues(alpha: 0.08),
                  hoverColor: Colors.transparent,
                  onHighlightChanged: (active) => pressed.value = active,
                  onTap: () => onTapProject?.call(project),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ── Optical Prism Header ────────────────────────────
                        Row(
                          children: [
                            SizedBox(
                              width: 16,
                              height: 16,
                              child: AnimatedBuilder(
                                animation: sheenController,
                                builder: (_, __) => CustomPaint(
                                  painter: _MicroPrismEmblemPainter(
                                    progress: sheenController.value,
                                    isHovered: isHovered,
                                    orchid: _orchid,
                                    cyan: _cyan,
                                    white: _white,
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
                                  color: _white,
                                  fontSize: MediaQuery.sizeOf(context).adaptiveValue(
                                    12.0,
                                    {ScreenSize.md: 13.5, ScreenSize.lg: 14.5},
                                  ),
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.4,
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
                                    color: _cyan.withValues(alpha: 0.65),
                                    width: 0.85,
                                  ),
                                ),
                                child: const Text(
                                  '◈ SYNC',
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
                              iconColor: _mist,
                            ),
                          ],
                        ),

                        const SizedBox(height: 10),

                        // ── Unobscured Spectral-Bezel Thumbnail ─────────────
                        DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(9),
                            border: Border.all(
                              color: isHovered
                                  ? _cyan.withValues(alpha: 0.72)
                                  : _rimDim.withValues(alpha: 0.85),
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

                        // ── Spectral Dispersion Hairline Divider ────────────
                        const SizedBox(height: 9),
                        SizedBox(
                          height: 6,
                          width: double.infinity,
                          child: CustomPaint(
                            painter: _SpectralDividerPainter(
                              isHovered: isHovered,
                              spectrum: _spectrum,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),

                        // ── Refracted Optical Metadata Chips ────────────────
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            _PrismaticChip(
                              icon: Feather.grid,
                              label: '${project.width}×${project.height}',
                              background: chipOrchidBg,
                              foreground: chipOrchidInk,
                              borderColor: _orchid.withValues(alpha: 0.48),
                            ),
                            _PrismaticChip(
                              icon: Feather.clock,
                              label: _formatLastEdited(context, project.editedAt),
                              background: chipMistBg,
                              foreground: chipMistInk,
                              borderColor: _rimDim.withValues(alpha: 0.85),
                            ),
                            if (project.frames.length > 1)
                              _PrismaticChip(
                                icon: Feather.film,
                                label: '${project.frames.length}F',
                                background: chipCyanBg,
                                foreground: chipCyanInk,
                                borderColor: _cyan.withValues(alpha: 0.52),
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

class _PrismaticChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color background;
  final Color foreground;
  final Color borderColor;

  const _PrismaticChip({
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
              letterSpacing: 0.25,
            ),
          ),
        ],
      ),
    );
  }
}

class _DichroicGlassRimPainter extends CustomPainter {
  final double progress;
  final bool isHovered;
  final Color dimBorder;
  final List<Color> spectrum;

  const _DichroicGlassRimPainter({
    required this.progress,
    required this.isHovered,
    required this.dimBorder,
    required this.spectrum,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;

    // Subtle dichroic corner sheen (top-left orchid, bottom-right cyan)
    final tlPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFFE864D4).withValues(alpha: isHovered ? 0.14 : 0.07),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: Offset.zero, radius: 58));
    canvas.drawCircle(Offset.zero, 58, tlPaint);

    final brPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFF38E4FF).withValues(alpha: isHovered ? 0.14 : 0.06),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: Offset(size.width, size.height), radius: 56));
    canvas.drawCircle(Offset(size.width, size.height), 56, brPaint);

    // Sweeping iridescent spectral rim
    final rrect = RRect.fromRectAndRadius(rect.deflate(0.75), const Radius.circular(13.25));
    if (isHovered) {
      final rimPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..shader = SweepGradient(
          colors: spectrum,
          transform: GradientRotation(progress * math.pi * 2.0),
        ).createShader(rect);
      canvas.drawRRect(rrect, rimPaint);
    } else {
      final restPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFFE864D4).withValues(alpha: 0.45),
            dimBorder,
            const Color(0xFF38E4FF).withValues(alpha: 0.45),
          ],
        ).createShader(rect);
      canvas.drawRRect(rrect, restPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _DichroicGlassRimPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.isHovered != isHovered;
}

class _MicroPrismEmblemPainter extends CustomPainter {
  final double progress;
  final bool isHovered;
  final Color orchid;
  final Color cyan;
  final Color white;

  const _MicroPrismEmblemPainter({
    required this.progress,
    required this.isHovered,
    required this.orchid,
    required this.cyan,
    required this.white,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width * 0.5;
    final cy = size.height * 0.5;
    final r = size.shortestSide * 0.44;
    final glint = isHovered ? 0.5 + 0.5 * math.sin(progress * math.pi * 2.0) : 0.25;

    final top = Offset(cx, cy - r);
    final right = Offset(cx + r * 0.86, cy);
    final bottom = Offset(cx, cy + r);
    final left = Offset(cx - r * 0.86, cy);

    // Left facet (orchid tint)
    final leftFacet = Path()
      ..moveTo(top.dx, top.dy)
      ..lineTo(cx, cy)
      ..lineTo(bottom.dx, bottom.dy)
      ..lineTo(left.dx, left.dy)
      ..close();
    canvas.drawPath(leftFacet, Paint()..color = orchid.withValues(alpha: 0.35 + glint * 0.30));

    // Right facet (cyan tint)
    final rightFacet = Path()
      ..moveTo(top.dx, top.dy)
      ..lineTo(right.dx, right.dy)
      ..lineTo(bottom.dx, bottom.dy)
      ..lineTo(cx, cy)
      ..close();
    canvas.drawPath(rightFacet, Paint()..color = cyan.withValues(alpha: 0.30 + (1.0 - glint) * 0.30));

    // Crisp outer diamond rim + specular axis
    final outline = Path()
      ..moveTo(top.dx, top.dy)
      ..lineTo(right.dx, right.dy)
      ..lineTo(bottom.dx, bottom.dy)
      ..lineTo(left.dx, left.dy)
      ..close();
    canvas.drawPath(
      outline,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0
        ..color = white.withValues(alpha: isHovered ? 0.92 : 0.72),
    );
    canvas.drawLine(
      top,
      bottom,
      Paint()
        ..strokeWidth = 0.75
        ..color = white.withValues(alpha: 0.55),
    );
  }

  @override
  bool shouldRepaint(covariant _MicroPrismEmblemPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.isHovered != isHovered;
}

class _SpectralDividerPainter extends CustomPainter {
  final bool isHovered;
  final List<Color> spectrum;

  const _SpectralDividerPainter({
    required this.isHovered,
    required this.spectrum,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cy = size.height * 0.5;
    final alpha = isHovered ? 0.85 : 0.52;
    final paint = Paint()
      ..strokeWidth = 1.15
      ..shader = LinearGradient(
        colors: [
          Colors.transparent,
          ...spectrum.take(7).map((c) => c.withValues(alpha: alpha)),
          Colors.transparent,
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawLine(Offset(0, cy), Offset(size.width, cy), paint);

    // Center white optical diamond node
    final cx = size.width * 0.5;
    final node = Path()
      ..moveTo(cx, cy - 2.3)
      ..lineTo(cx + 2.3, cy)
      ..lineTo(cx, cy + 2.3)
      ..lineTo(cx - 2.3, cy)
      ..close();
    canvas.drawPath(node, Paint()..color = const Color(0xFFF7F8FF).withValues(alpha: isHovered ? 0.95 : 0.72));
  }

  @override
  bool shouldRepaint(covariant _SpectralDividerPainter oldDelegate) =>
      oldDelegate.isHovered != isHovered;
}
