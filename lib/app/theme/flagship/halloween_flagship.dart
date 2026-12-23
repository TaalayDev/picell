import 'package:flutter/material.dart';

import '../../../ui/widgets/project/flagship/halloween_project_card.dart';
import '../../routing/transitions/halloween_mist_transition.dart';
import 'flagship_config.dart';

FlagshipConfig buildHalloweenFlagshipConfig() {
  return FlagshipConfig(
    isFlagship: true,
    transitionDuration: const Duration(milliseconds: 380),
    transitionBuilder: HalloweenMistTransition.builder,
    cardBuilder: (ctx, data) => HalloweenProjectCard(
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
      colors: [Color(0xFF0E0916), Color(0xFF1F1430)],
    ),
    appBarWrapper: (_, original) => _HalloweenAppBar(child: original),
    enableIconGlow: true,
    iconGlowColor: const Color(0xFFFF8B3D),
    iconGlowRadius: 8,
    badgeLabel: '✦ HALLOWS',
    badgeColor: const Color(0xFFFF8B3D),
    badgeTextColor: const Color(0xFF150904),
  );
}

class _HalloweenAppBar extends StatelessWidget implements PreferredSizeWidget {
  const _HalloweenAppBar({required this.child});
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
                  Color(0xFF241935),
                  Color(0xFFFF8B3D),
                  Color(0xFF68F29D),
                  Color(0xFFFF8B3D),
                  Color(0xFF241935),
                ],
              ),
            ),
          ),
        ],
      );
}
