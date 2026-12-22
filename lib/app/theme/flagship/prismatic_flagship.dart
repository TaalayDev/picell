import 'package:flutter/material.dart';

import '../../../ui/widgets/project/flagship/prismatic_project_card.dart';
import '../../routing/transitions/prismatic_refraction_transition.dart';
import 'flagship_config.dart';

FlagshipConfig buildPrismaticFlagshipConfig() {
  return FlagshipConfig(
    isFlagship: true,
    transitionDuration: const Duration(milliseconds: 340),
    transitionBuilder: PrismaticRefractionTransition.builder,
    cardBuilder: (ctx, data) => PrismaticProjectCard(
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
      colors: [Color(0xFF0A0B12), Color(0xFF1B1D34)],
    ),
    appBarWrapper: (_, original) => _PrismaticAppBar(child: original),
    enableIconGlow: true,
    iconGlowColor: const Color(0xFFE864D4),
    iconGlowRadius: 8,
    badgeLabel: '◈ PRISM',
    badgeColor: const Color(0xFFE864D4),
    badgeTextColor: const Color(0xFF0C0A14),
  );
}

class _PrismaticAppBar extends StatelessWidget implements PreferredSizeWidget {
  const _PrismaticAppBar({required this.child});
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
                  Color(0xFFFF5B7F),
                  Color(0xFFFFAE42),
                  Color(0xFFFFE45E),
                  Color(0xFF4AE396),
                  Color(0xFF38E4FF),
                  Color(0xFF7B8CFF),
                  Color(0xFFE864D4),
                ],
              ),
            ),
          ),
        ],
      );
}
