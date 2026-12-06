import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../models/studio_models.dart';

class LoadedStudioCopy {
  const LoadedStudioCopy({
    required this.scenes,
    required this.featureWords,
  });

  final Map<StudioLanguage, Map<StudioSceneId, ShotCopy>> scenes;
  final Map<StudioLanguage, List<String>> featureWords;
}

/// Loads all 12 locale copy files directly from `studio/copy/<lang>.json`.
class StudioCopyLoader {
  static LoadedStudioCopy? _cache;

  static Future<LoadedStudioCopy> load() async {
    if (_cache != null) return _cache!;
    final scenes = <StudioLanguage, Map<StudioSceneId, ShotCopy>>{};
    final feature = <StudioLanguage, List<String>>{};

    for (final lang in StudioLanguage.values) {
      try {
        final raw = await rootBundle.loadString('studio/copy/${lang.code}.json');
        final decoded = jsonDecode(raw) as Map<String, dynamic>;
        final rawScenes = (decoded['scenes'] as Map<String, dynamic>?) ?? const {};
        scenes[lang] = {
          for (final scene in StudioSceneId.values)
            scene: rawScenes[scene.id] is Map<String, dynamic>
                ? ShotCopy.fromJson(rawScenes[scene.id] as Map<String, dynamic>)
                : _fallbackCopy(scene),
        };
        final rawFeature = decoded['feature'];
        if (rawFeature is List && rawFeature.length >= 3) {
          feature[lang] = [
            rawFeature[0].toString(),
            rawFeature[1].toString(),
            rawFeature[2].toString(),
          ];
        } else {
          feature[lang] = const ['Create,', 'Animate', 'Pro effects & filters'];
        }
      } catch (_) {
        scenes[lang] = {
          for (final scene in StudioSceneId.values) scene: _fallbackCopy(scene),
        };
        feature[lang] = const ['Create,', 'Animate', 'Pro effects & filters'];
      }
    }

    _cache = LoadedStudioCopy(scenes: scenes, featureWords: feature);
    return _cache!;
  }

  static ShotCopy _fallbackCopy(StudioSceneId scene) => switch (scene) {
        StudioSceneId.drawing => const ShotCopy(
            headline: 'Pixel art,\nmade easy.',
            subtitle: 'Pencil, shapes, selections, layers and custom palettes.',
          ),
        StudioSceneId.rig => const ShotCopy(
            headline: 'Rig it.\nAnimate it.',
            subtitle: 'Add bones, pose with IK and apply walk, run or jump.',
          ),
        StudioSceneId.effects => const ShotCopy(
            headline: '190+ effects.\nOne tap.',
            subtitle: 'Glow, fire, rain, lightning and more — animated live.',
          ),
        StudioSceneId.animation => const ShotCopy(
            headline: 'Bring sprites\nto life.',
            subtitle: '80+ ready-made animations plus a frame-by-frame timeline.',
          ),
        StudioSceneId.filters => const ShotCopy(
            headline: 'Pro filters\nfor pixel art.',
            subtitle: '60+ filters: dithering, CRT, outlines and cel shading.',
          ),
        StudioSceneId.materials => const ShotCopy(
            headline: 'Real textures,\nmade of pixels.',
            subtitle: 'Turn flat sprites into wood, metal, stone, ice and crystal.',
          ),
        StudioSceneId.export => const ShotCopy(
            headline: 'Ready for\nyour game.',
            subtitle: 'Export PNG, animated GIF and sprite sheets.',
          ),
      };
}
