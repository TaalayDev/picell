import 'package:flutter/material.dart';

import '../../../ui/widgets/project/flagship/purple_rain_project_card.dart';
import '../../routing/transitions/purple_rain_veil_transition.dart';
import 'flagship_config.dart';

FlagshipConfig buildPurpleRainFlagshipConfig() {
  return FlagshipConfig(
    isFlagship: true,
    transitionDuration: const Duration(milliseconds: 360),
    transitionBuilder: PurpleRainVeilTransition.builder,
    cardBuilder: (ctx, data) => PurpleRainProjectCard(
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
      colors: [Color(0xFF10091E), Color(0xFF20133A)],
    ),
    appBarWrapper: (_, original) => _PurpleRainAppBar(child: original),
    enableIconGlow: true,
    iconGlowColor: const Color(0xFFC599FF),
    iconGlowRadius: 8,
    badgeLabel: '✦ RAIN',
    badgeColor: const Color(0xFFC599FF),
    badgeTextColor: const Color(0xFF150924),
  );
}

class _PurpleRainAppBar extends StatelessWidget implements PreferredSizeWidget {
  const _PurpleRainAppBar({required this.child});
  final PreferredSizeWidget child;

  @override
  Size get preferredSize => Size(child.preferredSize.width, child.preferredSize.height + 1.5);

  @override
  Widget build(BuildContext context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          child,
          Container(
            height: 1.5,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xFF3E2D63),
                  Color(0xFFC599FF),
                  Color(0xFFF48CEB),
                  Color(0xFFC8DEFF),
                  Color(0xFF3E2D63),
                ],
              ),
            ),
          ),
        ],
      );
}
