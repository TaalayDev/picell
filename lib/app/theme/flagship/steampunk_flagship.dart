import 'package:picell/app/theme/atelier.dart';
import 'package:flutter/material.dart';

import '../../../ui/widgets/project/flagship/steampunk_project_card.dart';
import '../../routing/transitions/steampunk_iris_transition.dart';
import 'flagship_config.dart';

FlagshipConfig buildSteampunkFlagshipConfig() {
  return FlagshipConfig(
    isFlagship: true,
    transitionDuration: const Duration(milliseconds: 320),
    transitionBuilder: SteampunkIrisTransition.builder,
    cardBuilder: (ctx, data) => SteampunkProjectCard(
      project: data.project,
      onTapProject: data.onTapProject,
      onDeleteProject: data.onDeleteProject,
      onEditProject: data.onEditProject,
      onUploadProject: data.onUploadProject,
      onUpdateProject: data.onUpdateProject,
      onDeleteCloudProject: data.onDeleteCloudProject,
    ),
    appBarGradient: const LinearGradient(
      colors: [Color(0xFF1C0F0A), Color(0xFF3D2B1F)],
    ),
    appBarWrapper: (_, original) => _AtelierAppBar(child: original),
    enableIconGlow: true,
    iconGlowColor: const Color(0xFFB87333),
    iconGlowRadius: 4,
    badgeLabel: 'ATELIER',
    badgeColor: Atelier.brass,
    badgeTextColor: const Color(0xFF1C0F0A),
  );
}

class _AtelierAppBar extends StatelessWidget implements PreferredSizeWidget {
  const _AtelierAppBar({required this.child});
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
                colors: [Atelier.wood, Atelier.brass, Atelier.teal],
              ),
            ),
          ),
        ],
      );
}
