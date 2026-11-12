import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:flutter_vector_icons/flutter_vector_icons.dart';

import '../../../../core.dart';
import '../../../../data.dart';
import '../../../../l10n/strings.dart';
import '../../../../app/theme/mix/pv_styles.dart';
import '../../pv/pv.dart';
import '../../../../app/theme/flagship/flagship_extensions.dart';
import '../project_menu_button.dart';
import '../theme_aware_project_card.dart';
import '../project_thumbnail.dart';

/// Mobile "home" block of the Projects screen: a Resume card for the last
/// edited project, then a horizontal rail of all projects with a Create tile.
/// Handles its own loading, empty and error states.
class PvMyProjects extends HookWidget {
  const PvMyProjects({
    super.key,
    required this.projects,
    required this.onCreateNew,
    required this.onTapProject,
    required this.onDeleteProject,
    required this.onEditProject,
    required this.onUploadProject,
    required this.onUpdateProject,
    required this.onDeleteCloudProject,
    required this.onRetry,
  });

  final AsyncValue<List<Project>> projects;
  final VoidCallback onCreateNew;
  final void Function(Project) onTapProject;
  final void Function(Project) onDeleteProject;
  final void Function(Project) onEditProject;
  final void Function(Project) onUploadProject;
  final void Function(Project) onUpdateProject;
  final void Function(Project) onDeleteCloudProject;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final searchController = useTextEditingController();
    final query = useState('');
    final showSearch = useState(false);

    useEffect(() {
      void listener() => query.value = searchController.text;
      searchController.addListener(listener);
      return () => searchController.removeListener(listener);
    }, [searchController]);

    final pv = context.pv;
    final strings = Strings.of(context);

    final Widget body = projects.when(
      loading: () => const KeyedSubtree(key: ValueKey('loading'), child: PvProjectsSkeleton(compact: true)),
      error: (_, __) => KeyedSubtree(
        key: const ValueKey('error'),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Text(strings.anErrorOccurred, style: pv.body(size: 13, color: pv.textSecondary)),
              TextButton(onPressed: onRetry, child: Text(strings.tryAgain)),
            ],
          ),
        ),
      ),
      data: (all) {
        if (all.isEmpty) {
          return KeyedSubtree(
              key: const ValueKey('empty'), child: PvEmptyProjects(onCreate: onCreateNew, compact: true));
        }

        final sorted = List<Project>.of(all)..sort((a, b) => b.editedAt.compareTo(a.editedAt));
        final q = query.value.trim().toLowerCase();
        final filtered = q.isEmpty ? sorted : sorted.where((p) => p.name.toLowerCase().contains(q)).toList();

        return KeyedSubtree(
          key: const ValueKey('data'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                child: PvEntrance(child: PvResumeCard(project: sorted.first, onResume: () => onTapProject(sorted.first))),
              ),
              PvEntrance(
                index: 1,
                child: PvSectionHeader(
                  title: '${strings.myProjects} (${all.length})',
                  trailing: IconButton(
                    tooltip: strings.search,
                    icon: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 180),
                      transitionBuilder: (child, animation) => RotationTransition(
                        turns: Tween(begin: 0.75, end: 1.0).animate(animation),
                        child: FadeTransition(opacity: animation, child: child),
                      ),
                      child: Icon(
                        showSearch.value ? Feather.x : Feather.search,
                        key: ValueKey(showSearch.value),
                        size: 18,
                        color: pv.textSecondary,
                      ),
                    ),
                    onPressed: () {
                      showSearch.value = !showSearch.value;
                      if (!showSearch.value) searchController.clear();
                    },
                  ),
                ),
              ),
              AnimatedSize(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                alignment: Alignment.topCenter,
                child: showSearch.value
                    ? Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                        child: TextField(
                          controller: searchController,
                          autofocus: true,
                          style: pv.body(size: 14),
                          decoration: InputDecoration(
                            isDense: true,
                            hintText: strings.search,
                            prefixIcon: const Icon(Feather.search, size: 16),
                            filled: true,
                            fillColor: pv.surfaceHigh,
                            border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
                          ),
                        ),
                      )
                    : const SizedBox(width: double.infinity),
              ),
              SizedBox(
                height: 112 + MediaQuery.textScalerOf(context).scale(44),
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.fromLTRB(12, 4, 12, 4),
                  itemCount: filtered.length + 1,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, i) {
                    if (i == 0) return PvEntrance(index: 2, child: PvCreateTile(onTap: onCreateNew, width: 96));
                    final project = filtered[i - 1];
                    return PvEntrance(
                      key: ValueKey('entrance-${project.id}'),
                      index: i + 2,
                      child: PvProjectTile(
                        key: ValueKey(project.id),
                        compact: true,
                        width: 140,
                        project: project,
                        onTap: () => onTapProject(project),
                        onDelete: onDeleteProject,
                        onEdit: onEditProject,
                        onUpload: onUploadProject,
                        onUpdate: onUpdateProject,
                        onDeleteCloud: onDeleteCloudProject,
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );

    // Skeleton, empty and content cross-fade instead of popping in.
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 280),
      switchInCurve: Curves.easeOut,
      layoutBuilder: (current, previous) => Stack(
        alignment: Alignment.topCenter,
        children: [...previous, if (current != null) current],
      ),
      child: body,
    );
  }
}

/// Sync-state chip shared by the Resume card and project tiles.
class _SyncChip extends StatelessWidget {
  const _SyncChip({required this.project});

  final Project project;

  @override
  Widget build(BuildContext context) {
    final pv = context.pv;
    final strings = Strings.of(context);
    return project.isCloudSynced
        ? PvChip(label: strings.synced, icon: Icons.cloud_done_outlined, color: pv.ok, solid: true)
        : PvChip(label: strings.local, icon: Icons.smartphone, color: pv.textSecondary, solid: true);
  }
}

/// A project thumbnail that eases up while the card around it is hovered.
class _Thumb extends StatelessWidget {
  const _Thumb({required this.project});

  final Project project;

  @override
  Widget build(BuildContext context) => ClipRect(
        child: PvBox(
          style: PvStyles.thumbnail(),
          child: ProjectThumbnailWidget(project: project, fit: BoxFit.contain),
        ),
      );
}

/// Compact mobile resume row; the desktop uses [PvResumeCardWide].
class PvResumeCard extends StatelessWidget {
  const PvResumeCard({super.key, required this.project, required this.onResume});

  final Project project;
  final VoidCallback onResume;

  @override
  Widget build(BuildContext context) {
    final pv = context.pv;
    final strings = Strings.of(context);
    return PvCard(
      onTap: onResume,
      padding: const EdgeInsets.all(10),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(pv.cardRadius.clamp(0, 8)),
            child: SizedBox.square(dimension: 56, child: _Thumb(project: project)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(strings.continueWhereYouLeftOff.toUpperCase(),
                    maxLines: 1, overflow: TextOverflow.ellipsis, style: pv.pixelLabel(size: 9, color: pv.accent)),
                const SizedBox(height: 3),
                Text(project.name,
                    maxLines: 1, overflow: TextOverflow.ellipsis, style: pv.body(size: 14, weight: FontWeight.w600)),
                Text('${project.width}×${project.height} · ${formatLastEdited(context, project.editedAt)}',
                    maxLines: 1, overflow: TextOverflow.ellipsis, style: pv.body(size: 11, color: pv.textSecondary)),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Tooltip(
            message: strings.resumeProject,
            child: SizedBox.square(
              dimension: 40,
              child: PvBox(
                style: PvStyles.roundButton(),
                onPress: onResume,
                semanticsLabel: strings.resumeProject,
                alignment: Alignment.center,
                child: Icon(Icons.play_arrow_rounded, color: pv.ink, size: 24),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class PvCreateTile extends StatelessWidget {
  const PvCreateTile({super.key, required this.onTap, this.width = 160});

  final VoidCallback onTap;

  /// Null fills the grid cell it is placed in.
  final double? width;

  @override
  Widget build(BuildContext context) {
    final pv = context.pv;
    final label = Strings.of(context).create;
    return SizedBox(
      width: width,
      child: PvBox(
        style: PvStyles.createTile(),
        onPress: onTap,
        semanticsLabel: label,
        alignment: Alignment.center,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            PvBox(style: PvStyles.createIcon(), child: Icon(Icons.add_circle_outline, color: pv.accent, size: 48)),
            const SizedBox(height: 10),
            Text(label, style: pv.body(size: 14, weight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}

/// True when the active theme ships its own project card.
bool _hasFlagshipCard(BuildContext context) =>
    context.flagship?.isFlagship == true && context.flagship?.cardBuilder != null;

const double _flagshipCardWidth = 230;

class PvProjectTile extends StatelessWidget {
  const PvProjectTile({
    super.key,
    this.width = 160,
    this.compact = false,
    required this.project,
    required this.onTap,
    required this.onDelete,
    required this.onEdit,
    required this.onUpload,
    required this.onUpdate,
    required this.onDeleteCloud,
  });

  /// Compact mobile cards keep the project actions in a shorter rail.
  final bool compact;

  /// Null fills the grid cell and shows a square thumbnail.
  final double? width;
  final Project project;
  final VoidCallback onTap;
  final void Function(Project) onDelete;
  final void Function(Project) onEdit;
  final void Function(Project) onUpload;
  final void Function(Project) onUpdate;
  final void Function(Project) onDeleteCloud;

  Widget _fixedOrSquare(Widget child) =>
      width == null ? AspectRatio(aspectRatio: 1, child: child) : SizedBox(height: compact ? 88 : 150, child: child);

  @override
  Widget build(BuildContext context) {
    final pv = context.pv;
    if (!compact && _hasFlagshipCard(context)) {
      // The theme's own card, shrunk to fit the rail if a tall canvas makes it taller.
      final card = ThemeAwareProjectCard(
        project: project,
        onTapProject: (_) => onTap(),
        onDeleteProject: onDelete,
        onEditProject: onEdit,
        onUploadProject: onUpload,
        onUpdateProject: onUpdate,
        onDeleteCloudProject: onDeleteCloud,
      );
      if (width == null) return card;
      // Flagship cards lay out chips and buttons side by side and need room.
      final cardWidth = width! < _flagshipCardWidth ? _flagshipCardWidth : width!;
      return SizedBox(
        width: cardWidth,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.topCenter,
          child: SizedBox(width: cardWidth, child: card),
        ),
      );
    }
    return ProjectContextMenuRegion(
      project: project,
      onTapProject: (_) => onTap(),
      onDeleteProject: onDelete,
      onEditProject: onEdit,
      onUploadProject: onUpload,
      onUpdateProject: onUpdate,
      onDeleteCloudProject: onDeleteCloud,
      child: SizedBox(
        width: width,
        child: PvCard(
          onTap: onTap,
          padding: EdgeInsets.zero,
          clip: true,
          semanticLabel: project.name,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _fixedOrSquare(
                Stack(
                  fit: StackFit.expand,
                  children: [
                    _Thumb(project: project),
                    if (!compact) Positioned(left: 8, bottom: 8, child: _SyncChip(project: project)),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 6, 0, 0),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            project.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: pv.body(size: 14, weight: FontWeight.w600),
                          ),
                          Text(
                            '${project.width}×${project.height} · ${formatLastEdited(context, project.editedAt)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: pv.body(size: 12, color: pv.textSecondary, weight: FontWeight.w400),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(
                      width: 40,
                      height: 44,
                      child: ProjectMenuButton(
                        project: project,
                        onTapProject: (_) => onTap(),
                        onDeleteProject: onDelete,
                        onEditProject: onEdit,
                        onUploadProject: onUpload,
                        onUpdateProject: onUpdate,
                        onDeleteCloudProject: onDeleteCloud,
                        iconSize: 18,
                        buttonSize: 40,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// First-run state: a pixel pencil that draws itself in, short copy and the
/// hero create button.
class PvEmptyProjects extends StatelessWidget {
  final bool compact;
  const PvEmptyProjects({super.key, required this.onCreate, this.compact = false});

  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final pv = context.pv;
    final strings = Strings.of(context);
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: PvEntrance(
        child: PvCard(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 20),
          child: Column(
            children: [
              if (!compact)
                ClipRRect(
                  borderRadius: BorderRadius.circular((pv.cardRadius * 0.8).clamp(0, 16)),
                  child: SizedBox(
                    width: 120,
                    height: 120,
                    child: PvCheckerboard(
                      cell: 16,
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: TweenAnimationBuilder<double>(
                          tween: Tween(begin: still ? 1 : 0, end: 1),
                          duration: const Duration(milliseconds: 900),
                          curve: Curves.easeOut,
                          builder: (context, t, _) => CustomPaint(painter: _PencilPainter(pv, t)),
                        ),
                      ),
                    ),
                  ),
                ),
              if (!compact) const SizedBox(height: 16),
              Text(
                strings.noProjectsYet.toUpperCase(),
                textAlign: TextAlign.center,
                style: pv.pixelLabel(size: 18).copyWith(letterSpacing: 1),
              ),
              const SizedBox(height: 6),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 280),
                child: Text(
                  strings.noProjectsSubtitle,
                  textAlign: TextAlign.center,
                  style: pv.body(size: 14, color: pv.textSecondary, weight: FontWeight.w400),
                ),
              ),
              const SizedBox(height: 16),
              PvPixelButton(label: strings.createFirstProject, icon: Feather.plus, height: 52, onPressed: onCreate),
            ],
          ),
        ),
      ),
    );
  }
}

/// Diagonal pixel pencil drawn on a 10x10 grid from theme colors.
/// [progress] reveals it from the tip down, one row after another.
class _PencilPainter extends CustomPainter {
  _PencilPainter(this.pv, [this.progress = 1]);

  final PvTokens pv;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    const n = 10;
    final cell = size.shortestSide / n;
    final paint = Paint();
    void px(int r, int c, Color color) {
      if (r < 0 || c < 0 || r >= n || c >= n) return;
      canvas.drawRect(Rect.fromLTWH(c * cell, r * cell, cell + 0.5, cell + 0.5), paint..color = color);
    }

    final rows = (progress * n).ceil();
    for (var r = 0; r < n && r < rows; r++) {
      final body = switch (r) {
        <= 1 => pv.primary,
        2 => pv.textSecondary,
        <= 7 => pv.accent,
        8 => pv.warn,
        _ => pv.textPrimary,
      };
      px(r, n - 1 - r, body);
      px(r, n - r, pv.divider);
      px(r, n - 2 - r, pv.divider);
    }
  }

  @override
  bool shouldRepaint(_PencilPainter old) => old.pv != pv || old.progress != progress;
}

/// Shimmer placeholder matching the Resume card and project rail.
class PvProjectsSkeleton extends StatelessWidget {
  const PvProjectsSkeleton({super.key, this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PvShimmerBox(height: compact ? 80 : 290, radius: 16),
          const SizedBox(height: 20),
          const PvShimmerBox(width: 140, height: 18, radius: 4),
          const SizedBox(height: 12),
          SizedBox(
            height: compact ? 148 : 190,
            child: ListView(
              scrollDirection: Axis.horizontal,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                for (var i = 0; i < 3; i++) ...[
                  PvShimmerBox(width: compact ? 140 : 160, height: compact ? 140 : 158, radius: 16),
                  const SizedBox(width: 12),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Desktop variant of [PvResumeCard]: thumbnail on the left, details and the
/// Resume button on the right.
class PvResumeCardWide extends StatelessWidget {
  const PvResumeCardWide({super.key, required this.project, required this.onResume});

  final Project project;
  final VoidCallback onResume;

  @override
  Widget build(BuildContext context) {
    final pv = context.pv;
    final strings = Strings.of(context);
    return PvEntrance(
      child: PvCard(
        onTap: onResume,
        padding: EdgeInsets.zero,
        clip: true,
        semanticLabel: project.name,
        child: SizedBox(
          height: 240,
          child: Row(
            children: [
              SizedBox(
                width: 300,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    _Thumb(project: project),
                    Positioned(left: 10, top: 10, child: _SyncChip(project: project)),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      PvEntrance(
                        index: 1,
                        offset: const Offset(12, 0),
                        child: Text(
                          strings.continueWhereYouLeftOff.toUpperCase(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: pv.pixelLabel(size: 11, color: pv.accent).copyWith(letterSpacing: 1),
                        ),
                      ),
                      const SizedBox(height: 6),
                      PvEntrance(
                        index: 2,
                        offset: const Offset(12, 0),
                        child: Text(
                          project.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: pv.body(size: 28, weight: FontWeight.w700),
                        ),
                      ),
                      const SizedBox(height: 4),
                      PvEntrance(
                        index: 3,
                        offset: const Offset(12, 0),
                        child: Text(
                          '${project.width}×${project.height} · ${formatLastEdited(context, project.editedAt)}',
                          style: pv.body(size: 14, color: pv.textSecondary, weight: FontWeight.w400),
                        ),
                      ),
                      const Spacer(),
                      PvEntrance(
                        index: 4,
                        offset: const Offset(0, 10),
                        child: PvBox(
                          style: PvStyles.pillButton(),
                          onPress: onResume,
                          semanticsLabel: strings.resumeProject,
                          padding: const EdgeInsets.only(left: 18, right: 24),
                          child: SizedBox(
                            height: 48,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.play_arrow_rounded, color: pv.ink, size: 24),
                                const SizedBox(width: 6),
                                Text(strings.resumeProject,
                                    style: pv.body(size: 15, color: pv.ink, weight: FontWeight.w700)),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "Start something new": canvas size presets and an import drop zone.
class PvQuickCreatePanel extends StatelessWidget {
  const PvQuickCreatePanel(
      {super.key, required this.onPickSize, required this.onImport, this.sizes = const [16, 32, 64, 128]});

  final void Function(int size) onPickSize;
  final VoidCallback onImport;
  final List<int> sizes;

  @override
  Widget build(BuildContext context) {
    final pv = context.pv;
    final strings = Strings.of(context);
    return PvEntrance(
      index: 1,
      child: SizedBox(
        height: 240,
        child: PvCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(strings.startSomethingNew, style: pv.body(size: 15, weight: FontWeight.w600)),
              Text(strings.pickCanvasSize, style: pv.body(size: 12, color: pv.textSecondary, weight: FontWeight.w400)),
              const SizedBox(height: 12),
              Expanded(
                child: GridView.count(
                  crossAxisCount: 2,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                  childAspectRatio: 3.2,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    for (final (i, size) in sizes.indexed)
                      PvEntrance(
                        index: i + 2,
                        offset: const Offset(0, 8),
                        child: PvBox(
                          style: PvStyles.optionChip(),
                          onPress: () => onPickSize(size),
                          semanticsLabel: '$size×$size',
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          alignment: Alignment.centerLeft,
                          child: Row(
                            children: [
                              Icon(Icons.crop_square, size: 16 + size / 128 * 8, color: pv.accent),
                              const SizedBox(width: 10),
                              Flexible(
                                child: Text('$size×$size',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: pv.body(size: 14, weight: FontWeight.w600)),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 48,
                child: PvBox(
                  style: PvStyles.dropZone(),
                  onPress: onImport,
                  semanticsLabel: strings.importImageOrProject,
                  alignment: Alignment.center,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Feather.upload, size: 18, color: pv.textSecondary),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          strings.importImageOrProject,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: pv.body(size: 14, weight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Responsive grid of project tiles with a Create tile first.
class PvProjectsGrid extends StatelessWidget {
  const PvProjectsGrid({
    super.key,
    required this.projects,
    required this.onCreateNew,
    required this.onTapProject,
    required this.onDeleteProject,
    required this.onEditProject,
    required this.onUploadProject,
    required this.onUpdateProject,
    required this.onDeleteCloudProject,
  });

  final List<Project> projects;
  final VoidCallback onCreateNew;
  final void Function(Project) onTapProject;
  final void Function(Project) onDeleteProject;
  final void Function(Project) onEditProject;
  final void Function(Project) onUploadProject;
  final void Function(Project) onUpdateProject;
  final void Function(Project) onDeleteCloudProject;

  @override
  Widget build(BuildContext context) {
    const cell = 180.0;
    const gap = 16.0;
    return SizedBox(
      height: cell + (_hasFlagshipCard(context) ? 120 : 60),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        itemCount: projects.length + 1,
        separatorBuilder: (_, __) => const SizedBox(width: gap),
        itemBuilder: (context, i) {
          if (i == 0) return PvEntrance(index: 1, child: PvCreateTile(onTap: onCreateNew, width: cell));
          final project = projects[i - 1];
          return PvEntrance(
            key: ValueKey('entrance-${project.id}'),
            index: i + 1,
            child: PvProjectTile(
              key: ValueKey(project.id),
              width: cell,
              project: project,
              onTap: () => onTapProject(project),
              onDelete: onDeleteProject,
              onEdit: onEditProject,
              onUpload: onUploadProject,
              onUpdate: onUpdateProject,
              onDeleteCloud: onDeleteCloudProject,
            ),
          );
        },
      ),
    );
  }
}
