import 'package:flutter/material.dart';

import '../../../ui/widgets/project/flagship/retro_wave_project_card.dart';
import '../../routing/transitions/retro_wave_transition.dart';
import 'flagship_config.dart';

FlagshipConfig buildRetroWaveFlagshipConfig() {
  return FlagshipConfig(
    isFlagship: true,
    transitionDuration: const Duration(milliseconds: 320),
    transitionBuilder: RetroWaveTransition.builder,
    cardBuilder: (ctx, data) => RetroWaveProjectCard(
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
      colors: [Color(0xFF0B0918), Color(0xFF1E103B)],
    ),
    appBarWrapper: (_, original) => _SynthwaveAppBar(child: original),
    enableIconGlow: true,
    iconGlowColor: const Color(0xFFFF2A85),
    iconGlowRadius: 8,
    badgeLabel: '80s WAVE',
    badgeColor: const Color(0xFFE01872),
    badgeTextColor: Colors.white,
  );
}

/// Wraps an [AppBar] with a razor-thin synthwave horizon accent line along its
/// bottom edge (magenta → ultraviolet → electric cyan).
class _SynthwaveAppBar extends StatelessWidget implements PreferredSizeWidget {
  const _SynthwaveAppBar({required this.child});

  final PreferredSizeWidget child;

  static const double _accentHeight = 1.5;

  @override
  Size get preferredSize => Size(child.preferredSize.width, child.preferredSize.height + _accentHeight);

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        child,
        Container(
          height: _accentHeight,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color(0xFFFF2A85),
                Color(0xFF9D5CFF),
                Color(0xFF2CF6FF),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
