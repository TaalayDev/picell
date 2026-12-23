import 'package:flutter/material.dart';

import '../../../ui/widgets/project/flagship/bioluminescent_brutalism_project_card.dart';
import '../../routing/transitions/bioluminescent_brutalism_pulse_transition.dart';
import 'flagship_config.dart';

FlagshipConfig buildBioluminescentBrutalismFlagshipConfig() {
  return FlagshipConfig(
    isFlagship: true,
    transitionDuration: const Duration(milliseconds: 380),
    transitionBuilder: BioluminescentBrutalismPulseTransition.builder,
    cardBuilder: (ctx, data) => BioluminescentBrutalismProjectCard(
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
      colors: [Color(0xFF0D1110), Color(0xFF18201E)],
    ),
    appBarWrapper: (_, original) => _BioluminescentBrutalismAppBar(child: original),
    enableIconGlow: true,
    iconGlowColor: const Color(0xFF6BFF3B),
    iconGlowRadius: 8,
    badgeLabel: '✦ BIO',
    badgeColor: const Color(0xFF6BFF3B),
    badgeTextColor: const Color(0xFF061404),
  );
}

class _BioluminescentBrutalismAppBar extends StatelessWidget implements PreferredSizeWidget {
  const _BioluminescentBrutalismAppBar({required this.child});
  final PreferredSizeWidget child;

  @override
  Size get preferredSize => Size(child.preferredSize.width, child.preferredSize.height + 2.0);

  @override
  Widget build(BuildContext context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          child,
          Container(
            height: 2.0,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xFF263230),
                  Color(0xFF6BFF3B),
                  Color(0xFF2CF2FF),
                  Color(0xFF6BFF3B),
                  Color(0xFF263230),
                ],
              ),
            ),
          ),
        ],
      );
}
