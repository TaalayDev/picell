import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../app/theme/theme.dart';
import '../../../core/utils/count_format_utils.dart';
import '../../../data/models/project_api_models.dart';
import '../../../l10n/strings.dart';
import '../../../providers/projects_provider.dart';
import '../community_project_actions.dart';
import '../pv/pv.dart';

typedef CommunityArtBuilder = Widget Function(ApiProject project);

enum _GalleryAction { open, like, download, local, share, author }

/// A community artwork: art on a checker tile, then title, author and counts.
/// Download and Share sit in the overflow menu, and over the art on hover.
class HomeGalleryCard extends ConsumerStatefulWidget {
  const HomeGalleryCard({
    super.key,
    required this.project,
    required this.onOpen,
    required this.onLike,
    this.onAuthor,
    this.heroTag,
    this.featured = false,
    this.art = networkArt,
  });

  static Widget networkArt(ApiProject project) => CachedNetworkImage(
        imageUrl: project.thumbnailUrl,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.none,
        errorWidget: (context, url, error) => Icon(Icons.broken_image_outlined, color: context.pv.textSecondary),
      );

  final ApiProject project;
  final VoidCallback onOpen;
  final VoidCallback onLike;
  final ValueChanged<String>? onAuthor;
  final String? heroTag;

  /// The single wide pick at the top of the feed.
  final bool featured;
  final CommunityArtBuilder art;

  @override
  ConsumerState<HomeGalleryCard> createState() => _HomeGalleryCardState();
}

class _HomeGalleryCardState extends ConsumerState<HomeGalleryCard> {
  bool _hovered = false;

  ApiProject get project => widget.project;

  void _run(BuildContext context, _GalleryAction action) {
    switch (action) {
      case _GalleryAction.open:
        widget.onOpen();
      case _GalleryAction.like:
        widget.onLike();
      case _GalleryAction.download:
        downloadCommunityProject(context, ref, project);
      case _GalleryAction.local:
        openDownloadedProject(context, ref, ref.read(localProjectByRemoteIdProvider(project.id)));
      case _GalleryAction.share:
        shareCommunityProject(context, project);
      case _GalleryAction.author:
        widget.onAuthor?.call(project.username!);
    }
  }

  List<PopupMenuEntry<_GalleryAction>> _menu(BuildContext context, bool downloaded) {
    final s = Strings.of(context);
    PopupMenuItem<_GalleryAction> item(_GalleryAction value, IconData icon, String label) => PopupMenuItem(
          value: value,
          child: Row(
            children: [
              Icon(icon, size: 18),
              const SizedBox(width: 10),
              Flexible(child: Text(label)),
            ],
          ),
        );
    return [
      item(_GalleryAction.open, Icons.open_in_new, s.openProject),
      item(
        _GalleryAction.like,
        project.isLiked == true ? Icons.favorite : Icons.favorite_border,
        project.isLiked == true ? s.unlike : s.like,
      ),
      if (downloaded)
        item(_GalleryAction.local, Icons.folder_open, s.openLocalProject)
      else
        item(_GalleryAction.download, Icons.download_outlined, s.download),
      item(_GalleryAction.share, Icons.share_outlined, s.share),
      if (widget.onAuthor != null && project.username != null)
        item(_GalleryAction.author, Icons.person_outline, s.byUserInline(project.displayName ?? project.username!)),
    ];
  }

  Future<void> _showMenuAt(Offset position, bool downloaded) async {
    final overlay = Overlay.of(context).context.findRenderObject()! as RenderBox;
    final action = await showMenu<_GalleryAction>(
      context: context,
      position: RelativeRect.fromRect(position & Size.zero, Offset.zero & overlay.size),
      items: _menu(context, downloaded),
    );
    if (action != null && mounted) _run(context, action);
  }

  @override
  Widget build(BuildContext context) {
    final pv = context.pv;
    final s = Strings.of(context);
    final downloaded = ref.watch(isProjectDownloadedProvider(project.id));
    final muted = pv.body(size: 12, color: pv.textSecondary, weight: FontWeight.w400);
    final liked = project.isLiked == true;
    final author = project.displayName ?? project.username;

    Widget art = PvCheckerboard(
      cell: 8,
      child: Padding(padding: const EdgeInsets.all(PvSpace.md), child: widget.art(project)),
    );
    if (widget.heroTag != null) art = Hero(tag: widget.heroTag!, child: art);

    Widget hoverButton(IconData icon, String tooltip, _GalleryAction action) => IconButton(
          tooltip: tooltip,
          onPressed: () => _run(context, action),
          icon: Icon(icon, size: 16),
          style: IconButton.styleFrom(
            backgroundColor: pv.surfaceHigh,
            foregroundColor: pv.textPrimary,
            fixedSize: const Size.square(32),
            minimumSize: const Size.square(32),
            padding: EdgeInsets.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
        );

    final tile = ClipRRect(
      borderRadius: BorderRadius.circular(PvRadius.thumb),
      child: Stack(
        fit: StackFit.expand,
        children: [
          art,
          Material(
            type: MaterialType.transparency,
            child: InkWell(onTap: widget.onOpen, child: Semantics(button: true, label: project.title)),
          ),
          if (_hovered)
            Positioned(
              top: PvSpace.sm,
              right: PvSpace.sm,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  downloaded
                      ? hoverButton(Icons.folder_open, s.openLocalProject, _GalleryAction.local)
                      : hoverButton(Icons.download_outlined, s.download, _GalleryAction.download),
                  const SizedBox(width: PvSpace.xs),
                  hoverButton(Icons.share_outlined, s.share, _GalleryAction.share),
                ],
              ),
            ),
        ],
      ),
    );

    Widget count(IconData icon, int value, {Color? color}) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 13, color: color ?? pv.textSecondary),
            const SizedBox(width: 3),
            Text(formatCount(value), style: muted),
          ],
        );

    final info = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                project.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: pv.body(size: widget.featured ? 16 : 14, weight: FontWeight.w600),
              ),
              Text.rich(
                TextSpan(
                  children: [
                    if (author != null) TextSpan(text: '$author · '),
                    TextSpan(
                      text: '${project.width}×${project.height}',
                      style: pv.pixelAccent(size: 12, color: pv.textSecondary),
                    ),
                  ],
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: muted,
              ),
              // Large counts on a narrow card shrink instead of overflowing.
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Semantics(
                      button: true,
                      label: liked ? s.unlike : s.like,
                      child: InkWell(
                        key: ValueKey('home-like-${project.id}'),
                        onTap: widget.onLike,
                        borderRadius: BorderRadius.circular(PvRadius.chip),
                        // A full touch target around a small count.
                        child: Container(
                          constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                          padding: const EdgeInsets.only(right: 10),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            widthFactor: 1,
                            heightFactor: 1,
                            child: count(
                              liked ? Icons.favorite : Icons.favorite_border,
                              project.likeCount,
                              color: liked ? pv.err : null,
                            ),
                          ),
                        ),
                      ),
                    ),
                    count(Icons.visibility_outlined, project.viewCount),
                  ],
                ),
              ),
            ],
          ),
        ),
        PopupMenuButton<_GalleryAction>(
          key: ValueKey('home-gallery-menu-${project.id}'),
          icon: Icon(Icons.more_horiz, size: 20, color: pv.textSecondary),
          onSelected: (action) => _run(context, action),
          itemBuilder: (context) => _menu(context, downloaded),
        ),
      ],
    );

    final content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        widget.featured ? SizedBox(height: 176, child: tile) : AspectRatio(aspectRatio: 1, child: tile),
        const SizedBox(height: PvSpace.sm),
        info,
      ],
    );

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onSecondaryTapUp: (details) => _showMenuAt(details.globalPosition, downloaded),
        child: widget.featured
            ? Container(
                padding: const EdgeInsets.fromLTRB(10, 10, 10, 8),
                decoration: BoxDecoration(
                  color: pv.surface,
                  borderRadius: BorderRadius.circular(PvRadius.card),
                  border: Border.all(color: pv.divider),
                ),
                child: content,
              )
            : content,
      ),
    );
  }
}
