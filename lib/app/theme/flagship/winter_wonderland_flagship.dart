import 'package:flutter/material.dart';

import '../../../ui/widgets/project/flagship/winter_wonderland_project_card.dart';
import '../../routing/transitions/winter_frost_transition.dart';
import 'flagship_config.dart';

FlagshipConfig buildWinterWonderlandFlagshipConfig() {
  return FlagshipConfig(
    isFlagship: true,
    transitionDuration: const Duration(milliseconds: 360),
    transitionBuilder: WinterFrostTransition.builder,
    cardBuilder: (ctx, data) => WinterWonderlandProjectCard(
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
      colors: [Color(0xFFF8FBFF), Color(0xFFE1EEF9)],
    ),
    appBarWrapper: (_, original) => _WinterWonderlandAppBar(child: original),
    enableIconGlow: false,
    badgeLabel: '❄ FROST',
    badgeColor: const Color(0xFF1B5E91),
    badgeTextColor: const Color(0xFFF8FBFF),
  );
}

class _WinterWonderlandAppBar extends StatelessWidget implements PreferredSizeWidget {
  const _WinterWonderlandAppBar({required this.child});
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
            child: CustomPaint(painter: _GlacierFrostHairlinePainter()),
          ),
        ],
      );
}

class _GlacierFrostHairlinePainter extends CustomPainter {
  const _GlacierFrostHairlinePainter();

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0) return;
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = const LinearGradient(
          colors: [
            Color(0xFF1B5E91),
            Color(0xFF8EC5EC),
            Color(0xFFEBF5FD),
            Color(0xFFA62B43),
            Color(0xFF8EC5EC),
            Color(0xFF1B5E91),
          ],
        ).createShader(Offset.zero & size),
    );

    final sparkle = Paint()..color = const Color(0xFFFFFFFF).withValues(alpha: 0.85);
    final cy = size.height * 0.5;
    for (var x = 14.0; x < size.width; x += 28.0) {
      canvas.drawCircle(Offset(x, cy), 1.0, sparkle);
    }
  }

  @override
  bool shouldRepaint(covariant _GlacierFrostHairlinePainter oldDelegate) => false;
}
