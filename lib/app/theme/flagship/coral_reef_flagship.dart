import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../ui/widgets/project/flagship/coral_reef_project_card.dart';
import '../../routing/transitions/coral_tide_transition.dart';
import 'flagship_config.dart';

FlagshipConfig buildCoralReefFlagshipConfig() {
  return FlagshipConfig(
    isFlagship: true,
    transitionDuration: const Duration(milliseconds: 360),
    transitionBuilder: CoralTideTransition.builder,
    cardBuilder: (ctx, data) => CoralReefProjectCard(
      project: data.project,
      onTapProject: data.onTapProject,
      onDeleteProject: data.onDeleteProject,
      onEditProject: data.onEditProject,
      onUploadProject: data.onUploadProject,
      onUpdateProject: data.onUpdateProject,
      onDeleteCloudProject: data.onDeleteCloudProject,
    ),
    appBarGradient: const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFFF4FDFD), Color(0xFFDAF2F5)],
    ),
    appBarWrapper: (_, original) => _CoralReefAppBar(child: original),
    enableIconGlow: false,
    badgeLabel: '≈ REEF',
    badgeColor: const Color(0xFFBD3B23),
    badgeTextColor: const Color(0xFFFFF9F6),
  );
}

class _CoralReefAppBar extends StatelessWidget implements PreferredSizeWidget {
  const _CoralReefAppBar({required this.child});
  final PreferredSizeWidget child;

  @override
  Size get preferredSize => Size(child.preferredSize.width, child.preferredSize.height + 2.5);

  @override
  Widget build(BuildContext context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          child,
          const SizedBox(
            height: 2.5,
            width: double.infinity,
            child: CustomPaint(painter: _LagoonWaveHairlinePainter()),
          ),
        ],
      );
}

class _LagoonWaveHairlinePainter extends CustomPainter {
  const _LagoonWaveHairlinePainter();

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0) return;
    canvas.drawRect(Offset.zero & size, Paint()..color = const Color(0xFFDAF2F5));

    final path = Path();
    const wavelength = 32.0;
    final cy = size.height * 0.5;
    path.moveTo(0, cy);
    for (var x = 0.0; x <= size.width; x += 4.0) {
      final y = cy + math.sin((x / wavelength) * math.pi * 2.0) * 0.85;
      path.lineTo(x, y);
    }

    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.25
      ..shader = const LinearGradient(
        colors: [
          Color(0xFF0E6F78),
          Color(0xFF2EC4B6),
          Color(0xFFFF7F50),
          Color(0xFF2EC4B6),
          Color(0xFF0E6F78),
        ],
      ).createShader(Offset.zero & size);
    canvas.drawPath(path, stroke);
  }

  @override
  bool shouldRepaint(covariant _LagoonWaveHairlinePainter oldDelegate) => false;
}
