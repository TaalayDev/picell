import 'package:flutter/material.dart';

import '../../../data/models/project_model.dart';
import '../../../data/models/rig/rig.dart';
import '../../../data/models/subscription_model.dart';
import '../../../pixel/effects/effects.dart';
import '../../../pixel/pixel_canvas_state.dart';
import '../../../pixel/rig/rig_example.dart';
import '../../../pixel/tools.dart';
import '../../../ui/screens/pixel_canvas_screen.dart';
import '../../../ui/screens/rig_editor/rig_editor_screen.dart';
import '../../../ui/screens/tileset_generator/tileset_generator_screen.dart';
import '../../../ui/widgets/dialogs/save_image_window.dart';
import '../../../ui/widgets/effects/effects_panel.dart';
import '../models/studio_models.dart';
import 'template_loader.dart';

/// Builds a live, self-contained Flutter widget representing the real Picell
/// app screen for each of the 7 promotional store scenes.
class StudioSceneRecipes {
  static Future<Widget> buildSceneWidget({
    required StudioSceneId scene,
    required StudioPreset preset,
    Project? userProject,
  }) async {
    return switch (scene) {
      StudioSceneId.drawing => _buildDrawingScene(userProject),
      StudioSceneId.rig => _buildRigScene(),
      StudioSceneId.effects => _buildEffectsScene(preset, userProject),
      StudioSceneId.animation => _buildAnimationScene(userProject),
      StudioSceneId.filters => _buildFiltersScene(preset, userProject),
      StudioSceneId.materials => _buildMaterialsScene(),
      StudioSceneId.export => _buildExportScene(preset, userProject),
    };
  }

  static Future<Widget> _buildDrawingScene(Project? userProject) async {
    final project = userProject ??
        (await StudioTemplateLoader.load('floating_watchtower_64') ??
                await StudioTemplateLoader.load('midnight_ramen_shop') ??
                await StudioTemplateLoader.load('dragon_boss'))!
            .toProject(id: -9001, title: 'Floating Watchtower');
    return PixelCanvasScreen(project: project);
  }

  static Future<Widget> _buildRigScene() async {
    final tpl = await StudioTemplateLoader.load('simple_hero_32x32') ??
        await StudioTemplateLoader.load('paladin_knight');
    final project = tpl!.toProject(id: -9002, title: 'Hero Rig');
    final restLayers = project.frames.first.layers;
    final rig = buildBoneRigExample(
      base: const Rig(
        id: 'debug_rig',
        name: 'Hero Rig',
        stateId: 1,
        restFrameIndex: 0,
      ),
      restLayers: restLayers,
      width: project.width,
      height: project.height,
    );
    return RigEditorScreen(
      rig: rig,
      restLayers: restLayers,
      width: project.width,
      height: project.height,
      title: 'Hero Rig',
    );
  }

  static Future<Widget> _buildEffectsScene(StudioPreset preset, Project? userProject) async {
    final effects = [
      EffectsManager.createEffect(EffectType.glow),
      EffectsManager.createEffect(EffectType.fire),
      EffectsManager.createEffect(EffectType.sparkle),
    ];
    final Project project;
    if (userProject != null && userProject.frames.isNotEmpty) {
      project = userProject;
    } else {
      final tpl = await StudioTemplateLoader.load('magical_campfire') ??
          await StudioTemplateLoader.load('phoenix_bird');
      project = tpl!.toProject(
        id: -9003,
        title: 'Magical Campfire',
        effects: effects,
      );
    }
    final baseLayer = project.frames.first.layers.last;
    final previewLayer = baseLayer.effects.isEmpty ? baseLayer.copyWith(effects: effects) : baseLayer;

    return _CanvasWithSideOrBottomOverlay(
      project: project,
      isLandscape: preset.isLandscape,
      overlay: EffectsPanel(
        layer: previewLayer,
        width: project.width,
        height: project.height,
        isDialog: true,
        onLayerUpdated: (_) {},
      ),
    );
  }

  static Future<Widget> _buildAnimationScene(Project? userProject) async {
    final project = (userProject != null && userProject.frames.length > 1)
        ? userProject
        : (await StudioTemplateLoader.load('trail_scout_walk_cycle_8_frames') ??
                await StudioTemplateLoader.load('woodland_fox'))!
            .toProject(id: -9004, title: 'Trail Scout');
    return PixelCanvasScreen(project: project);
  }

  static Future<Widget> _buildFiltersScene(StudioPreset preset, Project? userProject) async {
    final effects = [
      EffectsManager.createEffect(EffectType.dithering),
      EffectsManager.createEffect(EffectType.outline),
      EffectsManager.createEffect(EffectType.paletteReduction),
    ];
    final Project project;
    if (userProject != null && userProject.frames.isNotEmpty) {
      project = userProject;
    } else {
      final tpl = await StudioTemplateLoader.load('midnight_ramen_shop') ??
          await StudioTemplateLoader.load('dragon_boss');
      project = tpl!.toProject(
        id: -9005,
        title: 'Midnight Ramen',
        effects: effects,
      );
    }
    final baseLayer = project.frames.first.layers.last;
    final previewLayer = baseLayer.effects.isEmpty ? baseLayer.copyWith(effects: effects) : baseLayer;

    return _CanvasWithSideOrBottomOverlay(
      project: project,
      isLandscape: preset.isLandscape,
      overlay: EffectsPanel(
        layer: previewLayer,
        width: project.width,
        height: project.height,
        isDialog: true,
        onLayerUpdated: (_) {},
      ),
    );
  }

  static Future<Widget> _buildMaterialsScene() async {
    return const TilesetGeneratorScreen(
      projectName: 'Stone & Wood Materials',
    );
  }

  static Future<Widget> _buildExportScene(StudioPreset preset, Project? userProject) async {
    final project = userProject ??
        (await StudioTemplateLoader.load('dragon_boss') ??
                await StudioTemplateLoader.load('paladin_knight'))!
            .toProject(id: -9007, title: 'Dragon Boss');
    final canvasState = PixelCanvasState(
      width: project.width,
      height: project.height,
      frames: project.frames,
      animationStates: project.states,
      currentLayerIndex: 0,
      currentFrameIndex: 0,
      currentAnimationStateIndex: 0,
      currentColor: const Color(0xFFC6F135),
      currentTool: PixelTool.pencil,
      mirrorAxis: MirrorAxis.vertical,
    );
    const sub = UserSubscription.free();
    final exportWidget = preset.isLandscape
        ? SaveImageDesktop(
            state: canvasState,
            subscription: sub,
            onSave: (_) {},
          )
        : SaveImageBottomSheet(
            state: canvasState,
            subscription: sub,
            onSave: (_) {},
          );

    return Stack(
      fit: StackFit.expand,
      children: [
        PixelCanvasScreen(project: project),
        ColoredBox(
          color: const Color(0x88000000),
          child: Align(
            alignment: preset.isLandscape ? Alignment.center : Alignment.bottomCenter,
            child: Material(
              borderRadius: preset.isLandscape
                  ? BorderRadius.circular(18)
                  : const BorderRadius.vertical(top: Radius.circular(20)),
              clipBehavior: Clip.antiAlias,
              elevation: 16,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: preset.isLandscape ? 760 : double.infinity,
                  maxHeight: preset.isLandscape ? 580 : 540,
                ),
                child: exportWidget,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _CanvasWithSideOrBottomOverlay extends StatelessWidget {
  const _CanvasWithSideOrBottomOverlay({
    required this.project,
    required this.isLandscape,
    required this.overlay,
  });

  final Project project;
  final bool isLandscape;
  final Widget overlay;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        PixelCanvasScreen(project: project),
        Align(
          alignment: isLandscape ? Alignment.centerRight : Alignment.bottomCenter,
          child: Padding(
            padding: isLandscape ? const EdgeInsets.all(16) : EdgeInsets.zero,
            child: Material(
              borderRadius: isLandscape
                  ? BorderRadius.circular(16)
                  : const BorderRadius.vertical(top: Radius.circular(20)),
              clipBehavior: Clip.antiAlias,
              elevation: 14,
              child: SizedBox(
                width: isLandscape ? 340 : double.infinity,
                height: isLandscape ? 540 : 410,
                child: overlay,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
