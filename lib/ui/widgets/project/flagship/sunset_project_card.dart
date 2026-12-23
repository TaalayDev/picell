import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_vector_icons/flutter_vector_icons.dart';
import 'package:picell/data.dart';

import '../../../../core.dart';
import '../../../../l10n/strings.dart';
import '../project_menu_button.dart';
import '../project_thumbnail.dart';

/// Sunset flagship card — Alpenglow Canyon & Painted Dusk Plate.
/// Features: blush-alabaster plate, coral-apricot corner sunset wash & horizon
/// arc filigree, custom-painted 16×16 setting mesa sun header emblem, compact
/// mobile-safe `✦ SYNC` pill, unobscured alpenglow-bezel thumbnail, setting-sun
/// hairline divider, and WCAG AAA desert dusk metadata chips.
class SunsetProjectCard extends HookWidget {
  final Project project;
  final Function(Project)? onTapProject;
  final Function(Project)? onDeleteProject;
  final Function(Project)? onEditProject;
  final Function(Project)? onUploadProject;
  final Function(Project)? onUpdateProject;
  final Function(Project)? onDeleteCloudProject;

  const SunsetProjectCard({
    super.key,
    required this.project,
    this.onTapProject,
    this.onDeleteProject,
    this.onEditProject,
    this.onUploadProject,
    this.onUpdateProject,
    this.onDeleteCloudProject,
  });

  static const _blushTop = Color(0xFFFFFDFA);
  static const _blushBottom = Color(0xFFFCEAE3);
  static const _vermilion = Color(0xFFB83227);
  static const _twilightPlum = Color(0xFF6F2873);
  static const _apricotCoral = Color(0xFFF28B5B);
  static const _duskUmber = Color(0xFF361926);
  static const _mauveClay = Color(0xFF6B3E4E);
  static const _rimRest = Color(0xFFEAC2B8);

  // WCAG AAA Sunset chip & sync pill tokens on blush alabaster
  static const syncPillBg = Color(0xFFFDE5DF);
  static const syncPillInk = Color(0xFF871E16);
  static const chipCrimsonBg = Color(0xFFFDE8E2);
  static const chipCrimsonInk = Color(0xFF871E16);
  static const chipBlushBg = Color(0xFFF7E8E4);
  static const chipBlushInk = Color(0xFF4A2132);
  static const chipPlumBg = Color(0xFFF3E4F5);
  static const chipPlumInk = Color(0xFF541B58);

  @override
  Widget build(BuildContext context) {
    final hovered = useState(false);
    final pressed = useState(false);
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final duskController = useAnimationController(
      duration: const Duration(milliseconds: 2200),
    );

    useEffect(() {
      if (hovered.value && !reducedMotion) {
        duskController.repeat(reverse: true);
      } else {
        duskController.stop();
        duskController.value = 0.0;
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
            colors: [_blushTop, _blushBottom],
          ),
          border: Border.all(
            color: isHovered ? _vermilion : _rimRest,
            width: 1.15,
          ),
          boxShadow: [
            BoxShadow(
              color: _vermilion.withValues(
                alpha: isPressed ? 0.05 : (isHovered ? 0.16 : 0.06),
              ),
              blurRadius: isPressed ? 4 : (isHovered ? 15 : 6),
              offset: Offset(0, isPressed ? 1 : (isHovered ? 4 : 2)),
            ),
            if (isHovered)
              BoxShadow(
                color: _apricotCoral.withValues(alpha: 0.18),
                blurRadius: 12,
              ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12.85),
          child: Stack(
            children: [
              // Alpenglow sunset corner wash & delicate dusk horizon arc
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: _AlpenglowCornerPainter(
                      isHovered: isHovered,
                      apricotCoral: _apricotCoral,
                      twilightPlum: _twilightPlum,
                    ),
                  ),
                ),
              ),
              Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(12.85),
                  splashColor: _vermilion.withValues(alpha: 0.12),
                  highlightColor: _apricotCoral.withValues(alpha: 0.09),
                  hoverColor: Colors.transparent,
                  onHighlightChanged: (active) => pressed.value = active,
                  onTap: () => onTapProject?.call(project),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ── Alpenglow Header ────────────────────────────────
                        Row(
                          children: [
                            SizedBox(
                              width: 16,
                              height: 16,
                              child: AnimatedBuilder(
                                animation: duskController,
                                builder: (_, __) => CustomPaint(
                                  painter: _MesaSunEmblemPainter(
                                    pulse: duskController.value,
                                    isHovered: isHovered,
                                    vermilion: _vermilion,
                                    apricotCoral: _apricotCoral,
                                    twilightPlum: _twilightPlum,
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
                                  color: _duskUmber,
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
                                    color: _vermilion.withValues(alpha: 0.36),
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
                              iconColor: _mauveClay,
                            ),
                          ],
                        ),

                        const SizedBox(height: 10),

                        // ── Unobscured Alpenglow-Bezel Thumbnail ────────────
                        DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(9),
                            border: Border.all(
                              color: isHovered
                                  ? _twilightPlum.withValues(alpha: 0.54)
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

                        // ── Dusk-Sun Hairline Divider ───────────────────────
                        const SizedBox(height: 9),
                        SizedBox(
                          height: 7,
                          width: double.infinity,
                          child: CustomPaint(
                            painter: _DuskSunDividerPainter(
                              isHovered: isHovered,
                              vermilion: _vermilion,
                              apricotCoral: _apricotCoral,
                              twilightPlum: _twilightPlum,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),

                        // ── Desert Dusk Metadata Chips ──────────────────────
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            _SunsetChip(
                              icon: Feather.grid,
                              label: '${project.width}×${project.height}',
                              background: chipCrimsonBg,
                              foreground: chipCrimsonInk,
                              borderColor: _vermilion.withValues(alpha: 0.30),
                            ),
                            _SunsetChip(
                              icon: Feather.clock,
                              label: _formatLastEdited(context, project.editedAt),
                              background: chipBlushBg,
                              foreground: chipBlushInk,
                              borderColor: _rimRest,
                            ),
                            if (project.frames.length > 1)
                              _SunsetChip(
                                icon: Feather.film,
                                label: '${project.frames.length}F',
                                background: chipPlumBg,
                                foreground: chipPlumInk,
                                borderColor: _twilightPlum.withValues(alpha: 0.28),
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

class _SunsetChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color background;
  final Color foreground;
  final Color borderColor;

  const _SunsetChip({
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

class _AlpenglowCornerPainter extends CustomPainter {
  final bool isHovered;
  final Color apricotCoral;
  final Color twilightPlum;

  const _AlpenglowCornerPainter({
    required this.isHovered,
    required this.apricotCoral,
    required this.twilightPlum,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final tlGlow = Paint()
      ..shader = RadialGradient(
        colors: [
          apricotCoral.withValues(alpha: isHovered ? 0.18 : 0.08),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: Offset.zero, radius: 66));
    canvas.drawCircle(Offset.zero, 66, tlGlow);

    final brGlow = Paint()
      ..shader = RadialGradient(
        colors: [
          twilightPlum.withValues(alpha: isHovered ? 0.10 : 0.04),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: Offset(size.width, size.height), radius: 54));
    canvas.drawCircle(Offset(size.width, size.height), 54, brGlow);

    // Subtle setting-sun arc in top-right outer corner
    final arcPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.85
      ..strokeCap = StrokeCap.round
      ..color = apricotCoral.withValues(alpha: isHovered ? 0.56 : 0.24);
    canvas.drawArc(
      Rect.fromCircle(center: Offset(size.width, 0), radius: 13),
      math.pi * 0.52,
      math.pi * 0.45,
      false,
      arcPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _AlpenglowCornerPainter oldDelegate) =>
      oldDelegate.isHovered != isHovered;
}

class _MesaSunEmblemPainter extends CustomPainter {
  final double pulse;
  final bool isHovered;
  final Color vermilion;
  final Color apricotCoral;
  final Color twilightPlum;

  const _MesaSunEmblemPainter({
    required this.pulse,
    required this.isHovered,
    required this.vermilion,
    required this.apricotCoral,
    required this.twilightPlum,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width * 0.5;
    final horizonY = size.height * 0.72;
    final sunY = horizonY - 1.2 - (isHovered ? pulse * 0.6 : 0.0);

    // Setting coral sun disc behind mesa silhouette
    canvas.drawCircle(
      Offset(cx, sunY),
      4.4,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(0.0, -0.3),
          colors: [
            const Color(0xFFFFD599),
            isHovered ? vermilion : apricotCoral,
          ],
        ).createShader(Rect.fromCircle(center: Offset(cx, sunY), radius: 4.4)),
    );

    // Flat-topped desert mesa foreground silhouette
    final mesa = Path()
      ..moveTo(1.2, size.height - 1.4)
      ..lineTo(3.2, horizonY)
      ..lineTo(6.2, horizonY)
      ..lineTo(7.4, horizonY + 1.5)
      ..lineTo(9.8, horizonY + 1.5)
      ..lineTo(11.0, horizonY - 0.8)
      ..lineTo(13.4, horizonY - 0.8)
      ..lineTo(size.width - 1.2, size.height - 1.4)
      ..close();
    canvas.drawPath(
      mesa,
      Paint()..color = isHovered ? twilightPlum : vermilion.withValues(alpha: 0.88),
    );
  }

  @override
  bool shouldRepaint(covariant _MesaSunEmblemPainter oldDelegate) =>
      oldDelegate.pulse != pulse || oldDelegate.isHovered != isHovered;
}

class _DuskSunDividerPainter extends CustomPainter {
  final bool isHovered;
  final Color vermilion;
  final Color apricotCoral;
  final Color twilightPlum;

  const _DuskSunDividerPainter({
    required this.isHovered,
    required this.vermilion,
    required this.apricotCoral,
    required this.twilightPlum,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0) return;
    final cx = size.width * 0.5;
    final cy = size.height * 0.65;
    final alpha = isHovered ? 0.76 : 0.42;

    final line = Paint()
      ..strokeWidth = 0.95
      ..shader = LinearGradient(
        colors: [
          Colors.transparent,
          vermilion.withValues(alpha: alpha),
          apricotCoral.withValues(alpha: alpha),
          twilightPlum.withValues(alpha: alpha),
          Colors.transparent,
        ],
      ).createShader(Offset.zero & size);
    canvas.drawLine(Offset(0, cy), Offset(cx - 8, cy), line);
    canvas.drawLine(Offset(cx + 8, cy), Offset(size.width, cy), line);

    // Centered setting half-sun dome
    canvas.drawArc(
      Rect.fromCircle(center: Offset(cx, cy), radius: 3.3),
      math.pi,
      math.pi,
      true,
      Paint()..color = (isHovered ? twilightPlum : apricotCoral).withValues(alpha: isHovered ? 0.92 : 0.82),
    );
  }

  @override
  bool shouldRepaint(covariant _DuskSunDividerPainter oldDelegate) =>
      oldDelegate.isHovered != isHovered;
}
