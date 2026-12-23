import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_vector_icons/flutter_vector_icons.dart';
import 'package:picell/data.dart';

import '../../../../core.dart';
import '../../../../l10n/strings.dart';
import '../project_menu_button.dart';
import '../project_thumbnail.dart';

/// Data Stream flagship card — Fiber-Optic Telemetry Console & PCB Trace Plate.
/// Features: matte obsidian-terminal slate plate, optical corner wash & routed
/// 45°/90° PCB trace filigree, custom-painted 16×16 fiber-optic signal node &
/// stream-bars emblem, compact mobile-safe `✦ SYNC` pill, unobscured telemetry
/// bezel thumbnail, signal-bus hairline divider, and WCAG AAA console chips.
class DataStreamProjectCard extends HookWidget {
  final Project project;
  final Function(Project)? onTapProject;
  final Function(Project)? onDeleteProject;
  final Function(Project)? onEditProject;
  final Function(Project)? onUploadProject;
  final Function(Project)? onUpdateProject;
  final Function(Project)? onDeleteCloudProject;

  const DataStreamProjectCard({
    super.key,
    required this.project,
    this.onTapProject,
    this.onDeleteProject,
    this.onEditProject,
    this.onUploadProject,
    this.onUpdateProject,
    this.onDeleteCloudProject,
  });

  static const _plateTop = Color(0xFF0B1C16);
  static const _plateBottom = Color(0xFF06110D);
  static const _matrixEmerald = Color(0xFF1FF592);
  static const _telemetryCyan = Color(0xFF3EE0FF);
  static const _phosphorPearl = Color(0xFFDDFCF0);
  static const _consoleMint = Color(0xFF8BC9B0);
  static const _rimRest = Color(0xFF1E4436);

  // WCAG AAA Data Stream chip & sync pill tokens on terminal slate
  static const syncPillBg = Color(0xFF07291B);
  static const syncPillInk = Color(0xFF66FFBA);
  static const chipMatrixBg = Color(0xFF08281B);
  static const chipMatrixInk = Color(0xFF66FFBA);
  static const chipConsoleBg = Color(0xFF102820);
  static const chipConsoleInk = Color(0xFFDDFCF0);
  static const chipTelemetryBg = Color(0xFF092630);
  static const chipTelemetryInk = Color(0xFF7CEBFF);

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
        reducedMotion ? Duration.zero : const Duration(milliseconds: 160);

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
          borderRadius: BorderRadius.circular(8),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [_plateTop, _plateBottom],
          ),
          border: Border.all(
            color: isHovered ? _matrixEmerald.withValues(alpha: 0.82) : _rimRest,
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(
                alpha: isPressed ? 0.30 : (isHovered ? 0.50 : 0.36),
              ),
              blurRadius: isPressed ? 4 : (isHovered ? 16 : 8),
              offset: Offset(0, isPressed ? 1 : (isHovered ? 5 : 2)),
            ),
            if (isHovered)
              BoxShadow(
                color: _matrixEmerald.withValues(alpha: 0.24),
                blurRadius: 14,
              ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(6.8),
          child: Stack(
            children: [
              // Corner optical glow & 45°/90° PCB trace filigree
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: _DataStreamPcbCornerPainter(
                      isHovered: isHovered,
                      matrixEmerald: _matrixEmerald,
                      telemetryCyan: _telemetryCyan,
                    ),
                  ),
                ),
              ),
              Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(6.8),
                  splashColor: _matrixEmerald.withValues(alpha: 0.14),
                  highlightColor: _telemetryCyan.withValues(alpha: 0.09),
                  hoverColor: Colors.transparent,
                  onHighlightChanged: (active) => pressed.value = active,
                  onTap: () => onTapProject?.call(project),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ── Telemetry Console Header ─────────────────────────
                        Row(
                          children: [
                            SizedBox(
                              width: 16,
                              height: 16,
                              child: AnimatedBuilder(
                                animation: pulseController,
                                builder: (_, __) => CustomPaint(
                                  painter: _FiberNodeEmblemPainter(
                                    pulse: pulseController.value,
                                    isHovered: isHovered,
                                    matrixEmerald: _matrixEmerald,
                                    telemetryCyan: _telemetryCyan,
                                    phosphorPearl: _phosphorPearl,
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
                                  color: _phosphorPearl,
                                  fontSize: MediaQuery.sizeOf(context).adaptiveValue(
                                    12.0,
                                    {ScreenSize.md: 13.5, ScreenSize.lg: 14.5},
                                  ),
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.35,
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
                                    color: _matrixEmerald.withValues(alpha: 0.45),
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
                              iconColor: _consoleMint,
                            ),
                          ],
                        ),

                        const SizedBox(height: 10),

                        // ── Unobscured Telemetry-Bezel Thumbnail ─────────────
                        DecoratedBox(
                          decoration: BoxDecoration(
                            color: const Color(0xFF040C09),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: isHovered
                                  ? _telemetryCyan.withValues(alpha: 0.68)
                                  : _rimRest,
                              width: 1.0,
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(2),
                            child: AspectRatio(
                              aspectRatio: project.width / project.height,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(4.5),
                                child: ProjectThumbnailWidget(project: project),
                              ),
                            ),
                          ),
                        ),

                        // ── Signal-Bus Hairline Divider ──────────────────────
                        const SizedBox(height: 9),
                        SizedBox(
                          height: 7,
                          width: double.infinity,
                          child: CustomPaint(
                            painter: _SignalBusDividerPainter(
                              isHovered: isHovered,
                              matrixEmerald: _matrixEmerald,
                              telemetryCyan: _telemetryCyan,
                              phosphorPearl: _phosphorPearl,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),

                        // ── Telemetry Console Metadata Chips ─────────────────
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            _TelemetryChip(
                              icon: Feather.grid,
                              label: '${project.width}×${project.height}',
                              background: chipMatrixBg,
                              foreground: chipMatrixInk,
                              borderColor: _matrixEmerald.withValues(alpha: 0.36),
                            ),
                            _TelemetryChip(
                              icon: Feather.clock,
                              label: _formatLastEdited(context, project.editedAt),
                              background: chipConsoleBg,
                              foreground: chipConsoleInk,
                              borderColor: _rimRest,
                            ),
                            if (project.frames.length > 1)
                              _TelemetryChip(
                                icon: Feather.film,
                                label: '${project.frames.length}F',
                                background: chipTelemetryBg,
                                foreground: chipTelemetryInk,
                                borderColor: _telemetryCyan.withValues(alpha: 0.38),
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

class _TelemetryChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color background;
  final Color foreground;
  final Color borderColor;

  const _TelemetryChip({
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
        borderRadius: BorderRadius.circular(5),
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

class _DataStreamPcbCornerPainter extends CustomPainter {
  final bool isHovered;
  final Color matrixEmerald;
  final Color telemetryCyan;

  const _DataStreamPcbCornerPainter({
    required this.isHovered,
    required this.matrixEmerald,
    required this.telemetryCyan,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final tlGlow = Paint()
      ..shader = RadialGradient(
        colors: [
          matrixEmerald.withValues(alpha: isHovered ? 0.16 : 0.06),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: Offset.zero, radius: 66));
    canvas.drawCircle(Offset.zero, 66, tlGlow);

    final brGlow = Paint()
      ..shader = RadialGradient(
        colors: [
          telemetryCyan.withValues(alpha: isHovered ? 0.13 : 0.04),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: Offset(size.width, size.height), radius: 56));
    canvas.drawCircle(Offset(size.width, size.height), 56, brGlow);

    // Crisp 45°/90° PCB trace & terminal pad filigree in top-right outer corner
    final tracePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = matrixEmerald.withValues(alpha: isHovered ? 0.56 : 0.24);
    final trace = Path()
      ..moveTo(size.width - 22, 0)
      ..lineTo(size.width - 14, 7)
      ..lineTo(size.width - 6, 7)
      ..lineTo(size.width, 13);
    canvas.drawPath(trace, tracePaint);

    // Tiny terminal via pad at corner elbow
    canvas.drawCircle(
      Offset(size.width - 14, 7),
      1.6,
      Paint()..color = telemetryCyan.withValues(alpha: isHovered ? 0.84 : 0.40),
    );
  }

  @override
  bool shouldRepaint(covariant _DataStreamPcbCornerPainter oldDelegate) =>
      oldDelegate.isHovered != isHovered;
}

class _FiberNodeEmblemPainter extends CustomPainter {
  final double pulse;
  final bool isHovered;
  final Color matrixEmerald;
  final Color telemetryCyan;
  final Color phosphorPearl;

  const _FiberNodeEmblemPainter({
    required this.pulse,
    required this.isHovered,
    required this.matrixEmerald,
    required this.telemetryCyan,
    required this.phosphorPearl,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width * 0.5;
    final cy = size.height * 0.5;
    final boost = isHovered ? pulse : 0.0;

    // Soft phosphor halo
    canvas.drawCircle(
      Offset(cx, cy),
      7.2,
      Paint()..color = matrixEmerald.withValues(alpha: isHovered ? 0.22 + boost * 0.08 : 0.10),
    );

    // Flanking stream signal bars (left & right of central fiber node)
    final barPaint = Paint()
      ..strokeWidth = 1.15
      ..strokeCap = StrokeCap.round
      ..color = isHovered ? telemetryCyan : matrixEmerald.withValues(alpha: 0.78);
    final leftSpan = 2.6 + boost * 0.7;
    final rightSpan = 3.1 - boost * 0.5;
    canvas.drawLine(Offset(2.2, cy - leftSpan), Offset(2.2, cy + leftSpan), barPaint);
    canvas.drawLine(Offset(size.width - 2.2, cy - rightSpan), Offset(size.width - 2.2, cy + rightSpan), barPaint);

    // Outer optical ring
    canvas.drawCircle(
      Offset(cx, cy),
      3.5 + boost * 0.35,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.25
        ..color = isHovered ? matrixEmerald : telemetryCyan,
    );

    // Inner bright signal core
    canvas.drawCircle(
      Offset(cx, cy),
      1.65,
      Paint()..color = isHovered ? phosphorPearl : matrixEmerald,
    );
  }

  @override
  bool shouldRepaint(covariant _FiberNodeEmblemPainter oldDelegate) =>
      oldDelegate.pulse != pulse || oldDelegate.isHovered != isHovered;
}

class _SignalBusDividerPainter extends CustomPainter {
  final bool isHovered;
  final Color matrixEmerald;
  final Color telemetryCyan;
  final Color phosphorPearl;

  const _SignalBusDividerPainter({
    required this.isHovered,
    required this.matrixEmerald,
    required this.telemetryCyan,
    required this.phosphorPearl,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0) return;
    final cx = size.width * 0.5;
    final cy = size.height * 0.5;
    final alpha = isHovered ? 0.84 : 0.46;

    final line = Paint()
      ..strokeWidth = 0.95
      ..shader = LinearGradient(
        colors: [
          Colors.transparent,
          matrixEmerald.withValues(alpha: alpha),
          telemetryCyan.withValues(alpha: alpha),
          matrixEmerald.withValues(alpha: alpha),
          Colors.transparent,
        ],
      ).createShader(Offset.zero & size);
    canvas.drawLine(Offset(0, cy), Offset(cx - 7, cy), line);
    canvas.drawLine(Offset(cx + 7, cy), Offset(size.width, cy), line);

    // Centered telemetry signal node (ring + phosphor dot)
    canvas.drawCircle(
      Offset(cx, cy),
      2.8,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0
        ..color = (isHovered ? telemetryCyan : matrixEmerald).withValues(alpha: isHovered ? 0.96 : 0.82),
    );
    canvas.drawCircle(
      Offset(cx, cy),
      1.2,
      Paint()..color = (isHovered ? phosphorPearl : matrixEmerald).withValues(alpha: isHovered ? 0.98 : 0.88),
    );
  }

  @override
  bool shouldRepaint(covariant _SignalBusDividerPainter oldDelegate) =>
      oldDelegate.isHovered != isHovered;
}
