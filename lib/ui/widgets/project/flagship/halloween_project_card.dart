import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_vector_icons/flutter_vector_icons.dart';
import 'package:picell/data.dart';

import '../../../../core.dart';
import '../../../../l10n/strings.dart';
import '../project_menu_button.dart';
import '../project_thumbnail.dart';

/// Halloween flagship card — Haunted Manor Grimoire & Jack-o'-Lantern Plate.
/// Features: midnight plum-obsidian plate, candlelit pumpkin glow & delicate
/// top-right cobweb filigree, custom-painted 16×16 glowing Jack-o'-Lantern
/// header emblem, compact mobile-safe `✦ SYNC` pill, unobscured lantern-bezel
/// thumbnail, bat-crest hairline divider, and WCAG AAA Halloween chips.
class HalloweenProjectCard extends HookWidget {
  final Project project;
  final Function(Project)? onTapProject;
  final Function(Project)? onDeleteProject;
  final Function(Project)? onEditProject;
  final Function(Project)? onUploadProject;
  final Function(Project)? onUpdateProject;
  final Function(Project)? onDeleteCloudProject;

  const HalloweenProjectCard({
    super.key,
    required this.project,
    this.onTapProject,
    this.onDeleteProject,
    this.onEditProject,
    this.onUploadProject,
    this.onUpdateProject,
    this.onDeleteCloudProject,
  });

  static const _manorTop = Color(0xFF1D132B);
  static const _manorBottom = Color(0xFF110A1C);
  static const _pumpkinAmber = Color(0xFFFF8B3D);
  static const _spectralMint = Color(0xFF68F29D);
  static const _candleGold = Color(0xFFFFD166);
  static const _boneText = Color(0xFFF7EFE4);
  static const _lavenderMist = Color(0xFFC5B3D6);
  static const _rimRest = Color(0xFF3A2850);

  // WCAG AAA Halloween chip & sync pill tokens on manor obsidian-plum
  static const syncPillBg = Color(0xFF102B1F);
  static const syncPillInk = Color(0xFF7CF8AE);
  static const chipPumpkinBg = Color(0xFF2E1B11);
  static const chipPumpkinInk = Color(0xFFFFB574);
  static const chipManorBg = Color(0xFF261A38);
  static const chipManorInk = Color(0xFFE6D9F2);
  static const chipPotionBg = Color(0xFF122B22);
  static const chipPotionInk = Color(0xFF7CF8AE);

  @override
  Widget build(BuildContext context) {
    final hovered = useState(false);
    final pressed = useState(false);
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final lanternController = useAnimationController(
      duration: const Duration(milliseconds: 2100),
    );

    useEffect(() {
      if (hovered.value && !reducedMotion) {
        lanternController.repeat(reverse: true);
      } else {
        lanternController.stop();
        lanternController.value = 0.0;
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
            colors: [_manorTop, _manorBottom],
          ),
          border: Border.all(
            color: isHovered ? _pumpkinAmber.withValues(alpha: 0.80) : _rimRest,
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(
                alpha: isPressed ? 0.28 : (isHovered ? 0.50 : 0.36),
              ),
              blurRadius: isPressed ? 4 : (isHovered ? 16 : 8),
              offset: Offset(0, isPressed ? 1 : (isHovered ? 5 : 2)),
            ),
            if (isHovered)
              BoxShadow(
                color: _pumpkinAmber.withValues(alpha: 0.24),
                blurRadius: 14,
              ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(10.8),
          child: Stack(
            children: [
              // Candlelit corner wash & delicate cobweb corner filigree
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: _ManorCornerPainter(
                      isHovered: isHovered,
                      pumpkinAmber: _pumpkinAmber,
                      spectralMint: _spectralMint,
                      lavenderMist: _lavenderMist,
                    ),
                  ),
                ),
              ),
              Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(10.8),
                  splashColor: _pumpkinAmber.withValues(alpha: 0.14),
                  highlightColor: _spectralMint.withValues(alpha: 0.08),
                  hoverColor: Colors.transparent,
                  onHighlightChanged: (active) => pressed.value = active,
                  onTap: () => onTapProject?.call(project),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ── Manor Header ────────────────────────────────────
                        Row(
                          children: [
                            SizedBox(
                              width: 16,
                              height: 16,
                              child: AnimatedBuilder(
                                animation: lanternController,
                                builder: (_, __) => CustomPaint(
                                  painter: _JackOLanternEmblemPainter(
                                    pulse: lanternController.value,
                                    isHovered: isHovered,
                                    pumpkinAmber: _pumpkinAmber,
                                    candleGold: _candleGold,
                                    spectralMint: _spectralMint,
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
                                  color: _boneText,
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
                                    color: _spectralMint.withValues(alpha: 0.42),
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
                              iconColor: _lavenderMist,
                            ),
                          ],
                        ),

                        const SizedBox(height: 10),

                        // ── Unobscured Lantern-Bezel Thumbnail ──────────────
                        DecoratedBox(
                          decoration: BoxDecoration(
                            color: const Color(0xFF0C0714),
                            borderRadius: BorderRadius.circular(9),
                            border: Border.all(
                              color: isHovered
                                  ? _pumpkinAmber.withValues(alpha: 0.62)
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

                        // ── Bat-Crest Hairline Divider ──────────────────────
                        const SizedBox(height: 9),
                        SizedBox(
                          height: 7,
                          width: double.infinity,
                          child: CustomPaint(
                            painter: _BatCrestDividerPainter(
                              isHovered: isHovered,
                              pumpkinAmber: _pumpkinAmber,
                              spectralMint: _spectralMint,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),

                        // ── Halloween Metadata Chips ────────────────────────
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            _HallowsChip(
                              icon: Feather.grid,
                              label: '${project.width}×${project.height}',
                              background: chipPumpkinBg,
                              foreground: chipPumpkinInk,
                              borderColor: _pumpkinAmber.withValues(alpha: 0.34),
                            ),
                            _HallowsChip(
                              icon: Feather.clock,
                              label: _formatLastEdited(context, project.editedAt),
                              background: chipManorBg,
                              foreground: chipManorInk,
                              borderColor: _rimRest,
                            ),
                            if (project.frames.length > 1)
                              _HallowsChip(
                                icon: Feather.film,
                                label: '${project.frames.length}F',
                                background: chipPotionBg,
                                foreground: chipPotionInk,
                                borderColor: _spectralMint.withValues(alpha: 0.34),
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

class _HallowsChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color background;
  final Color foreground;
  final Color borderColor;

  const _HallowsChip({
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

class _ManorCornerPainter extends CustomPainter {
  final bool isHovered;
  final Color pumpkinAmber;
  final Color spectralMint;
  final Color lavenderMist;

  const _ManorCornerPainter({
    required this.isHovered,
    required this.pumpkinAmber,
    required this.spectralMint,
    required this.lavenderMist,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final tlGlow = Paint()
      ..shader = RadialGradient(
        colors: [
          pumpkinAmber.withValues(alpha: isHovered ? 0.16 : 0.06),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: Offset.zero, radius: 64));
    canvas.drawCircle(Offset.zero, 64, tlGlow);

    final brGlow = Paint()
      ..shader = RadialGradient(
        colors: [
          spectralMint.withValues(alpha: isHovered ? 0.10 : 0.04),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: Offset(size.width, size.height), radius: 54));
    canvas.drawCircle(Offset(size.width, size.height), 54, brGlow);

    // Subtle geometric cobweb filigree tucked into top-right outer corner
    final webPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.7
      ..color = lavenderMist.withValues(alpha: isHovered ? 0.34 : 0.16);
    final corner = Offset(size.width, 0);
    const webR = 20.0;
    for (var i = 0; i < 4; i++) {
      final a = math.pi * 0.5 + i * (math.pi * 0.5 / 3.0);
      canvas.drawLine(
        corner,
        Offset(corner.dx + math.cos(a) * webR, corner.dy + math.sin(a) * webR),
        webPaint,
      );
    }
    canvas.drawArc(
      Rect.fromCircle(center: corner, radius: 10),
      math.pi * 0.5,
      math.pi * 0.5,
      false,
      webPaint,
    );
    canvas.drawArc(
      Rect.fromCircle(center: corner, radius: 17),
      math.pi * 0.5,
      math.pi * 0.5,
      false,
      webPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _ManorCornerPainter oldDelegate) =>
      oldDelegate.isHovered != isHovered;
}

class _JackOLanternEmblemPainter extends CustomPainter {
  final double pulse;
  final bool isHovered;
  final Color pumpkinAmber;
  final Color candleGold;
  final Color spectralMint;

  const _JackOLanternEmblemPainter({
    required this.pulse,
    required this.isHovered,
    required this.pumpkinAmber,
    required this.candleGold,
    required this.spectralMint,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width * 0.5;
    final cy = size.height * 0.56;
    final glowBoost = isHovered ? 0.14 + pulse * 0.14 : 0.08;

    // Warm outer lantern aura
    canvas.drawCircle(
      Offset(cx, cy),
      7.4,
      Paint()..color = pumpkinAmber.withValues(alpha: glowBoost),
    );

    // Little curved pumpkin stem
    final stemPath = Path()
      ..moveTo(cx - 0.8, cy - 4.8)
      ..quadraticBezierTo(cx, cy - 7.3, cx + 1.6, cy - 7.1);
    canvas.drawPath(
      stemPath,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..strokeCap = StrokeCap.round
        ..color = spectralMint.withValues(alpha: isHovered ? 0.92 : 0.72),
    );

    // Sculpted pumpkin body
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, cy), width: 11.4, height: 9.2),
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(0.0, -0.2),
          colors: [
            isHovered ? candleGold : pumpkinAmber,
            const Color(0xFFD45B12),
          ],
        ).createShader(Rect.fromCenter(center: Offset(cx, cy), width: 11.4, height: 9.2)),
    );

    // Carved glowing eyes & mischievous grin
    final carvePaint = Paint()
      ..color = isHovered
          ? const Color(0xFFFFF5CC)
          : const Color(0xFF1D0D05);
    final leftEye = Path()
      ..moveTo(cx - 3.0, cy - 0.6)
      ..lineTo(cx - 1.8, cy - 2.3)
      ..lineTo(cx - 0.9, cy - 0.6)
      ..close();
    final rightEye = Path()
      ..moveTo(cx + 0.9, cy - 0.6)
      ..lineTo(cx + 1.8, cy - 2.3)
      ..lineTo(cx + 3.0, cy - 0.6)
      ..close();
    canvas.drawPath(leftEye, carvePaint);
    canvas.drawPath(rightEye, carvePaint);

    final grin = Path()
      ..moveTo(cx - 3.0, cy + 1.4)
      ..quadraticBezierTo(cx, cy + 3.4, cx + 3.0, cy + 1.4);
    canvas.drawPath(
      grin,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1
        ..strokeCap = StrokeCap.round
        ..color = carvePaint.color,
    );
  }

  @override
  bool shouldRepaint(covariant _JackOLanternEmblemPainter oldDelegate) =>
      oldDelegate.pulse != pulse || oldDelegate.isHovered != isHovered;
}

class _BatCrestDividerPainter extends CustomPainter {
  final bool isHovered;
  final Color pumpkinAmber;
  final Color spectralMint;

  const _BatCrestDividerPainter({
    required this.isHovered,
    required this.pumpkinAmber,
    required this.spectralMint,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0) return;
    final cx = size.width * 0.5;
    final cy = size.height * 0.52;
    final alpha = isHovered ? 0.78 : 0.42;

    final line = Paint()
      ..strokeWidth = 0.95
      ..shader = LinearGradient(
        colors: [
          Colors.transparent,
          pumpkinAmber.withValues(alpha: alpha),
          spectralMint.withValues(alpha: alpha),
          pumpkinAmber.withValues(alpha: alpha),
          Colors.transparent,
        ],
      ).createShader(Offset.zero & size);
    canvas.drawLine(Offset(0, cy), Offset(cx - 9, cy), line);
    canvas.drawLine(Offset(cx + 9, cy), Offset(size.width, cy), line);

    // Tiny centered bat-wing crest
    final bat = Path()
      ..moveTo(cx - 5.5, cy + 0.8)
      ..quadraticBezierTo(cx - 3.2, cy - 2.6, cx - 0.8, cy - 0.4)
      ..lineTo(cx, cy - 1.6)
      ..lineTo(cx + 0.8, cy - 0.4)
      ..quadraticBezierTo(cx + 3.2, cy - 2.6, cx + 5.5, cy + 0.8)
      ..quadraticBezierTo(cx + 2.4, cy + 0.2, cx, cy + 1.6)
      ..quadraticBezierTo(cx - 2.4, cy + 0.2, cx - 5.5, cy + 0.8)
      ..close();
    canvas.drawPath(
      bat,
      Paint()..color = (isHovered ? spectralMint : pumpkinAmber).withValues(alpha: isHovered ? 0.94 : 0.80),
    );
  }

  @override
  bool shouldRepaint(covariant _BatCrestDividerPainter oldDelegate) =>
      oldDelegate.isHovered != isHovered;
}
