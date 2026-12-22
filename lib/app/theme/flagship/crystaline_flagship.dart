import 'package:flutter/material.dart';

import '../../../ui/widgets/project/flagship/crystaline_project_card.dart';
import '../../routing/transitions/crystaline_shard_transition.dart';
import 'flagship_config.dart';

FlagshipConfig buildCrystalineFlagshipConfig() {
  return FlagshipConfig(
    isFlagship: true,
    transitionDuration: const Duration(milliseconds: 340),
    transitionBuilder: CrystalineShardTransition.builder,
    cardBuilder: (ctx, data) => CrystalineProjectCard(
      project: data.project,
      onTapProject: data.onTapProject,
      onDeleteProject: data.onDeleteProject,
      onEditProject: data.onEditProject,
      onUploadProject: data.onUploadProject,
      onUpdateProject: data.onUpdateProject,
      onDeleteCloudProject: data.onDeleteCloudProject,
    ),
    appBarGradient: const LinearGradient(
      colors: [Color(0xFF161124), Color(0xFF28184B)],
    ),
    appBarWrapper: (_, original) => _CrystalAppBar(child: original),
    enableIconGlow: true,
    iconGlowColor: const Color(0xFFAF7CE8),
    iconGlowRadius: 10,
    badgeLabel: '💎 CRYSTAL',
    badgeColor: const Color(0xFF7A3FA0),
    badgeTextColor: Colors.white,
  );
}

class _CrystalAppBar extends StatelessWidget implements PreferredSizeWidget {
  const _CrystalAppBar({required this.child});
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
                  Color(0xFF7A3FA0),
                  Color(0xFF7BE0D6),
                  Color(0xFFEDE6F7),
                  Color(0xFFAF7CE8),
                ],
              ),
            ),
          ),
        ],
      );
}
