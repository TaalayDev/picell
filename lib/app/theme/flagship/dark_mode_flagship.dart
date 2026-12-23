import 'package:flutter/material.dart';

import '../../../ui/widgets/project/flagship/dark_mode_project_card.dart';
import '../../routing/transitions/dark_mode_veil_transition.dart';
import 'flagship_config.dart';

FlagshipConfig buildDarkModeFlagshipConfig() {
  return FlagshipConfig(
    isFlagship: true,
    transitionDuration: const Duration(milliseconds: 300),
    transitionBuilder: DarkModeVeilTransition.builder,
    cardBuilder: (ctx, data) => DarkModeProjectCard(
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
      colors: [Color(0xFF0D1011), Color(0xFF171D1F)],
    ),
    appBarWrapper: (_, original) => _DarkModeAppBar(child: original),
    enableIconGlow: true,
    iconGlowColor: const Color(0xFF22D978),
    iconGlowRadius: 6,
    badgeLabel: '☾ DARK',
    badgeColor: const Color(0xFF22D978),
    badgeTextColor: const Color(0xFF08120D),
  );
}

class _DarkModeAppBar extends StatelessWidget implements PreferredSizeWidget {
  const _DarkModeAppBar({required this.child});
  final PreferredSizeWidget child;

  @override
  Size get preferredSize => Size(child.preferredSize.width, child.preferredSize.height + 1.25);

  @override
  Widget build(BuildContext context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          child,
          Container(
            height: 1.25,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xFF2E373B),
                  Color(0xFF22D978),
                  Color(0xFF7B9CFF),
                  Color(0xFF2E373B),
                ],
              ),
            ),
          ),
        ],
      );
}
