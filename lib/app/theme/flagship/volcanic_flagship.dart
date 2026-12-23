import 'package:flutter/material.dart';

import '../../../ui/widgets/project/flagship/volcanic_project_card.dart';
import '../../routing/transitions/volcanic_ember_transition.dart';
import 'flagship_config.dart';

FlagshipConfig buildVolcanicFlagshipConfig() {
  return FlagshipConfig(
    isFlagship: true,
    transitionDuration: const Duration(milliseconds: 360),
    transitionBuilder: VolcanicEmberTransition.builder,
    cardBuilder: (ctx, data) => VolcanicProjectCard(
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
      colors: [Color(0xFF120B09), Color(0xFF241510)],
    ),
    appBarWrapper: (_, original) => _VolcanicAppBar(child: original),
    enableIconGlow: true,
    iconGlowColor: const Color(0xFFFF6A3D),
    iconGlowRadius: 8,
    badgeLabel: '▲ MAGMA',
    badgeColor: const Color(0xFFFF6A3D),
    badgeTextColor: const Color(0xFF1A0803),
  );
}

class _VolcanicAppBar extends StatelessWidget implements PreferredSizeWidget {
  const _VolcanicAppBar({required this.child});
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
                  Color(0xFF462C22),
                  Color(0xFFFF6A3D),
                  Color(0xFFF7C948),
                  Color(0xFFFF6A3D),
                  Color(0xFF462C22),
                ],
              ),
            ),
          ),
        ],
      );
}
