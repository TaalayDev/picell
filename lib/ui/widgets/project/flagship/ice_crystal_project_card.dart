import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_vector_icons/flutter_vector_icons.dart';
import 'package:picell/data.dart';

import '../../../../core.dart';
import '../../../../l10n/strings.dart';
import '../project_menu_button.dart';
import '../project_thumbnail.dart';

/// Ice Crystal flagship card — Subglacial Sapphire-Ice & Frost-Prism Plate.
/// Features: deep ice-cavern sapphire plate, crystalline corner refraction wash
/// & hexagonal crystal facet filigree, custom-painted 16×16 6-point snowflake
/// & frost-prism header emblem, compact mobile-safe `✦ SYNC` pill, unobscured
/// frost-bezel thumbnail, frost-diamond hairline divider, and WCAG AAA chips.
class IceCrystalProjectCard extends HookWidget {
  final Project project;
  final Function(Project)? onTapProject;
  final Function(Project)? onDeleteProject;
  final Function(Project)? onEditProject;
  final Function(Project)? onUploadProject;
  final Function(Project)? onUpdateProject;
  final Function(Project)? onDeleteCloudProject;

  const IceCrystalProjectCard({
    super.key,
    required this.project,
    this.onTapProject,
    this.onDeleteProject,
    this.onEditProject,
    this.onUploadProject,
    this.onUpdateProject,
    this.onDeleteCloudProject,
  });

  static const _iceTop = Color(0xFF10233C);
  static const _iceBottom = Color(0xFF081324);
  static const _frostCyan = Color(0xFF4EE8FF);
  static const _icePeriwinkle = Color(0xFFB8D4FF);
  static const _crystalWhite = Color(0xFFEDF8FF);
  static const _glacierMist = Color(0xFFA9CBE8);
  static const _rimRest = Color(0xFF28486E);

  // WCAG AAA Ice Crystal chip & sync pill tokens on subglacial sapphire
  static const syncPillBg = Color(0xFF0A2B3D);
  static const syncPillInk = Color(0xFF7CF0FF);
  static const chipFrostBg = Color(0xFF0C2A3E);
  static const chipFrostInk = Color(0xFF7CF0FF);
  static const chipGlacierBg = Color(0xFF142B47);
  static const chipGlacierInk = Color(0xFFE0F2FF);
  static const chipPeriwinkleBg = Color(0xFF162A4C);
  static const chipPeriwinkleInk = Color(0xFFCCE0FF);

  @override
  Widget build(BuildContext context) {
    final hovered = useState(false);
    final pressed = useState(false);
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final glintController = useAnimationController(
      duration: const Duration(milliseconds: 2200),
    );

    useEffect(() {
      if (hovered.value && !reducedMotion) {
        glintController.repeat(reverse: true);
      } else {
        glintController.stop();
        glintController.value = 0.0;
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
            colors: [_iceTop, _iceBottom],
          ),
          border: Border.all(
            color: isHovered ? _frostCyan.withValues(alpha: 0.80) : _rimRest,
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
                color: _frostCyan.withValues(alpha: 0.24),
                blurRadius: 14,
              ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(10.8),
          child: Stack(
            children: [
              // Frost refraction corner wash & hexagonal crystal facet filigree
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: _IceFacetCornerPainter(
                      isHovered: isHovered,
                      frostCyan: _frostCyan,
                      icePeriwinkle: _icePeriwinkle,
                    ),
                  ),
                ),
              ),
              Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(10.8),
                  splashColor: _frostCyan.withValues(alpha: 0.14),
                  highlightColor: _icePeriwinkle.withValues(alpha: 0.09),
                  hoverColor: Colors.transparent,
                  onHighlightChanged: (active) => pressed.value = active,
                  onTap: () => onTapProject?.call(project),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ── Subglacial Header ───────────────────────────────
                        Row(
                          children: [
                            SizedBox(
                              width: 16,
                              height: 16,
                              child: AnimatedBuilder(
                                animation: glintController,
                                builder: (_, __) => CustomPaint(
                                  painter: _SnowflakePrismEmblemPainter(
                                    pulse: glintController.value,
                                    isHovered: isHovered,
                                    frostCyan: _frostCyan,
                                    icePeriwinkle: _icePeriwinkle,
                                    crystalWhite: _crystalWhite,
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
                                  color: _crystalWhite,
                                  fontSize: MediaQuery.sizeOf(context).adaptiveValue(
                                    12.0,
                                    {ScreenSize.md: 13.5, ScreenSize.lg: 14.5},
                                  ),
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.3,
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
                                    color: _frostCyan.withValues(alpha: 0.45),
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
                              iconColor: _glacierMist,
                            ),
                          ],
                        ),

                        const SizedBox(height: 10),

                        // ── Unobscured Frost-Bezel Thumbnail ────────────────
                        DecoratedBox(
                          decoration: BoxDecoration(
                            color: const Color(0xFF06101E),
                            borderRadius: BorderRadius.circular(9),
                            border: Border.all(
                              color: isHovered
                                  ? _icePeriwinkle.withValues(alpha: 0.65)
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

                        // ── Ice-Prism Hairline Divider ──────────────────────
                        const SizedBox(height: 9),
                        SizedBox(
                          height: 7,
                          width: double.infinity,
                          child: CustomPaint(
                            painter: _FrostPrismDividerPainter(
                              isHovered: isHovered,
                              frostCyan: _frostCyan,
                              icePeriwinkle: _icePeriwinkle,
                              crystalWhite: _crystalWhite,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),

                        // ── Crystalline Metadata Chips ──────────────────────
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            _IceChip(
                              icon: Feather.grid,
                              label: '${project.width}×${project.height}',
                              background: chipFrostBg,
                              foreground: chipFrostInk,
                              borderColor: _frostCyan.withValues(alpha: 0.34),
                            ),
                            _IceChip(
                              icon: Feather.clock,
                              label: _formatLastEdited(context, project.editedAt),
                              background: chipGlacierBg,
                              foreground: chipGlacierInk,
                              borderColor: _rimRest,
                            ),
                            if (project.frames.length > 1)
                              _IceChip(
                                icon: Feather.film,
                                label: '${project.frames.length}F',
                                background: chipPeriwinkleBg,
                                foreground: chipPeriwinkleInk,
                                borderColor: _icePeriwinkle.withValues(alpha: 0.34),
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

class _IceChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color background;
  final Color foreground;
  final Color borderColor;

  const _IceChip({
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

class _IceFacetCornerPainter extends CustomPainter {
  final bool isHovered;
  final Color frostCyan;
  final Color icePeriwinkle;

  const _IceFacetCornerPainter({
    required this.isHovered,
    required this.frostCyan,
    required this.icePeriwinkle,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final tlGlow = Paint()
      ..shader = RadialGradient(
        colors: [
          frostCyan.withValues(alpha: isHovered ? 0.16 : 0.06),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: Offset.zero, radius: 66));
    canvas.drawCircle(Offset.zero, 66, tlGlow);

    final brGlow = Paint()
      ..shader = RadialGradient(
        colors: [
          icePeriwinkle.withValues(alpha: isHovered ? 0.12 : 0.04),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: Offset(size.width, size.height), radius: 56));
    canvas.drawCircle(Offset(size.width, size.height), 56, brGlow);

    // Subtle hexagonal crystal facet lines in top-right outer corner
    final facetPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.85
      ..strokeCap = StrokeCap.round
      ..color = frostCyan.withValues(alpha: isHovered ? 0.50 : 0.22);
    final facet = Path()
      ..moveTo(size.width - 18, 0)
      ..lineTo(size.width - 9, 8)
      ..lineTo(size.width, 16);
    canvas.drawPath(facet, facetPaint);
    canvas.drawLine(Offset(size.width - 9, 8), Offset(size.width, 3), facetPaint);
  }

  @override
  bool shouldRepaint(covariant _IceFacetCornerPainter oldDelegate) =>
      oldDelegate.isHovered != isHovered;
}

class _SnowflakePrismEmblemPainter extends CustomPainter {
  final double pulse;
  final bool isHovered;
  final Color frostCyan;
  final Color icePeriwinkle;
  final Color crystalWhite;

  const _SnowflakePrismEmblemPainter({
    required this.pulse,
    required this.isHovered,
    required this.frostCyan,
    required this.icePeriwinkle,
    required this.crystalWhite,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width * 0.5;
    final cy = size.height * 0.5;
    final r = 5.4 + (isHovered ? pulse * 0.5 : 0.0);

    // Soft frost halo
    canvas.drawCircle(
      Offset(cx, cy),
      7.2,
      Paint()..color = frostCyan.withValues(alpha: isHovered ? 0.24 : 0.10),
    );

    // 6-point crystalline star spokes
    final spokePaint = Paint()
      ..strokeWidth = 1.15
      ..strokeCap = StrokeCap.round
      ..color = isHovered ? crystalWhite : frostCyan;
    for (var i = 0; i < 6; i++) {
      final a = i * (math.pi / 3.0) - math.pi / 2.0;
      canvas.drawLine(
        Offset(cx, cy),
        Offset(cx + math.cos(a) * r, cy + math.sin(a) * r),
        spokePaint,
      );
    }

    // Center faceted hexagon core
    final hex = Path();
    for (var i = 0; i < 6; i++) {
      final a = i * (math.pi / 3.0) - math.pi / 2.0;
      final px = cx + math.cos(a) * 2.4;
      final py = cy + math.sin(a) * 2.4;
      if (i == 0) {
        hex.moveTo(px, py);
      } else {
        hex.lineTo(px, py);
      }
    }
    hex.close();
    canvas.drawPath(hex, Paint()..color = isHovered ? frostCyan : icePeriwinkle);
  }

  @override
  bool shouldRepaint(covariant _SnowflakePrismEmblemPainter oldDelegate) =>
      oldDelegate.pulse != pulse || oldDelegate.isHovered != isHovered;
}

class _FrostPrismDividerPainter extends CustomPainter {
  final bool isHovered;
  final Color frostCyan;
  final Color icePeriwinkle;
  final Color crystalWhite;

  const _FrostPrismDividerPainter({
    required this.isHovered,
    required this.frostCyan,
    required this.icePeriwinkle,
    required this.crystalWhite,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0) return;
    final cx = size.width * 0.5;
    final cy = size.height * 0.5;
    final alpha = isHovered ? 0.80 : 0.44;

    final line = Paint()
      ..strokeWidth = 0.95
      ..shader = LinearGradient(
        colors: [
          Colors.transparent,
          frostCyan.withValues(alpha: alpha),
          crystalWhite.withValues(alpha: alpha),
          icePeriwinkle.withValues(alpha: alpha),
          Colors.transparent,
        ],
      ).createShader(Offset.zero & size);
    canvas.drawLine(Offset(0, cy), Offset(cx - 8, cy), line);
    canvas.drawLine(Offset(cx + 8, cy), Offset(size.width, cy), line);

    // Centered crystalline diamond
    final diamond = Path()
      ..moveTo(cx, cy - 2.9)
      ..lineTo(cx + 3.2, cy)
      ..lineTo(cx, cy + 2.9)
      ..lineTo(cx - 3.2, cy)
      ..close();
    canvas.drawPath(
      diamond,
      Paint()..color = (isHovered ? crystalWhite : frostCyan).withValues(alpha: isHovered ? 0.96 : 0.84),
    );
  }

  @override
  bool shouldRepaint(covariant _FrostPrismDividerPainter oldDelegate) =>
      oldDelegate.isHovered != isHovered;
}
