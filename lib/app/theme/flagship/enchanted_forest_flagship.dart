import 'package:flutter/material.dart';

import '../../../ui/widgets/project/flagship/enchanted_forest_project_card.dart';
import '../../routing/transitions/enchanted_mist_transition.dart';
import 'flagship_config.dart';

FlagshipConfig buildEnchantedForestFlagshipConfig() {
  return FlagshipConfig(
    isFlagship: true,
    transitionDuration: const Duration(milliseconds: 380),
    transitionBuilder: EnchantedMistTransition.builder,
    cardBuilder: (ctx, data) => EnchantedForestProjectCard(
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
      colors: [Color(0xFF0B170E), Color(0xFF182B1E)],
    ),
    appBarWrapper: (_, original) => _EnchantedForestAppBar(child: original),
    enableIconGlow: true,
    iconGlowColor: const Color(0xFFE2B95F),
    iconGlowRadius: 8,
    badgeLabel: '✦ GLADE',
    badgeColor: const Color(0xFFE2B95F),
    badgeTextColor: const Color(0xFF101D13),
  );
}

class _EnchantedForestAppBar extends StatelessWidget implements PreferredSizeWidget {
  const _EnchantedForestAppBar({required this.child});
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
                  Color(0xFF2D4534),
                  Color(0xFF6BD9A6),
                  Color(0xFFE2B95F),
                  Color(0xFF6BD9A6),
                  Color(0xFF2D4534),
                ],
              ),
            ),
          ),
        ],
      );
}
