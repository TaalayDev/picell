import 'package:flutter/material.dart';

import '../../../ui/widgets/project/flagship/toxic_waste_project_card.dart';
import '../../routing/transitions/toxic_sludge_transition.dart';
import 'flagship_config.dart';

FlagshipConfig buildToxicWasteFlagshipConfig() {
  return FlagshipConfig(
    isFlagship: true,
    transitionDuration: const Duration(milliseconds: 360),
    transitionBuilder: ToxicSludgeTransition.builder,
    cardBuilder: (ctx, data) => ToxicWasteProjectCard(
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
      colors: [Color(0xFF0A0F0D), Color(0xFF16231B)],
    ),
    appBarWrapper: (_, original) => _ToxicWasteAppBar(child: original),
    enableIconGlow: true,
    iconGlowColor: const Color(0xFF6CFF52),
    iconGlowRadius: 8,
    badgeLabel: '▲ TOXIC',
    badgeColor: const Color(0xFF6CFF52),
    badgeTextColor: const Color(0xFF081408),
  );
}

class _ToxicWasteAppBar extends StatelessWidget implements PreferredSizeWidget {
  const _ToxicWasteAppBar({required this.child});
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
                  Color(0xFF2E4537),
                  Color(0xFF6CFF52),
                  Color(0xFFF5E24B),
                  Color(0xFF6CFF52),
                  Color(0xFF2E4537),
                ],
              ),
            ),
          ),
        ],
      );
}
