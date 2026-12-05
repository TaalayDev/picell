import 'package:flutter/material.dart';

import '../../../app/theme/theme.dart';
import '../../../data/models/project_model.dart';
import '../project/project_thumbnail.dart';
import '../pv/pv.dart';

/// A square checkerboard tile with a project's art centred on it.
class HomeThumbnail extends StatelessWidget {
  const HomeThumbnail({
    super.key,
    required this.project,
    this.radius = PvRadius.thumb,
    this.cell = 16,
    this.artScale = 0.62,
  });

  final Project project;
  final double radius;
  final double cell;

  /// Share of the tile the art may take.
  final double artScale;

  @override
  Widget build(BuildContext context) {
    final pv = context.pv;
    return AspectRatio(
      aspectRatio: 1,
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(color: pv.divider),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(radius),
          child: PvCheckerboard(
            cell: cell,
            child: FractionallySizedBox(
              widthFactor: artScale,
              heightFactor: artScale,
              child: ProjectThumbnailWidget(project: project, fit: BoxFit.contain, bare: true),
            ),
          ),
        ),
      ),
    );
  }
}
