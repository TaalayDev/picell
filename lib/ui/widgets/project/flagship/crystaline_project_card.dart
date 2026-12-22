import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_vector_icons/flutter_vector_icons.dart';
import 'package:picell/data.dart';

import '../../../../core.dart';
import '../../../../l10n/strings.dart';
import '../../dialogs/rename_project_dialog.dart';
import '../project_thumbnail.dart';

/// Crystaline flagship card.
/// Features: obsidian-amethyst surface sheen, rotating prismatic rim on hover,
/// sweeping diagonal prism shimmer, unobscured thumbnail with corner facet
/// bevels, differentiated amethyst/lilac/aqua chips, and sparkle tap feedback.
class CrystalineProjectCard extends HookWidget {
  final Project project;
  final Function(Project)? onTapProject;
  final Function(Project)? onDeleteProject;
  final Function(Project)? onEditProject;
  final Function(Project)? onUploadProject;
  final Function(Project)? onUpdateProject;
  final Function(Project)? onDeleteCloudProject;

  const CrystalineProjectCard({
    super.key,
    required this.project,
    this.onTapProject,
    this.onDeleteProject,
    this.onEditProject,
    this.onUploadProject,
    this.onUpdateProject,
    this.onDeleteCloudProject,
  });

  // Harmonized Crystalline amethyst & prism tokens (all WCAG AA+ >= 4.5:1)
  static const _amethyst = Color(0xFFAF7CE8);
  static const _aqua = Color(0xFF7BE0D6);
  static const _light = Color(0xFFEDE6F7);
  static const _bgTop = Color(0xFF1F1733);
  static const _bgBottom = Color(0xFF161124);

  static const chipAmethystBg = Color(0xFF281D40);
  static const chipAmethystInk = Color(0xFFD9BCFA);
  static const chipLilacBg = Color(0xFF221A34);
  static const chipLilacInk = Color(0xFFCBBBE4);
  static const chipAquaBg = Color(0xFF162C33);
  static const chipAquaInk = Color(0xFF8BE8DE);
  static const syncPillBg = Color(0xFF2A1F42);
  static const syncPillInk = Color(0xFFEDE6F7);

  @override
  Widget build(BuildContext context) {
    final hovered = useState(false);
    final pressed = useState(false);
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final borderRotation = useAnimationController(
      duration: const Duration(seconds: 6),
    );
    final shimmerController = useAnimationController(
      duration: const Duration(milliseconds: 1100),
    );
    final sparkleController = useAnimationController(
      duration: const Duration(milliseconds: 520),
    );

    useEffect(() {
      if (hovered.value && !reducedMotion) {
        borderRotation.repeat();
        shimmerController.forward(from: 0);
      } else {
        borderRotation.stop();
        shimmerController.stop();
        shimmerController.value = 1;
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
        curve: Curves.easeOutQuint,
        transform: (!reducedMotion && isPressed)
            ? Matrix4.translationValues(0.0, 1.0, 0.0)
            : (!reducedMotion && isHovered)
                ? Matrix4.translationValues(0.0, -2.0, 0.0)
                : Matrix4.identity(),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: _amethyst.withValues(
                alpha: isPressed
                    ? 0.18
                    : isHovered
                        ? 0.42
                        : 0.20,
              ),
              blurRadius: isPressed
                  ? 8
                  : isHovered
                      ? 20
                      : 10,
              spreadRadius: isHovered ? 0.5 : 0,
            ),
            if (isHovered)
              BoxShadow(
                color: _aqua.withValues(alpha: 0.14),
                blurRadius: 14,
                offset: const Offset(0, 2),
              ),
          ],
        ),
        child: AnimatedBuilder(
          animation: Listenable.merge([borderRotation, shimmerController]),
          builder: (context, child) {
            return Stack(
              children: [
                // Rotating prismatic amethyst-aqua-silver border
                Positioned.fill(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: CustomPaint(
                      painter: _RotatingGradientBorderPainter(
                        angle: borderRotation.value * 2 * math.pi,
                        color1: _amethyst,
                        color2: isHovered ? _aqua : _light,
                        color3: _light,
                        borderWidth: isHovered ? 1.75 : 1.25,
                        radius: 12,
                      ),
                    ),
                  ),
                ),
                // Interior — NOT Positioned so Stack sizes naturally
                Padding(
                  padding: const EdgeInsets.all(1.5),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10.5),
                    child: DecoratedBox(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [_bgTop, _bgBottom],
                        ),
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: child,
                      ),
                    ),
                  ),
                ),
                // Diagonal prism shimmer sweep on hover
                if (shimmerController.value > 0 && shimmerController.value < 1)
                  Positioned.fill(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: IgnorePointer(
                        child: CustomPaint(
                          painter: _ShimmerPainter(
                            progress: shimmerController.value,
                          ),
                        ),
                      ),
                    ),
                  ),
                // Tap sparkle burst
                Positioned.fill(
                  child: IgnorePointer(
                    child: AnimatedBuilder(
                      animation: sparkleController,
                      builder: (_, __) => sparkleController.value > 0 &&
                              sparkleController.value < 1
                          ? CustomPaint(
                              painter: _SparklePainter(
                                progress: sparkleController.value,
                                seed: project.id.hashCode,
                              ),
                            )
                          : const SizedBox.shrink(),
                    ),
                  ),
                ),
              ],
            );
          },
          child: InkWell(
            borderRadius: BorderRadius.circular(10.5),
            splashColor: _amethyst.withValues(alpha: 0.22),
            highlightColor: _aqua.withValues(alpha: 0.08),
            hoverColor: Colors.transparent,
            onTapDown: (_) {
              if (!reducedMotion) sparkleController.forward(from: 0);
            },
            onHighlightChanged: (active) => pressed.value = active,
            onTap: () => onTapProject?.call(project),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Header ────────────────────────────────────────────────
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          project.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: _light,
                            fontSize: MediaQuery.sizeOf(context).adaptiveValue(
                              12.0,
                              {ScreenSize.md: 13.5, ScreenSize.lg: 14.5},
                            ),
                            fontWeight: FontWeight.w500,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ),
                      if (project.isCloudSynced)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2.5,
                          ),
                          margin: const EdgeInsets.only(left: 4, right: 2),
                          decoration: BoxDecoration(
                            color: syncPillBg,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: _amethyst.withValues(alpha: 0.65),
                              width: 0.9,
                            ),
                          ),
                          child: const Text(
                            '◈ SYNC',
                            style: TextStyle(
                              color: syncPillInk,
                              fontSize: 8.5,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.6,
                            ),
                          ),
                        ),
                      PopupMenuButton<String>(
                        icon: Icon(
                          Feather.more_vertical,
                          size: 16,
                          color: _light.withValues(alpha: 0.78),
                        ),
                        style: IconButton.styleFrom(
                          padding: EdgeInsets.zero,
                          minimumSize: const Size(22, 22),
                        ),
                        itemBuilder: (_) => _buildMenuItems(context),
                        onSelected: (v) => _handle(context, v),
                      ),
                    ],
                  ),

                  const SizedBox(height: 10),

                  // ── Thumbnail framed by corner crystal facet bevels ───────
                  DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isHovered
                            ? _aqua.withValues(alpha: 0.45)
                            : _amethyst.withValues(alpha: 0.30),
                        width: 1.0,
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(1),
                      child: Stack(
                        children: [
                          AspectRatio(
                            aspectRatio: project.width / project.height,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(7),
                              child: ProjectThumbnailWidget(project: project),
                            ),
                          ),
                          Positioned.fill(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(7),
                              child: IgnorePointer(
                                child: CustomPaint(
                                  painter: _CornerFacetBevelPainter(
                                    primaryColor: isHovered ? _aqua : _amethyst,
                                    highlightColor: _light,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),

                  // ── Differentiated Jewel Chips ────────────────────────────
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      _CrystalChip(
                        label: '${project.width}×${project.height}',
                        background: chipAmethystBg,
                        foreground: chipAmethystInk,
                        borderColor: _amethyst.withValues(alpha: 0.48),
                      ),
                      _CrystalChip(
                        label: _formatLastEdited(context, project.editedAt),
                        background: chipLilacBg,
                        foreground: chipLilacInk,
                        borderColor: _amethyst.withValues(alpha: 0.28),
                      ),
                      if (project.frames.length > 1)
                        _CrystalChip(
                          label: '${project.frames.length}F',
                          background: chipAquaBg,
                          foreground: chipAquaInk,
                          borderColor: _aqua.withValues(alpha: 0.50),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<PopupMenuEntry<String>> _buildMenuItems(BuildContext context) {
    final errorColor = Theme.of(context).colorScheme.error;
    return [
      PopupMenuItem(
        value: 'rename',
        child: Row(children: [
          const Icon(Feather.edit_2, size: 16),
          const SizedBox(width: 8),
          Text(Strings.of(context).rename),
        ]),
      ),
      PopupMenuItem(
        value: 'edit',
        child: Row(children: [
          const Icon(Feather.edit, size: 16),
          const SizedBox(width: 8),
          Text(Strings.of(context).edit),
        ]),
      ),
      if (project.isCloudSynced)
        const PopupMenuItem(
          value: 'update',
          child: Row(children: [
            Icon(Feather.upload_cloud, size: 16),
            SizedBox(width: 8),
            Text('Resync'),
          ]),
        )
      else if (project.remoteId == null)
        const PopupMenuItem(
          value: 'upload',
          child: Row(children: [
            Icon(Feather.upload, size: 16),
            SizedBox(width: 8),
            Text('Sync to cloud'),
          ]),
        ),
      const PopupMenuDivider(),
      PopupMenuItem(
        value: 'delete',
        child: Row(children: [
          Icon(Feather.trash_2, size: 16, color: errorColor),
          const SizedBox(width: 8),
          Text(Strings.of(context).delete, style: TextStyle(color: errorColor)),
        ]),
      ),
    ];
  }

  void _handle(BuildContext context, String value) {
    switch (value) {
      case 'edit':
        onTapProject?.call(project);
      case 'rename':
        showDialog(
          context: context,
          builder: (_) => RenameProjectDialog(
            onRename: (name) => onEditProject?.call(project.copyWith(name: name)),
          ),
        );
      case 'delete':
        onDeleteProject?.call(project);
      case 'upload':
        onUploadProject?.call(project);
      case 'update':
        onUpdateProject?.call(project);
    }
  }

  String _formatLastEdited(BuildContext context, DateTime lastEdited) {
    final diff = DateTime.now().difference(lastEdited);
    if (diff.inDays > 0) return '${diff.inDays}d';
    if (diff.inHours > 0) return '${diff.inHours}h';
    if (diff.inMinutes > 0) return '${diff.inMinutes}m';
    return Strings.of(context).justNow;
  }
}

// ── Sub-widgets ──────────────────────────────────────────────────────────────

class _CrystalChip extends StatelessWidget {
  final String label;
  final Color background;
  final Color foreground;
  final Color borderColor;

  const _CrystalChip({
    required this.label,
    required this.background,
    required this.foreground,
    required this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: borderColor, width: 0.9),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: foreground,
          fontSize: 10,
          letterSpacing: 0.35,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

// ── Painters ─────────────────────────────────────────────────────────────────

class _RotatingGradientBorderPainter extends CustomPainter {
  final double angle;
  final Color color1;
  final Color color2;
  final Color color3;
  final double borderWidth;
  final double radius;

  const _RotatingGradientBorderPainter({
    required this.angle,
    required this.color1,
    required this.color2,
    required this.color3,
    required this.borderWidth,
    required this.radius,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..shader = LinearGradient(
        colors: [color1, color2, color3, color1],
        transform: GradientRotation(angle),
      ).createShader(Offset.zero & size)
      ..style = PaintingStyle.stroke
      ..strokeWidth = borderWidth;

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          borderWidth / 2,
          borderWidth / 2,
          size.width - borderWidth,
          size.height - borderWidth,
        ),
        Radius.circular(radius),
      ),
      paint,
    );
  }

  @override
  bool shouldRepaint(_RotatingGradientBorderPainter old) =>
      old.angle != angle ||
      old.color1 != color1 ||
      old.color2 != color2 ||
      old.borderWidth != borderWidth;
}

class _ShimmerPainter extends CustomPainter {
  final double progress; // 0..1

  const _ShimmerPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final travel = size.width + size.height;
    final offset = -size.height * 0.5 + travel * progress;
    final paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.transparent,
          const Color(0xFF7BE0D6).withValues(alpha: 0.08),
          Colors.white.withValues(alpha: 0.16),
          const Color(0xFFAF7CE8).withValues(alpha: 0.08),
          Colors.transparent,
        ],
        stops: const [0.0, 0.35, 0.5, 0.65, 1.0],
      ).createShader(Rect.fromLTWH(offset - 60, 0, 120, size.height));
    canvas.drawRect(Offset.zero & size, paint);
  }

  @override
  bool shouldRepaint(_ShimmerPainter old) => old.progress != progress;
}

class _SparklePainter extends CustomPainter {
  final double progress;
  final int seed;

  const _SparklePainter({required this.progress, required this.seed});

  @override
  void paint(Canvas canvas, Size size) {
    final rng = math.Random(seed);
    final paint = Paint()..style = PaintingStyle.fill;
    final opacity = math.sin(progress * math.pi).clamp(0.0, 1.0);
    for (int i = 0; i < 6; i++) {
      final x = rng.nextDouble() * size.width;
      final y = rng.nextDouble() * size.height;
      final r = (2.2 + rng.nextDouble() * 3.0) * (0.7 + 0.3 * opacity);
      final color = i.isEven
          ? const Color(0xFFEDE6F7)
          : const Color(0xFF7BE0D6);
      paint.color = color.withValues(alpha: opacity * 0.88);
      _drawSparkle(canvas, Offset(x, y), r, paint);
    }
  }

  void _drawSparkle(Canvas canvas, Offset center, double r, Paint paint) {
    final path = Path();
    for (int i = 0; i < 4; i++) {
      final angle = i * math.pi / 2;
      final outer = center + Offset(math.cos(angle) * r, math.sin(angle) * r);
      final inner = center +
          Offset(
            math.cos(angle + math.pi / 4) * r * 0.28,
            math.sin(angle + math.pi / 4) * r * 0.28,
          );
      if (i == 0) {
        path.moveTo(outer.dx, outer.dy);
      } else {
        path.lineTo(outer.dx, outer.dy);
      }
      path.lineTo(inner.dx, inner.dy);
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_SparklePainter old) => old.progress != progress;
}

/// Translucent jewel-cut corner facet bevels framing the thumbnail perimeter
/// without cutting across the pixel art inside.
class _CornerFacetBevelPainter extends CustomPainter {
  final Color primaryColor;
  final Color highlightColor;

  const _CornerFacetBevelPainter({
    required this.primaryColor,
    required this.highlightColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final bevel = (size.shortestSide * 0.14).clamp(10.0, 18.0);
    final fillPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = primaryColor.withValues(alpha: 0.16);
    final edgePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9
      ..color = highlightColor.withValues(alpha: 0.32);

    // Top-left facet corner
    final tl = Path()
      ..moveTo(0, 0)
      ..lineTo(bevel, 0)
      ..lineTo(0, bevel)
      ..close();
    canvas.drawPath(tl, fillPaint);
    canvas.drawLine(Offset(bevel, 0), Offset(0, bevel), edgePaint);

    // Top-right facet corner
    final tr = Path()
      ..moveTo(size.width, 0)
      ..lineTo(size.width - bevel, 0)
      ..lineTo(size.width, bevel)
      ..close();
    canvas.drawPath(tr, fillPaint);
    canvas.drawLine(
      Offset(size.width - bevel, 0),
      Offset(size.width, bevel),
      edgePaint,
    );

    // Bottom-left facet corner
    final bl = Path()
      ..moveTo(0, size.height)
      ..lineTo(bevel, size.height)
      ..lineTo(0, size.height - bevel)
      ..close();
    canvas.drawPath(bl, fillPaint);
    canvas.drawLine(
      Offset(bevel, size.height),
      Offset(0, size.height - bevel),
      edgePaint,
    );

    // Bottom-right facet corner
    final br = Path()
      ..moveTo(size.width, size.height)
      ..lineTo(size.width - bevel, size.height)
      ..lineTo(size.width, size.height - bevel)
      ..close();
    canvas.drawPath(br, fillPaint);
    canvas.drawLine(
      Offset(size.width - bevel, size.height),
      Offset(size.width, size.height - bevel),
      edgePaint,
    );
  }

  @override
  bool shouldRepaint(covariant _CornerFacetBevelPainter old) =>
      old.primaryColor != primaryColor || old.highlightColor != highlightColor;
}
