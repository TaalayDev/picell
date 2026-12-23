import 'package:flutter/material.dart';

import '../../../ui/widgets/project/flagship/lofi_night_project_card.dart';
import '../../routing/transitions/lofi_vinyl_transition.dart';
import 'flagship_config.dart';

FlagshipConfig buildLofiNightFlagshipConfig() {
  return FlagshipConfig(
    isFlagship: true,
    transitionDuration: const Duration(milliseconds: 360),
    transitionBuilder: LofiVinylTransition.builder,
    cardBuilder: (ctx, data) => LofiNightProjectCard(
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
      colors: [Color(0xFF11101E), Color(0xFF201E38)],
    ),
    appBarWrapper: (_, original) => _LofiNightAppBar(child: original),
    enableIconGlow: true,
    iconGlowColor: const Color(0xFFF7C36A),
    iconGlowRadius: 8,
    badgeLabel: '♪ LOFI',
    badgeColor: const Color(0xFFF7C36A),
    badgeTextColor: const Color(0xFF16110A),
  );
}

class _LofiNightAppBar extends StatelessWidget implements PreferredSizeWidget {
  const _LofiNightAppBar({required this.child});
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
                  Color(0xFF383559),
                  Color(0xFFAE9BFF),
                  Color(0xFFF7C36A),
                  Color(0xFFAE9BFF),
                  Color(0xFF383559),
                ],
              ),
            ),
          ),
        ],
      );
}
