import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_vector_icons/flutter_vector_icons.dart';
import 'package:picell/data.dart';

import '../../../../core.dart';
import '../../../../l10n/strings.dart';
import '../project_menu_button.dart';
import '../project_thumbnail.dart';

/// Arctic Aurora flagship card — Glacier-Glass Snow Plate & Borealis Prism.
/// Features: snow-to-glacier-ice glass plate, pastel emerald-cyan corner aurora
/// wash & crystal facet accent, custom-painted 16×16 aurora ribbon & ice-prism
/// header emblem, compact mobile-safe `✦ SYNC` pill, unobscured glacier-bezel
/// thumbnail, ice-diamond hairline divider, and WCAG AAA Nordic metadata chips.
class ArcticAuroraProjectCard extends HookWidget {
  final Project project;
  final Function(Project)? onTapProject;
  final Function(Project)? onDeleteProject;
  final Function(Project)? onEditProject;
  final Function(Project)? onUploadProject;
  final Function(Project)? onUpdateProject;
  final Function(Project)? onDeleteCloudProject;

  const ArcticAuroraProjectCard({
    super.key,
    required this.project,
    this.onTapProject,
    this.onDeleteProject,
    this.onEditProject,
    this.onUploadProject,
    this.onUpdateProject,
    this.onDeleteCloudProject,
  });

  static const _snowTop = Color(0xFFFFFFFF);
  static const _glacierBottom = Color(0xFFEDF8FA);
  static const _borealisEmerald = Color(0xFF066E59);
  static const _fjordSapphire = Color(0xFF0D5E8C);
  static const _auroraMint = Color(0xFF1CD4A3);
  static const _polarCyan = Color(0xFF2CC4EC);
  static const _polarNavy = Color(0xFF072A3D);
  static const _glacierSlate = Color(0xFF2B576E);
  static const _rimRest = Color(0xFFBDDFE6);

  // WCAG AAA Arctic Aurora chip & sync pill tokens on glacial snow
  static const syncPillBg = Color(0xFFD8F5EE);
  static const syncPillInk = Color(0xFF045242);
  static const chipAuroraBg = Color(0xFFDCF6F0);
  static const chipAuroraInk = Color(0xFF045242);
  static const chipGlacierBg = Color(0xFFE6F2F6);
  static const chipGlacierInk = Color(0xFF0B3952);
  static const chipFjordBg = Color(0xFFDCEFF8);
  static const chipFjordInk = Color(0xFF07456B);

  @override
  Widget build(BuildContext context) {
    final hovered = useState(false);
    final pressed = useState(false);
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final auroraController = useAnimationController(
      duration: const Duration(milliseconds: 2200),
    );

    useEffect(() {
      if (hovered.value && !reducedMotion) {
        auroraController.repeat(reverse: true);
      } else {
        auroraController.stop();
        auroraController.value = 0.0;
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
            colors: [_snowTop, _glacierBottom],
          ),
          border: Border.all(
            color: isHovered ? _borealisEmerald : _rimRest,
            width: 1.15,
          ),
          boxShadow: [
            BoxShadow(
              color: _borealisEmerald.withValues(
                alpha: isPressed ? 0.05 : (isHovered ? 0.16 : 0.06),
              ),
              blurRadius: isPressed ? 4 : (isHovered ? 15 : 6),
              offset: Offset(0, isPressed ? 1 : (isHovered ? 4 : 2)),
            ),
            if (isHovered)
              BoxShadow(
                color: _polarCyan.withValues(alpha: 0.16),
                blurRadius: 12,
              ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12.85),
          child: Stack(
            children: [
              // Pastel aurora corner wash & subtle ice-prism facet lines
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: _GlacierCornerPainter(
                      isHovered: isHovered,
                      auroraMint: _auroraMint,
                      polarCyan: _polarCyan,
                      fjordSapphire: _fjordSapphire,
                    ),
                  ),
                ),
              ),
              Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(12.85),
                  splashColor: _borealisEmerald.withValues(alpha: 0.12),
                  highlightColor: _polarCyan.withValues(alpha: 0.09),
                  hoverColor: Colors.transparent,
                  onHighlightChanged: (active) => pressed.value = active,
                  onTap: () => onTapProject?.call(project),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ── Glacier Header ──────────────────────────────────
                        Row(
                          children: [
                            SizedBox(
                              width: 16,
                              height: 16,
                              child: AnimatedBuilder(
                                animation: auroraController,
                                builder: (_, __) => CustomPaint(
                                  painter: _AuroraPrismEmblemPainter(
                                    pulse: auroraController.value,
                                    isHovered: isHovered,
                                    borealisEmerald: _borealisEmerald,
                                    auroraMint: _auroraMint,
                                    polarCyan: _polarCyan,
                                    fjordSapphire: _fjordSapphire,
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
                                  color: _polarNavy,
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
                                    color: _borealisEmerald.withValues(alpha: 0.36),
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
                              iconColor: _glacierSlate,
                            ),
                          ],
                        ),

                        const SizedBox(height: 10),

                        // ── Unobscured Glacier-Bezel Thumbnail ──────────────
                        DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(9),
                            border: Border.all(
                              color: isHovered
                                  ? _fjordSapphire.withValues(alpha: 0.56)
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

                        // ── Aurora-Wave Hairline Divider ────────────────────
                        const SizedBox(height: 9),
                        SizedBox(
                          height: 7,
                          width: double.infinity,
                          child: CustomPaint(
                            painter: _AuroraDividerPainter(
                              isHovered: isHovered,
                              borealisEmerald: _borealisEmerald,
                              polarCyan: _polarCyan,
                              fjordSapphire: _fjordSapphire,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),

                        // ── Nordic Metadata Chips ───────────────────────────
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            _AuroraChip(
                              icon: Feather.grid,
                              label: '${project.width}×${project.height}',
                              background: chipAuroraBg,
                              foreground: chipAuroraInk,
                              borderColor: _borealisEmerald.withValues(alpha: 0.30),
                            ),
                            _AuroraChip(
                              icon: Feather.clock,
                              label: _formatLastEdited(context, project.editedAt),
                              background: chipGlacierBg,
                              foreground: chipGlacierInk,
                              borderColor: _rimRest,
                            ),
                            if (project.frames.length > 1)
                              _AuroraChip(
                                icon: Feather.film,
                                label: '${project.frames.length}F',
                                background: chipFjordBg,
                                foreground: chipFjordInk,
                                borderColor: _fjordSapphire.withValues(alpha: 0.28),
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

class _AuroraChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color background;
  final Color foreground;
  final Color borderColor;

  const _AuroraChip({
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

class _GlacierCornerPainter extends CustomPainter {
  final bool isHovered;
  final Color auroraMint;
  final Color polarCyan;
  final Color fjordSapphire;

  const _GlacierCornerPainter({
    required this.isHovered,
    required this.auroraMint,
    required this.polarCyan,
    required this.fjordSapphire,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final tlGlow = Paint()
      ..shader = RadialGradient(
        colors: [
          auroraMint.withValues(alpha: isHovered ? 0.16 : 0.07),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: Offset.zero, radius: 66));
    canvas.drawCircle(Offset.zero, 66, tlGlow);

    final brGlow = Paint()
      ..shader = RadialGradient(
        colors: [
          polarCyan.withValues(alpha: isHovered ? 0.13 : 0.05),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: Offset(size.width, size.height), radius: 56));
    canvas.drawCircle(Offset(size.width, size.height), 56, brGlow);

    // Subtle crystal facet lines in top-right outer corner
    final facetPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8
      ..strokeCap = StrokeCap.round
      ..color = fjordSapphire.withValues(alpha: isHovered ? 0.42 : 0.18);
    final facet = Path()
      ..moveTo(size.width - 18, 0)
      ..lineTo(size.width - 8, 9)
      ..lineTo(size.width, 16);
    canvas.drawPath(facet, facetPaint);
    canvas.drawLine(
      Offset(size.width - 8, 9),
      Offset(size.width, 4),
      facetPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _GlacierCornerPainter oldDelegate) =>
      oldDelegate.isHovered != isHovered;
}

class _AuroraPrismEmblemPainter extends CustomPainter {
  final double pulse;
  final bool isHovered;
  final Color borealisEmerald;
  final Color auroraMint;
  final Color polarCyan;
  final Color fjordSapphire;

  const _AuroraPrismEmblemPainter({
    required this.pulse,
    required this.isHovered,
    required this.borealisEmerald,
    required this.auroraMint,
    required this.polarCyan,
    required this.fjordSapphire,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width * 0.5;
    final cy = size.height * 0.52;
    final sway = isHovered ? math.sin(pulse * math.pi) * 1.1 : 0.0;

    // Sweeping borealis ribbon arch behind prism
    final ribbon = Path()
      ..moveTo(1.2, size.height * 0.68)
      ..quadraticBezierTo(cx - 2.0, 2.2 - sway, cx + 1.5, 4.6 + sway * 0.5)
      ..quadraticBezierTo(size.width - 2.2, 6.2 - sway * 0.6, size.width - 1.2, size.height * 0.36);
    canvas.drawPath(
      ribbon,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..strokeCap = StrokeCap.round
        ..shader = LinearGradient(
          colors: [auroraMint, polarCyan, fjordSapphire],
        ).createShader(Offset.zero & size),
    );

    // Faceted glacier diamond prism
    final prism = Path()
      ..moveTo(cx, cy - 4.4)
      ..lineTo(cx + 3.4, cy + 0.4)
      ..lineTo(cx, cy + 5.0)
      ..lineTo(cx - 3.4, cy + 0.4)
      ..close();
    canvas.drawPath(
      prism,
      Paint()..color = isHovered ? borealisEmerald : fjordSapphire.withValues(alpha: 0.88),
    );
    canvas.drawLine(
      Offset(cx, cy - 3.6),
      Offset(cx, cy + 4.2),
      Paint()
        ..strokeWidth = 0.8
        ..color = Colors.white.withValues(alpha: 0.72),
    );
  }

  @override
  bool shouldRepaint(covariant _AuroraPrismEmblemPainter oldDelegate) =>
      oldDelegate.pulse != pulse || oldDelegate.isHovered != isHovered;
}

class _AuroraDividerPainter extends CustomPainter {
  final bool isHovered;
  final Color borealisEmerald;
  final Color polarCyan;
  final Color fjordSapphire;

  const _AuroraDividerPainter({
    required this.isHovered,
    required this.borealisEmerald,
    required this.polarCyan,
    required this.fjordSapphire,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0) return;
    final cx = size.width * 0.5;
    final cy = size.height * 0.5;
    final alpha = isHovered ? 0.76 : 0.42;

    final line = Paint()
      ..strokeWidth = 0.95
      ..shader = LinearGradient(
        colors: [
          Colors.transparent,
          borealisEmerald.withValues(alpha: alpha),
          polarCyan.withValues(alpha: alpha),
          fjordSapphire.withValues(alpha: alpha),
          Colors.transparent,
        ],
      ).createShader(Offset.zero & size);
    canvas.drawLine(Offset(0, cy), Offset(cx - 8, cy), line);
    canvas.drawLine(Offset(cx + 8, cy), Offset(size.width, cy), line);

    // Centered ice-crystal diamond
    final diamond = Path()
      ..moveTo(cx, cy - 2.8)
      ..lineTo(cx + 3.2, cy)
      ..lineTo(cx, cy + 2.8)
      ..lineTo(cx - 3.2, cy)
      ..close();
    canvas.drawPath(
      diamond,
      Paint()..color = (isHovered ? borealisEmerald : fjordSapphire).withValues(alpha: isHovered ? 0.92 : 0.78),
    );
  }

  @override
  bool shouldRepaint(covariant _AuroraDividerPainter oldDelegate) =>
      oldDelegate.isHovered != isHovered;
}
