import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_vector_icons/flutter_vector_icons.dart';
import 'package:picell/data.dart';

import '../../../../core.dart';
import '../../../../l10n/strings.dart';
import '../project_menu_button.dart';
import '../project_thumbnail.dart';

/// Deep Sea flagship card — Bathysphere Hull Plate & Bioluminescent Porthole.
/// Features: midnight-abyssal hull gradient, corner sonar/bioluminescent gleam,
/// custom-painted 16×16 glowing jellyfish header emblem, compact mobile-safe
/// `✦ SYNC` pill, unobscured porthole-bezel thumbnail with corner rivets,
/// sonar-wave hairline divider, and WCAG AAA abyssal metadata chips.
class DeepSeaProjectCard extends HookWidget {
  final Project project;
  final Function(Project)? onTapProject;
  final Function(Project)? onDeleteProject;
  final Function(Project)? onEditProject;
  final Function(Project)? onUploadProject;
  final Function(Project)? onUpdateProject;
  final Function(Project)? onDeleteCloudProject;

  const DeepSeaProjectCard({
    super.key,
    required this.project,
    this.onTapProject,
    this.onDeleteProject,
    this.onEditProject,
    this.onUploadProject,
    this.onUpdateProject,
    this.onDeleteCloudProject,
  });

  static const _hullTop = Color(0xFF0E1C32);
  static const _hullBottom = Color(0xFF070F1C);
  static const _bioCyan = Color(0xFF2EF2D4);
  static const _abyssAzure = Color(0xFF58B8FF);
  static const _pearlText = Color(0xFFE4F8FC);
  static const _mistCyan = Color(0xFF9BC4D4);
  static const _rimRest = Color(0xFF223957);

  // WCAG AAA Deep Sea chip & sync pill tokens on abyssal hull
  static const syncPillBg = Color(0xFF0A2932);
  static const syncPillInk = Color(0xFF5BF8E0);
  static const chipBioBg = Color(0xFF0B2732);
  static const chipBioInk = Color(0xFF5CF6DF);
  static const chipHullBg = Color(0xFF12233B);
  static const chipHullInk = Color(0xFFC8E6F0);
  static const chipAzureBg = Color(0xFF0E243D);
  static const chipAzureInk = Color(0xFF87CEFF);

  @override
  Widget build(BuildContext context) {
    final hovered = useState(false);
    final pressed = useState(false);
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final pulseController = useAnimationController(
      duration: const Duration(milliseconds: 2200),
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
            colors: [_hullTop, _hullBottom],
          ),
          border: Border.all(
            color: isHovered ? _bioCyan.withValues(alpha: 0.78) : _rimRest,
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(
                alpha: isPressed ? 0.25 : (isHovered ? 0.48 : 0.34),
              ),
              blurRadius: isPressed ? 4 : (isHovered ? 16 : 8),
              offset: Offset(0, isPressed ? 1 : (isHovered ? 5 : 2)),
            ),
            if (isHovered)
              BoxShadow(
                color: _bioCyan.withValues(alpha: 0.22),
                blurRadius: 14,
              ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12.8),
          child: Stack(
            children: [
              // Corner bioluminescent sonar wash & subtle porthole arc
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: _BathysphereHullPainter(
                      isHovered: isHovered,
                      bioCyan: _bioCyan,
                      abyssAzure: _abyssAzure,
                    ),
                  ),
                ),
              ),
              Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(12.8),
                  splashColor: _bioCyan.withValues(alpha: 0.14),
                  highlightColor: _abyssAzure.withValues(alpha: 0.09),
                  hoverColor: Colors.transparent,
                  onHighlightChanged: (active) => pressed.value = active,
                  onTap: () => onTapProject?.call(project),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ── Bathysphere Header ──────────────────────────────
                        Row(
                          children: [
                            SizedBox(
                              width: 16,
                              height: 16,
                              child: AnimatedBuilder(
                                animation: pulseController,
                                builder: (_, __) => CustomPaint(
                                  painter: _JellyfishEmblemPainter(
                                    pulse: pulseController.value,
                                    isHovered: isHovered,
                                    bioCyan: _bioCyan,
                                    abyssAzure: _abyssAzure,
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
                                  color: _pearlText,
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
                                    color: _bioCyan.withValues(alpha: 0.45),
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
                              iconColor: _mistCyan,
                            ),
                          ],
                        ),

                        const SizedBox(height: 10),

                        // ── Unobscured Porthole-Bezel Thumbnail ─────────────
                        DecoratedBox(
                          decoration: BoxDecoration(
                            color: const Color(0xFF060E1B),
                            borderRadius: BorderRadius.circular(9),
                            border: Border.all(
                              color: isHovered
                                  ? _abyssAzure.withValues(alpha: 0.65)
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

                        // ── Sonar-Wave Hairline Divider ─────────────────────
                        const SizedBox(height: 9),
                        SizedBox(
                          height: 7,
                          width: double.infinity,
                          child: CustomPaint(
                            painter: _SonarDividerPainter(
                              isHovered: isHovered,
                              bioCyan: _bioCyan,
                              abyssAzure: _abyssAzure,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),

                        // ── Abyssal Metadata Chips ──────────────────────────
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            _AbyssalChip(
                              icon: Feather.grid,
                              label: '${project.width}×${project.height}',
                              background: chipBioBg,
                              foreground: chipBioInk,
                              borderColor: _bioCyan.withValues(alpha: 0.34),
                            ),
                            _AbyssalChip(
                              icon: Feather.clock,
                              label: _formatLastEdited(context, project.editedAt),
                              background: chipHullBg,
                              foreground: chipHullInk,
                              borderColor: _rimRest,
                            ),
                            if (project.frames.length > 1)
                              _AbyssalChip(
                                icon: Feather.film,
                                label: '${project.frames.length}F',
                                background: chipAzureBg,
                                foreground: chipAzureInk,
                                borderColor: _abyssAzure.withValues(alpha: 0.34),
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

class _AbyssalChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color background;
  final Color foreground;
  final Color borderColor;

  const _AbyssalChip({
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

class _BathysphereHullPainter extends CustomPainter {
  final bool isHovered;
  final Color bioCyan;
  final Color abyssAzure;

  const _BathysphereHullPainter({
    required this.isHovered,
    required this.bioCyan,
    required this.abyssAzure,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final tlGlow = Paint()
      ..shader = RadialGradient(
        colors: [
          bioCyan.withValues(alpha: isHovered ? 0.16 : 0.06),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: Offset.zero, radius: 66));
    canvas.drawCircle(Offset.zero, 66, tlGlow);

    final brGlow = Paint()
      ..shader = RadialGradient(
        colors: [
          abyssAzure.withValues(alpha: isHovered ? 0.12 : 0.05),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: Offset(size.width, size.height), radius: 56));
    canvas.drawCircle(Offset(size.width, size.height), 56, brGlow);

    // Subtle concentric sonar arc in top-right outer corner
    final arcPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.85
      ..strokeCap = StrokeCap.round
      ..color = bioCyan.withValues(alpha: isHovered ? 0.52 : 0.20);
    canvas.drawArc(
      Rect.fromCircle(center: Offset(size.width, 0), radius: 13),
      math.pi * 0.52,
      math.pi * 0.46,
      false,
      arcPaint,
    );
    canvas.drawArc(
      Rect.fromCircle(center: Offset(size.width, 0), radius: 19),
      math.pi * 0.56,
      math.pi * 0.38,
      false,
      arcPaint..color = abyssAzure.withValues(alpha: isHovered ? 0.34 : 0.12),
    );
  }

  @override
  bool shouldRepaint(covariant _BathysphereHullPainter oldDelegate) =>
      oldDelegate.isHovered != isHovered;
}

class _JellyfishEmblemPainter extends CustomPainter {
  final double pulse;
  final bool isHovered;
  final Color bioCyan;
  final Color abyssAzure;

  const _JellyfishEmblemPainter({
    required this.pulse,
    required this.isHovered,
    required this.bioCyan,
    required this.abyssAzure,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width * 0.5;
    final bellY = size.height * 0.48 - (isHovered ? pulse * 0.6 : 0.0);
    final bellR = 4.6 + (isHovered ? pulse * 0.35 : 0.0);

    // Soft outer halo
    canvas.drawCircle(
      Offset(cx, bellY - 0.5),
      bellR + 2.4,
      Paint()
        ..color = bioCyan.withValues(alpha: isHovered ? 0.24 : 0.12),
    );

    // Translucent scalloped jellyfish bell
    canvas.drawArc(
      Rect.fromCircle(center: Offset(cx, bellY), radius: bellR),
      math.pi,
      math.pi,
      true,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(0.0, -0.35),
          colors: [
            bioCyan,
            abyssAzure.withValues(alpha: 0.88),
          ],
        ).createShader(Rect.fromCircle(center: Offset(cx, bellY), radius: bellR)),
    );

    // Bright inner bioluminescent nucleus
    canvas.drawCircle(
      Offset(cx, bellY - 1.5),
      1.3,
      Paint()..color = const Color(0xFFE4F8FC).withValues(alpha: isHovered ? 0.96 : 0.78),
    );

    // Three delicate trailing tentacles
    final tentaclePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9
      ..strokeCap = StrokeCap.round
      ..color = isHovered ? bioCyan : abyssAzure.withValues(alpha: 0.85);
    const offsets = [-2.4, 0.0, 2.4];
    for (var i = 0; i < offsets.length; i++) {
      final ox = cx + offsets[i];
      final sway = math.sin(pulse * math.pi + i * 1.1) * (isHovered ? 0.9 : 0.35);
      final path = Path()
        ..moveTo(ox, bellY + 0.3)
        ..quadraticBezierTo(ox + sway, bellY + 3.2, ox - sway * 0.6, size.height - 1.2);
      canvas.drawPath(path, tentaclePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _JellyfishEmblemPainter oldDelegate) =>
      oldDelegate.pulse != pulse || oldDelegate.isHovered != isHovered;
}

class _SonarDividerPainter extends CustomPainter {
  final bool isHovered;
  final Color bioCyan;
  final Color abyssAzure;

  const _SonarDividerPainter({
    required this.isHovered,
    required this.bioCyan,
    required this.abyssAzure,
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
          abyssAzure.withValues(alpha: alpha),
          bioCyan.withValues(alpha: alpha),
          abyssAzure.withValues(alpha: alpha),
          Colors.transparent,
        ],
      ).createShader(Offset.zero & size);
    canvas.drawLine(Offset(0, cy), Offset(cx - 8, cy), line);
    canvas.drawLine(Offset(cx + 8, cy), Offset(size.width, cy), line);

    // Centered sonar ping rings + core dot
    canvas.drawCircle(
      Offset(cx, cy),
      3.0,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8
        ..color = abyssAzure.withValues(alpha: isHovered ? 0.76 : 0.45),
    );
    canvas.drawCircle(
      Offset(cx, cy),
      1.4,
      Paint()..color = bioCyan.withValues(alpha: isHovered ? 0.95 : 0.80),
    );
  }

  @override
  bool shouldRepaint(covariant _SonarDividerPainter oldDelegate) =>
      oldDelegate.isHovered != isHovered;
}
