import 'package:flutter/material.dart';

import '../../../ui/widgets/project/flagship/copper_steampunk_project_card.dart';
import '../../routing/transitions/copper_piston_transition.dart';
import 'flagship_config.dart';

FlagshipConfig buildCopperSteampunkFlagshipConfig() {
  return FlagshipConfig(
    isFlagship: true,
    transitionDuration: const Duration(milliseconds: 350),
    transitionBuilder: CopperPistonTransition.builder,
    cardBuilder: (ctx, data) => CopperSteampunkProjectCard(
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
      colors: [Color(0xFF151210), Color(0xFF2A1F18)],
    ),
    appBarWrapper: (_, original) => _CopperAppBar(child: original),
    enableIconGlow: true,
    iconGlowColor: const Color(0xFFE28E4F),
    iconGlowRadius: 8,
    badgeLabel: '⚙ COPPER',
    badgeColor: const Color(0xFFE28E4F),
    badgeTextColor: const Color(0xFF14110F),
  );
}

class _CopperAppBar extends StatelessWidget implements PreferredSizeWidget {
  const _CopperAppBar({required this.child});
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
                  Color(0xFFE28E4F),
                  Color(0xFF49B89E),
                  Color(0xFFF0B43A),
                  Color(0xFFE28E4F),
                ],
              ),
            ),
          ),
        ],
      );
}
