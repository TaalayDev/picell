import 'package:flutter/material.dart';

import '../../../ui/widgets/project/flagship/studio_dark_project_card.dart';
import '../../routing/transitions/studio_precision_transition.dart';
import 'flagship_config.dart';

FlagshipConfig buildStudioDarkFlagshipConfig() {
  return FlagshipConfig(
    isFlagship: true,
    transitionDuration: const Duration(milliseconds: 240),
    cardBuilder: (ctx, data) => StudioDarkProjectCard(
      project: data.project,
      onTapProject: data.onTapProject,
      onDeleteProject: data.onDeleteProject,
      onEditProject: data.onEditProject,
      onUploadProject: data.onUploadProject,
      onUpdateProject: data.onUpdateProject,
      onDeleteCloudProject: data.onDeleteCloudProject,
    ),
    transitionBuilder: StudioPrecisionTransition.builder,
    appBarGradient: const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFF0B0B0D), Color(0xFF131316)],
    ),
    appBarWrapper: (_, original) => _StudioAppBar(child: original),
    enableIconGlow: true,
    iconGlowColor: const Color(0xFF4C9AFF),
    iconGlowRadius: 6,
    badgeLabel: '◆ STUDIO',
    badgeColor: const Color(0xFF1E63C4),
    badgeTextColor: Colors.white,
  );
}

class _StudioAppBar extends StatelessWidget implements PreferredSizeWidget {
  const _StudioAppBar({required this.child});
  final PreferredSizeWidget child;

  @override
  Size get preferredSize => Size(child.preferredSize.width, child.preferredSize.height + 1);

  @override
  Widget build(BuildContext context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          child,
          Container(
            height: 1,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xFF232327),
                  Color(0x664C9AFF),
                  Color(0xFF232327),
                ],
                stops: [0.0, 0.5, 1.0],
              ),
            ),
          ),
        ],
      );
}
