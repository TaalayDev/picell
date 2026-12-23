import 'package:flutter/material.dart';

import '../../../ui/widgets/project/flagship/data_stream_project_card.dart';
import '../../routing/transitions/data_stream_pulse_transition.dart';
import 'flagship_config.dart';

FlagshipConfig buildDataStreamFlagshipConfig() {
  return FlagshipConfig(
    isFlagship: true,
    transitionDuration: const Duration(milliseconds: 380),
    transitionBuilder: DataStreamPulseTransition.builder,
    cardBuilder: (ctx, data) => DataStreamProjectCard(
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
      colors: [Color(0xFF040C09), Color(0xFF0C2019)],
    ),
    appBarWrapper: (_, original) => _DataStreamAppBar(child: original),
    enableIconGlow: true,
    iconGlowColor: const Color(0xFF1FF592),
    iconGlowRadius: 8,
    badgeLabel: '✦ STREAM',
    badgeColor: const Color(0xFF1FF592),
    badgeTextColor: const Color(0xFF03170D),
  );
}

class _DataStreamAppBar extends StatelessWidget implements PreferredSizeWidget {
  const _DataStreamAppBar({required this.child});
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
                  Color(0xFF132D24),
                  Color(0xFF1FF592),
                  Color(0xFF3EE0FF),
                  Color(0xFF1FF592),
                  Color(0xFF132D24),
                ],
              ),
            ),
          ),
        ],
      );
}
