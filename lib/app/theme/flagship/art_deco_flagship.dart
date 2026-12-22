import 'package:flutter/material.dart';

import '../../../ui/widgets/project/flagship/art_deco_project_card.dart';
import '../../routing/transitions/art_deco_curtain_transition.dart';
import 'flagship_config.dart';

FlagshipConfig buildArtDecoFlagshipConfig() {
  return FlagshipConfig(
    isFlagship: true,
    transitionDuration: const Duration(milliseconds: 360),
    transitionBuilder: ArtDecoCurtainTransition.builder,
    cardBuilder: (ctx, data) => ArtDecoProjectCard(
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
      colors: [Color(0xFF0C0B0E), Color(0xFF1D1914)],
    ),
    appBarWrapper: (_, original) => _ArtDecoAppBar(child: original),
    enableIconGlow: true,
    iconGlowColor: const Color(0xFFD9B44A),
    iconGlowRadius: 8,
    badgeLabel: '❖ DECO',
    badgeColor: const Color(0xFFD9B44A),
    badgeTextColor: const Color(0xFF0C0B0E),
  );
}

class _ArtDecoAppBar extends StatelessWidget implements PreferredSizeWidget {
  const _ArtDecoAppBar({required this.child});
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
                  Color(0xFFD9B44A),
                  Color(0xFF2AB3A6),
                  Color(0xFFF5EFE0),
                  Color(0xFFD9B44A),
                ],
              ),
            ),
          ),
        ],
      );
}
