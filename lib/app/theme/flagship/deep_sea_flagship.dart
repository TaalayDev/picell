import 'package:flutter/material.dart';

import '../../../ui/widgets/project/flagship/deep_sea_project_card.dart';
import '../../routing/transitions/deep_sea_dive_transition.dart';
import 'flagship_config.dart';

FlagshipConfig buildDeepSeaFlagshipConfig() {
  return FlagshipConfig(
    isFlagship: true,
    transitionDuration: const Duration(milliseconds: 380),
    transitionBuilder: DeepSeaDiveTransition.builder,
    cardBuilder: (ctx, data) => DeepSeaProjectCard(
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
      colors: [Color(0xFF050B16), Color(0xFF102038)],
    ),
    appBarWrapper: (_, original) => _DeepSeaAppBar(child: original),
    enableIconGlow: true,
    iconGlowColor: const Color(0xFF2EF2D4),
    iconGlowRadius: 8,
    badgeLabel: '✦ ABYSS',
    badgeColor: const Color(0xFF2EF2D4),
    badgeTextColor: const Color(0xFF04161A),
  );
}

class _DeepSeaAppBar extends StatelessWidget implements PreferredSizeWidget {
  const _DeepSeaAppBar({required this.child});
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
                  Color(0xFF13233B),
                  Color(0xFF2EF2D4),
                  Color(0xFF58B8FF),
                  Color(0xFF2EF2D4),
                  Color(0xFF13233B),
                ],
              ),
            ),
          ),
        ],
      );
}
