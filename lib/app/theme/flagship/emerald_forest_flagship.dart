import 'package:flutter/material.dart';

import '../../../ui/widgets/project/flagship/emerald_forest_project_card.dart';
import '../../routing/transitions/emerald_canopy_transition.dart';
import 'flagship_config.dart';

FlagshipConfig buildEmeraldForestFlagshipConfig() {
  return FlagshipConfig(
    isFlagship: true,
    transitionDuration: const Duration(milliseconds: 380),
    transitionBuilder: EmeraldCanopyTransition.builder,
    cardBuilder: (ctx, data) => EmeraldForestProjectCard(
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
      colors: [Color(0xFFF3FBF6), Color(0xFFDFF2E6)],
    ),
    appBarWrapper: (_, original) => _EmeraldForestAppBar(child: original),
    enableIconGlow: false,
    badgeLabel: '✦ EMERALD',
    badgeColor: const Color(0xFF0A6E43),
    badgeTextColor: const Color(0xFFF9FEFB),
  );
}

class _EmeraldForestAppBar extends StatelessWidget implements PreferredSizeWidget {
  const _EmeraldForestAppBar({required this.child});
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
                  Color(0xFFB5DAC4),
                  Color(0xFF0A6E43),
                  Color(0xFFD6A030),
                  Color(0xFF0A6E43),
                  Color(0xFFB5DAC4),
                ],
              ),
            ),
          ),
        ],
      );
}
