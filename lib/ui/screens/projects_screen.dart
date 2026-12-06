import '../../core/services/analytics_features.dart';
import 'dart:async';
import 'dart:math';
import 'dart:typed_data';

import 'package:uuid/uuid.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show LogicalKeyboardKey, rootBundle;
import '../../debug/screenshot_studio/ui/screenshot_studio_screen.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';


import '../../data/models/subscription_model.dart';
import '../../data/models/project_api_models.dart';
import '../../data/models/template.dart';
import '../../l10n/strings.dart';
import '../../data.dart';
import '../../core.dart';
import '../../providers/auth_provider.dart';
import '../../providers/ad/interstitial_ad_controller.dart';
import '../../providers/project_upload_provider.dart';
import '../../providers/projects_provider.dart';
import '../../providers/providers.dart';
import '../../providers/progression_provider.dart';
import '../../providers/subscription_provider.dart';
import '../widgets/dialogs/auth_dialog.dart';
import '../widgets/animated_background.dart';
import '../widgets/project/projects_account_menu.dart';
import '../widgets/dialogs/delete_project_dialog.dart';
import '../widgets/dialogs/project_upload_dialog.dart' hide CheckerboardPainter;
import '../widgets/dialogs/feedback_prompt_dialog.dart';
import '../../providers/discovery_slides_provider.dart';
import '../widgets/discovery/discovery_carousel.dart';
import '../widgets/home/home_community.dart';
import '../widgets/home/home_first_run.dart';
import '../widgets/home/home_new_sheet.dart';
import '../widgets/home/home_presets.dart';
import '../widgets/home/home_quests.dart';
import '../widgets/home/home_quick_create.dart';
import '../widgets/discovery/whats_new.dart';
import '../widgets/drop_target_overlay.dart';
import '../widgets/home/home_shell.dart';
import '../widgets/home/home_challenges.dart';
import '../widgets/home/home_library_controls.dart';
import '../widgets/home/home_project_card.dart';
import '../widgets/home/home_studio.dart';
import '../../providers/home_tab_provider.dart';
import '../widgets.dart';
import '../widgets/theme_selector_sheet.dart';
import 'feedback_screen.dart';
import 'effect_store_screen.dart';
import 'subscription_screen.dart';
import 'about_screen.dart';
import '../../app/routing/flagship_page_route.dart';
import 'editor_workspace_screen.dart';
import 'project_detail_screen.dart';

part 'projects/project_actions.dart';
part 'projects/desktop_projects.dart';

class ProjectsScreen extends HookConsumerWidget with _ProjectsScreenActions {
  const ProjectsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final projects = ref.watch(projectsProvider);
    final overlayLoader = useState<OverlayEntry?>(null);

    final subscription = ref.watch(subscriptionStateProvider);
    final claimableQuests = ref.watch(progressionProvider.select((state) => state.claimableCount));

    final reviewService = ref.watch(inAppReviewProvider);

    final authState = ref.watch(authProvider);

    useEffect(() {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        checkAndShowReviewDialog(context, ref);
      });

      return () {
        if (overlayLoader.value?.mounted == true) {
          overlayLoader.value?.remove();
        }
      };
    }, []);

    useEffect(() {
      if (ref.read(localStorageProvider).feedbackPromptNeverAskAgain) {
        return null;
      }

      final timer = Timer(const Duration(seconds: 5), () async {
        if (!context.mounted) return;
        final count = await reviewService.getSessionCount();
        if ((count == 2 || count % 5 == 0) && context.mounted) {
          FeedbackPromptDialog.show(context, () {
            _navigateToFeedback(context, ref);
          });
        }
      });
      return timer.cancel;
    }, []);

    Future<void> importProject() => _importProject(context, ref);

    void showAbout() => showDialog(
          context: context,
          builder: (_) => Dialog(
            child: ClipRRect(
              clipBehavior: Clip.antiAlias,
              borderRadius: BorderRadius.circular(16),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 600),
                child: const AboutScreen(),
              ),
            ),
          ),
        );

    void newProject() => _showNewSheet(context, ref, subscription);

    Future<void> duplicate(Project project) async {
      final strings = Strings.of(context);
      final loader = showLoader(context, loadingText: strings.creatingProject);
      Object? failure;
      try {
        await ref
            .read(projectsProvider.notifier)
            .duplicateProject(project.id, name: strings.homeCopyName(project.name));
      } catch (e) {
        failure = e;
      }
      loader.remove();
      if (failure != null && context.mounted) {
        showTopFlushbar(context, message: Text(strings.anErrorOccurred));
      }
    }

    final actions = HomeProjectActions(
      open: (project) => _openProject(context, ref, project, overlayLoader),
      delete: (project) => _onDeleteProject(context, ref, project, authState),
      rename: (project) => ref.read(projectsProvider.notifier).renameProject(project.id, project.name),
      upload: (project) => _onUploadProject(context, ref, project, authState),
      update: (project) => _onUpdateProject(context, ref, project, authState),
      deleteCloud: (project) => _onDeleteCloudProject(context, ref, project, authState),
      duplicate: duplicate,
    );

    Widget studio(PvHomeLayout layout, {bool libraryOnly = false}) {
      final wide = layout == PvHomeLayout.rail;
      final maxCanvasSize = subscription.getFeatureLimit<int>(SubscriptionFeature.maxCanvasSize);
      final lastSize = HomeLastSize.read(ref.read(localStorageProvider));
      void pick(HomePreset preset) => _createFromPreset(context, ref, subscription, preset);
      return HomeStudio(
        libraryOnly: libraryOnly,
        projects: projects,
        layout: layout,
        actions: actions,
        onImport: importProject,
        onRetry: () => ref.refresh(projectsProvider),
        challenges: HomeChallenges(
          panel: wide,
          onStartDrawing: newProject,
          padding: wide ? EdgeInsets.zero : const EdgeInsets.only(top: PvSpace.md),
        ),
        quickCreate: wide
            ? HomeQuickCreate(
                onPick: pick,
                onImport: importProject,
                maxCanvasSize: maxCanvasSize,
                lastSize: lastSize,
              )
            : null,
        firstRun: HomeFirstRun(
          onPick: pick,
          onImport: importProject,
          onOpenBoneRigExample: () => _openBoneRigExample(context, ref),
          maxCanvasSize: maxCanvasSize,
          lastSize: lastSize,
        ),
      );
    }

    final allProjects = projects.valueOrNull ?? const <Project>[];
    final cloudCount = allProjects.where((project) => project.isCloudSynced).length;

    final shell = DropTargetOverlay(
      onFilesDropped: (results) => _handleDroppedFiles(context, ref, results),
      acceptedTypes: const [
        DroppedFileType.image,
        DroppedFileType.aseprite,
        DroppedFileType.project,
      ],
      child: AnimatedBackground(
        child: HomeShell(
          claimable: claimableQuests,
          projectCount: projects.valueOrNull?.length,
          fillNew: projects.valueOrNull?.isEmpty ?? false,
          library: HomeLibraryRows(cloud: cloudCount, local: allProjects.length - cloudCount),
          onNew: newProject,
          onTheme: () => ThemeSelectorBottomSheet.show(context),
          onEffectStore: () => EffectStoreScreen.show(context),
          onPro: subscription.isPro ? null : () => _showSubscriptionScreen(context),
          onOpenBoneRigExample: () => _openBoneRigExample(context, ref),
          account: (layout) => ProjectsAccountMenu(
            onPlans: () => _showSubscriptionScreen(context),
            onFeedback: () => _navigateToFeedback(context, ref),
            onAbout: showAbout,
            onEffectStore: layout == PvHomeLayout.rail ? null : () => EffectStoreScreen.show(context),
            onWhatsNew: layout == PvHomeLayout.rail
                ? null
                : () => WhatsNewButton.showSheet(
                      context,
                      onOpenBoneRigExample: () => _openBoneRigExample(context, ref),
                    ),
          ),
          tabBuilder: (tab, layout) => switch (tab) {
            HomeTab.studio => studio(layout),
            HomeTab.community => HomeCommunity(
                layout: layout,
                campaigns: layout == PvHomeLayout.rail
                    ? const _FeaturedSection(height: 220, hPad: PvSpace.huge)
                    : const _FeaturedSection(height: 180, hPad: PvSpace.md, showArrows: false),
                onOpen: (project, {required siblings, required heroTag, required featured}) {
                  if (featured) unawaited(ref.read(projectAPIRepoProvider).recordFeaturedClick(project.id));
                  _openCommunityProject(context, ref, project, subscription, siblings: siblings, heroTag: heroTag);
                },
              ),
            HomeTab.quests => HomeQuests(layout: layout, onEffectStore: () => EffectStoreScreen.show(context)),
            HomeTab.allProjects => studio(layout, libraryOnly: true),
          },
        ),
      ),
    );

    if (!kDebugMode) return shell;

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyS, meta: true, shift: true): () =>
            ScreenshotStudioScreen.open(context),
        const SingleActivator(LogicalKeyboardKey.keyS, control: true, shift: true): () =>
            ScreenshotStudioScreen.open(context),
      },
      child: Focus(autofocus: false, child: shell),
    );
  }
}
