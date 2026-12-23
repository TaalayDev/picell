import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_vector_icons/flutter_vector_icons.dart';
import 'package:picell/data.dart';

import '../../../../core.dart';
import '../../../../l10n/strings.dart';
import '../project_menu_button.dart';
import '../project_thumbnail.dart';

/// Ocean flagship card — Maritime Chart & Sunlit Sea-Foam Plate.
/// Features: sea-foam white-to-sky plate, coastal surf corner wash & nautical
/// compass arc accent, custom-painted 16×16 cresting wave & compass-star header
/// emblem, compact mobile-safe `✦ SYNC` pill, unobscured porthole-bezel
/// thumbnail, nautical compass-diamond hairline divider, and WCAG AAA chips.
class OceanProjectCard extends HookWidget {
  final Project project;
  final Function(Project)? onTapProject;
  final Function(Project)? onDeleteProject;
  final Function(Project)? onEditProject;
  final Function(Project)? onUploadProject;
  final Function(Project)? onUpdateProject;
  final Function(Project)? onDeleteCloudProject;

  const OceanProjectCard({
    super.key,
    required this.project,
    this.onTapProject,
    this.onDeleteProject,
    this.onEditProject,
    this.onUploadProject,
    this.onUpdateProject,
    this.onDeleteCloudProject,
  });

  static const _foamTop = Color(0xFFFFFFFF);
  static const _mistBottom = Color(0xFFEBF6FC);
  static const _cerulean = Color(0xFF03649E);
  static const _coralBeacon = Color(0xFFB84214);
  static const _surfAqua = Color(0xFF38BDF8);
  static const _deepNavy = Color(0xFF062D42);
  static const _maritimeSlate = Color(0xFF2C566E);
  static const _rimRest = Color(0xFFBADCEB);

  // WCAG AAA Ocean chip & sync pill tokens on sea-foam white
  static const syncPillBg = Color(0xFFD8EFFB);
  static const syncPillInk = Color(0xFF024975);
  static const chipCeruleanBg = Color(0xFFDCF0FB);
  static const chipCeruleanInk = Color(0xFF024975);
  static const chipFoamBg = Color(0xFFE6F2F8);
  static const chipFoamInk = Color(0xFF0A3952);
  static const chipCoralBg = Color(0xFFFDEBE4);
  static const chipCoralInk = Color(0xFF8A2E0B);

  @override
  Widget build(BuildContext context) {
    final hovered = useState(false);
    final pressed = useState(false);
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final waveController = useAnimationController(
      duration: const Duration(milliseconds: 2200),
    );

    useEffect(() {
      if (hovered.value && !reducedMotion) {
        waveController.repeat(reverse: true);
      } else {
        waveController.stop();
        waveController.value = 0.0;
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
            colors: [_foamTop, _mistBottom],
          ),
          border: Border.all(
            color: isHovered ? _cerulean : _rimRest,
            width: 1.15,
          ),
          boxShadow: [
            BoxShadow(
              color: _cerulean.withValues(
                alpha: isPressed ? 0.05 : (isHovered ? 0.16 : 0.06),
              ),
              blurRadius: isPressed ? 4 : (isHovered ? 15 : 6),
              offset: Offset(0, isPressed ? 1 : (isHovered ? 4 : 2)),
            ),
            if (isHovered)
              BoxShadow(
                color: _surfAqua.withValues(alpha: 0.16),
                blurRadius: 12,
              ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12.85),
          child: Stack(
            children: [
              // Coastal surf corner wash & nautical compass arc accent
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: _MaritimeCornerPainter(
                      isHovered: isHovered,
                      surfAqua: _surfAqua,
                      coralBeacon: _coralBeacon,
                      cerulean: _cerulean,
                    ),
                  ),
                ),
              ),
              Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(12.85),
                  splashColor: _cerulean.withValues(alpha: 0.12),
                  highlightColor: _surfAqua.withValues(alpha: 0.09),
                  hoverColor: Colors.transparent,
                  onHighlightChanged: (active) => pressed.value = active,
                  onTap: () => onTapProject?.call(project),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ── Maritime Header ─────────────────────────────────
                        Row(
                          children: [
                            SizedBox(
                              width: 16,
                              height: 16,
                              child: AnimatedBuilder(
                                animation: waveController,
                                builder: (_, __) => CustomPaint(
                                  painter: _WaveCompassEmblemPainter(
                                    pulse: waveController.value,
                                    isHovered: isHovered,
                                    cerulean: _cerulean,
                                    surfAqua: _surfAqua,
                                    coralBeacon: _coralBeacon,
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
                                  color: _deepNavy,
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
                                    color: _cerulean.withValues(alpha: 0.36),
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
                              iconColor: _maritimeSlate,
                            ),
                          ],
                        ),

                        const SizedBox(height: 10),

                        // ── Unobscured Porthole-Bezel Thumbnail ─────────────
                        DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(9),
                            border: Border.all(
                              color: isHovered
                                  ? _coralBeacon.withValues(alpha: 0.52)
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

                        // ── Wave-Crest Hairline Divider ─────────────────────
                        const SizedBox(height: 9),
                        SizedBox(
                          height: 7,
                          width: double.infinity,
                          child: CustomPaint(
                            painter: _MaritimeDividerPainter(
                              isHovered: isHovered,
                              cerulean: _cerulean,
                              surfAqua: _surfAqua,
                              coralBeacon: _coralBeacon,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),

                        // ── Maritime Metadata Chips ─────────────────────────
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            _OceanChip(
                              icon: Feather.grid,
                              label: '${project.width}×${project.height}',
                              background: chipCeruleanBg,
                              foreground: chipCeruleanInk,
                              borderColor: _cerulean.withValues(alpha: 0.30),
                            ),
                            _OceanChip(
                              icon: Feather.clock,
                              label: _formatLastEdited(context, project.editedAt),
                              background: chipFoamBg,
                              foreground: chipFoamInk,
                              borderColor: _rimRest,
                            ),
                            if (project.frames.length > 1)
                              _OceanChip(
                                icon: Feather.film,
                                label: '${project.frames.length}F',
                                background: chipCoralBg,
                                foreground: chipCoralInk,
                                borderColor: _coralBeacon.withValues(alpha: 0.28),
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

class _OceanChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color background;
  final Color foreground;
  final Color borderColor;

  const _OceanChip({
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

class _MaritimeCornerPainter extends CustomPainter {
  final bool isHovered;
  final Color surfAqua;
  final Color coralBeacon;
  final Color cerulean;

  const _MaritimeCornerPainter({
    required this.isHovered,
    required this.surfAqua,
    required this.coralBeacon,
    required this.cerulean,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final tlGlow = Paint()
      ..shader = RadialGradient(
        colors: [
          surfAqua.withValues(alpha: isHovered ? 0.16 : 0.07),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: Offset.zero, radius: 66));
    canvas.drawCircle(Offset.zero, 66, tlGlow);

    final brGlow = Paint()
      ..shader = RadialGradient(
        colors: [
          coralBeacon.withValues(alpha: isHovered ? 0.08 : 0.03),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: Offset(size.width, size.height), radius: 54));
    canvas.drawCircle(Offset(size.width, size.height), 54, brGlow);

    // Subtle nautical compass arc in top-right outer corner
    final arcPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8
      ..strokeCap = StrokeCap.round
      ..color = cerulean.withValues(alpha: isHovered ? 0.44 : 0.18);
    canvas.drawArc(
      Rect.fromCircle(center: Offset(size.width, 0), radius: 13),
      math.pi * 0.52,
      math.pi * 0.45,
      false,
      arcPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _MaritimeCornerPainter oldDelegate) =>
      oldDelegate.isHovered != isHovered;
}

class _WaveCompassEmblemPainter extends CustomPainter {
  final double pulse;
  final bool isHovered;
  final Color cerulean;
  final Color surfAqua;
  final Color coralBeacon;

  const _WaveCompassEmblemPainter({
    required this.pulse,
    required this.isHovered,
    required this.cerulean,
    required this.surfAqua,
    required this.coralBeacon,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width * 0.5;
    final shift = isHovered ? math.sin(pulse * math.pi) * 1.0 : 0.0;

    // Small coral compass star above crest
    const sy = 4.2;
    const sr = 2.2;
    final star = Path()
      ..moveTo(cx, sy - sr)
      ..lineTo(cx + sr * 0.36, sy - sr * 0.36)
      ..lineTo(cx + sr, sy)
      ..lineTo(cx + sr * 0.36, sy + sr * 0.36)
      ..lineTo(cx, sy + sr)
      ..lineTo(cx - sr * 0.36, sy + sr * 0.36)
      ..lineTo(cx - sr, sy)
      ..lineTo(cx - sr * 0.36, sy - sr * 0.36)
      ..close();
    canvas.drawPath(
      star,
      Paint()..color = isHovered ? coralBeacon : cerulean.withValues(alpha: 0.72),
    );

    // Two rolling ocean swell ribbons
    final wave1 = Path()
      ..moveTo(1.5, 10.2 + shift * 0.4)
      ..quadraticBezierTo(cx - 2.0, 7.6 - shift * 0.5, cx + 0.5, 10.2)
      ..quadraticBezierTo(size.width - 3.0, 12.6 + shift * 0.5, size.width - 1.5, 9.6);
    canvas.drawPath(
      wave1,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..strokeCap = StrokeCap.round
        ..color = cerulean,
    );

    final wave2 = Path()
      ..moveTo(2.4, 13.4 - shift * 0.4)
      ..quadraticBezierTo(cx, 11.4 + shift * 0.4, size.width - 2.4, 13.4 - shift * 0.4);
    canvas.drawPath(
      wave2,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..strokeCap = StrokeCap.round
        ..color = surfAqua,
    );
  }

  @override
  bool shouldRepaint(covariant _WaveCompassEmblemPainter oldDelegate) =>
      oldDelegate.pulse != pulse || oldDelegate.isHovered != isHovered;
}

class _MaritimeDividerPainter extends CustomPainter {
  final bool isHovered;
  final Color cerulean;
  final Color surfAqua;
  final Color coralBeacon;

  const _MaritimeDividerPainter({
    required this.isHovered,
    required this.cerulean,
    required this.surfAqua,
    required this.coralBeacon,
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
          cerulean.withValues(alpha: alpha),
          surfAqua.withValues(alpha: alpha),
          cerulean.withValues(alpha: alpha),
          Colors.transparent,
        ],
      ).createShader(Offset.zero & size);
    canvas.drawLine(Offset(0, cy), Offset(cx - 8, cy), line);
    canvas.drawLine(Offset(cx + 8, cy), Offset(size.width, cy), line);

    // Centered nautical compass diamond
    final diamond = Path()
      ..moveTo(cx, cy - 2.8)
      ..lineTo(cx + 3.2, cy)
      ..lineTo(cx, cy + 2.8)
      ..lineTo(cx - 3.2, cy)
      ..close();
    canvas.drawPath(
      diamond,
      Paint()..color = (isHovered ? coralBeacon : cerulean).withValues(alpha: isHovered ? 0.92 : 0.78),
    );
  }

  @override
  bool shouldRepaint(covariant _MaritimeDividerPainter oldDelegate) =>
      oldDelegate.isHovered != isHovered;
}
