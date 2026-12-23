import 'package:flutter/material.dart';

import '../../../ui/widgets/project/flagship/ocean_project_card.dart';
import '../../routing/transitions/ocean_tide_transition.dart';
import 'flagship_config.dart';

FlagshipConfig buildOceanFlagshipConfig() {
  return FlagshipConfig(
    isFlagship: true,
    transitionDuration: const Duration(milliseconds: 380),
    transitionBuilder: OceanTideTransition.builder,
    cardBuilder: (ctx, data) => OceanProjectCard(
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
      colors: [Color(0xFFF4FBFE), Color(0xFFE0F2FA)],
    ),
    appBarWrapper: (_, original) => _OceanAppBar(child: original),
    enableIconGlow: false,
    badgeLabel: '✦ OCEAN',
    badgeColor: const Color(0xFF03649E),
    badgeTextColor: const Color(0xFFFAFDFF),
  );
}

class _OceanAppBar extends StatelessWidget implements PreferredSizeWidget {
  const _OceanAppBar({required this.child});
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
                  Color(0xFFBADCEB),
                  Color(0xFF03649E),
                  Color(0xFF38BDF8),
                  Color(0xFFB84214),
                  Color(0xFFBADCEB),
                ],
              ),
            ),
          ),
        ],
      );
}
