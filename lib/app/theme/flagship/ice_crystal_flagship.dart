import 'package:flutter/material.dart';

import '../../../ui/widgets/project/flagship/ice_crystal_project_card.dart';
import '../../routing/transitions/ice_crystal_refract_transition.dart';
import 'flagship_config.dart';

FlagshipConfig buildIceCrystalFlagshipConfig() {
  return FlagshipConfig(
    isFlagship: true,
    transitionDuration: const Duration(milliseconds: 380),
    transitionBuilder: IceCrystalRefractTransition.builder,
    cardBuilder: (ctx, data) => IceCrystalProjectCard(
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
      colors: [Color(0xFF06101E), Color(0xFF112540)],
    ),
    appBarWrapper: (_, original) => _IceCrystalAppBar(child: original),
    enableIconGlow: true,
    iconGlowColor: const Color(0xFF4EE8FF),
    iconGlowRadius: 8,
    badgeLabel: '✦ FROST',
    badgeColor: const Color(0xFF4EE8FF),
    badgeTextColor: const Color(0xFF041522),
  );
}

class _IceCrystalAppBar extends StatelessWidget implements PreferredSizeWidget {
  const _IceCrystalAppBar({required this.child});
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
                  Color(0xFF162E4D),
                  Color(0xFF4EE8FF),
                  Color(0xFFEDF8FF),
                  Color(0xFFB8D4FF),
                  Color(0xFF162E4D),
                ],
              ),
            ),
          ),
        ],
      );
}
