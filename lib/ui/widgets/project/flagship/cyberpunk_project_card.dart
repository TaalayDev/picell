import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_vector_icons/flutter_vector_icons.dart';
import 'package:picell/data.dart';

import '../../../../core.dart';
import '../../../../l10n/strings.dart';
import '../project_menu_button.dart';
import '../project_thumbnail.dart';

/// Cyberpunk flagship card — Night-City Cyberdeck HUD Tile.
/// Features: brushed obsidian-indigo plate, crisp HUD corner L-brackets &
/// cyan/crimson neon aura on hover, custom-painted pulsing hex-core microchip
/// header emblem, unobscured HUD-bezel thumbnail, circuit-trace hairline
/// divider, and WCAG AAA telemetry chips.
class CyberpunkProjectCard extends HookWidget {
  final Project project;
  final Function(Project)? onTapProject;
  final Function(Project)? onDeleteProject;
  final Function(Project)? onEditProject;
  final Function(Project)? onUploadProject;
  final Function(Project)? onUpdateProject;
  final Function(Project)? onDeleteCloudProject;

  const CyberpunkProjectCard({
    super.key,
    required this.project,
    this.onTapProject,
    this.onDeleteProject,
    this.onEditProject,
    this.onUploadProject,
    this.onUpdateProject,
    this.onDeleteCloudProject,
  });

  static const _deckTop = Color(0xFF121728);
  static const _deckBottom = Color(0xFF0B0E1A);
  static const _cyan = Color(0xFF2CE8F5);
  static const _crimson = Color(0xFFFF4D79);
  static const _iceWhite = Color(0xFFEAF4FF);
  static const _steelBlue = Color(0xFF9BB4D4);
  static const _rimRest = Color(0xFF2A3554);

  // WCAG AAA Cyberdeck chip & sync pill tokens
  static const syncPillBg = Color(0xFF2E101D);
  static const syncPillInk = Color(0xFFFF9CB6);
  static const chipCyanBg = Color(0xFF0C2530);
  static const chipCyanInk = Color(0xFF8CF3FF);
  static const chipSlateBg = Color(0xFF1A2236);
  static const chipSlateInk = Color(0xFFCFE0F7);
  static const chipVoltBg = Color(0xFF2B240C);
  static const chipVoltInk = Color(0xFFFBE68B);

  @override
  Widget build(BuildContext context) {
    final hovered = useState(false);
    final pressed = useState(false);
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final pulseController = useAnimationController(
      duration: const Duration(milliseconds: 1800),
    );

    useEffect(() {
      if (hovered.value && !reducedMotion) {
        pulseController.repeat(reverse: true);
      } else {
        pulseController.stop();
        pulseController.value = 0.0;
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
          borderRadius: BorderRadius.circular(6),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [_deckTop, _deckBottom],
          ),
          border: Border.all(
            color: isHovered ? _cyan : _rimRest,
            width: 1.25,
          ),
          boxShadow: [
            BoxShadow(
              color: _cyan.withValues(
                alpha: isPressed
                    ? 0.06
                    : isHovered
                        ? 0.24
                        : 0.07,
              ),
              blurRadius: isPressed
                  ? 4
                  : isHovered
                      ? 16
                      : 6,
              offset: Offset(0, isPressed ? 1 : (isHovered ? 4 : 2)),
            ),
            if (isHovered)
              BoxShadow(
                color: _crimson.withValues(alpha: 0.14),
                blurRadius: 12,
              ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(4.75),
          child: Stack(
            children: [
              // Crisp HUD corner L-brackets & subtle cyberdeck corner aura
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: _CyberdeckHudCornerPainter(
                      isHovered: isHovered,
                      cyan: _cyan,
                      crimson: _crimson,
                    ),
                  ),
                ),
              ),
              Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(4.75),
                  splashColor: _cyan.withValues(alpha: 0.16),
                  highlightColor: _crimson.withValues(alpha: 0.08),
                  hoverColor: Colors.transparent,
                  onHighlightChanged: (active) => pressed.value = active,
                  onTap: () => onTapProject?.call(project),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ── Cyberdeck HUD Header ────────────────────────────
                        Row(
                          children: [
                            SizedBox(
                              width: 16,
                              height: 16,
                              child: AnimatedBuilder(
                                animation: pulseController,
                                builder: (_, __) => CustomPaint(
                                  painter: _CyberHexCoreEmblemPainter(
                                    pulse: pulseController.value,
                                    isHovered: isHovered,
                                    cyan: _cyan,
                                    crimson: _crimson,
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
                                  color: _iceWhite,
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
                                  borderRadius: BorderRadius.circular(4),
                                  border: Border.all(
                                    color: _crimson.withValues(alpha: 0.58),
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
                              iconColor: _steelBlue,
                            ),
                          ],
                        ),

                        const SizedBox(height: 10),

                        // ── Unobscured HUD-Bezel Thumbnail ──────────────────
                        DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(5),
                            border: Border.all(
                              color: isHovered
                                  ? _crimson.withValues(alpha: 0.78)
                                  : _rimRest,
                              width: 1.0,
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(2),
                            child: AspectRatio(
                              aspectRatio: project.width / project.height,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(3.5),
                                child: ProjectThumbnailWidget(project: project),
                              ),
                            ),
                          ),
                        ),

                        // ── Circuit-Trace Hairline Divider ──────────────────
                        const SizedBox(height: 9),
                        SizedBox(
                          height: 7,
                          width: double.infinity,
                          child: CustomPaint(
                            painter: _CyberCircuitDividerPainter(
                              isHovered: isHovered,
                              cyan: _cyan,
                              crimson: _crimson,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),

                        // ── Telemetry Metadata Chips ────────────────────────
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            _CyberChip(
                              icon: Feather.grid,
                              label: '${project.width}×${project.height}',
                              background: chipCyanBg,
                              foreground: chipCyanInk,
                              borderColor: _cyan.withValues(alpha: 0.42),
                            ),
                            _CyberChip(
                              icon: Feather.clock,
                              label: _formatLastEdited(context, project.editedAt),
                              background: chipSlateBg,
                              foreground: chipSlateInk,
                              borderColor: _rimRest,
                            ),
                            if (project.frames.length > 1)
                              _CyberChip(
                                icon: Feather.film,
                                label: '${project.frames.length}F',
                                background: chipVoltBg,
                                foreground: chipVoltInk,
                                borderColor: chipVoltInk.withValues(alpha: 0.44),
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

class _CyberChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color background;
  final Color foreground;
  final Color borderColor;

  const _CyberChip({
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
        borderRadius: BorderRadius.circular(4),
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

class _CyberdeckHudCornerPainter extends CustomPainter {
  final bool isHovered;
  final Color cyan;
  final Color crimson;

  const _CyberdeckHudCornerPainter({
    required this.isHovered,
    required this.cyan,
    required this.crimson,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final tlGlow = Paint()
      ..shader = RadialGradient(
        colors: [
          cyan.withValues(alpha: isHovered ? 0.13 : 0.05),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: Offset.zero, radius: 56));
    canvas.drawCircle(Offset.zero, 56, tlGlow);

    final brGlow = Paint()
      ..shader = RadialGradient(
        colors: [
          crimson.withValues(alpha: isHovered ? 0.12 : 0.05),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: Offset(size.width, size.height), radius: 56));
    canvas.drawCircle(Offset(size.width, size.height), 56, brGlow);

    // Crisp HUD corner L-brackets (top-right & bottom-left)
    final bracket = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.15
      ..color = (isHovered ? cyan : crimson).withValues(alpha: isHovered ? 0.62 : 0.28);

    const len = 9.0;
    const inset = 3.5;
    canvas.drawLine(Offset(size.width - inset - len, inset), Offset(size.width - inset, inset), bracket);
    canvas.drawLine(Offset(size.width - inset, inset), Offset(size.width - inset, inset + len), bracket);

    canvas.drawLine(Offset(inset, size.height - inset - len), Offset(inset, size.height - inset), bracket);
    canvas.drawLine(Offset(inset, size.height - inset), Offset(inset + len, size.height - inset), bracket);
  }

  @override
  bool shouldRepaint(covariant _CyberdeckHudCornerPainter oldDelegate) =>
      oldDelegate.isHovered != isHovered;
}

class _CyberHexCoreEmblemPainter extends CustomPainter {
  final double pulse;
  final bool isHovered;
  final Color cyan;
  final Color crimson;

  const _CyberHexCoreEmblemPainter({
    required this.pulse,
    required this.isHovered,
    required this.cyan,
    required this.crimson,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width * 0.5, size.height * 0.5);
    const r = 6.2;
    const step = math.pi / 3.0;

    final hex = Path();
    for (var i = 0; i < 6; i++) {
      final a = i * step - math.pi * 0.5;
      final pt = c + Offset(math.cos(a) * r, math.sin(a) * r);
      if (i == 0) {
        hex.moveTo(pt.dx, pt.dy);
      } else {
        hex.lineTo(pt.dx, pt.dy);
      }
    }
    hex.close();

    canvas.drawPath(
      hex,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.15
        ..color = isHovered ? crimson : cyan,
    );

    final coreAlpha = isHovered ? (0.65 + 0.35 * pulse) : 0.80;
    canvas.drawCircle(
      c,
      2.3,
      Paint()..color = (isHovered ? cyan : crimson).withValues(alpha: coreAlpha),
    );
  }

  @override
  bool shouldRepaint(covariant _CyberHexCoreEmblemPainter oldDelegate) =>
      oldDelegate.pulse != pulse || oldDelegate.isHovered != isHovered;
}

class _CyberCircuitDividerPainter extends CustomPainter {
  final bool isHovered;
  final Color cyan;
  final Color crimson;

  const _CyberCircuitDividerPainter({
    required this.isHovered,
    required this.cyan,
    required this.crimson,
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
          cyan.withValues(alpha: alpha),
          crimson.withValues(alpha: alpha),
          cyan.withValues(alpha: alpha),
          Colors.transparent,
        ],
      ).createShader(Offset.zero & size);
    canvas.drawLine(Offset(0, cy), Offset(cx - 10, cy), line);
    canvas.drawLine(Offset(cx + 10, cy), Offset(size.width, cy), line);

    // Three micro circuit nodes
    final nodeColor = (isHovered ? cyan : crimson).withValues(alpha: isHovered ? 0.92 : 0.74);
    final nodePaint = Paint()..color = nodeColor;
    canvas.drawCircle(Offset(cx - 5.5, cy), 1.3, nodePaint);
    canvas.drawRect(Rect.fromCenter(center: Offset(cx, cy), width: 3.4, height: 3.4), nodePaint);
    canvas.drawCircle(Offset(cx + 5.5, cy), 1.3, nodePaint);
  }

  @override
  bool shouldRepaint(covariant _CyberCircuitDividerPainter oldDelegate) =>
      oldDelegate.isHovered != isHovered;
}
