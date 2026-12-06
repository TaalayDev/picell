import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/studio_models.dart';

/// Persists Studio variants (A/B/C), feature graphic slots, and captured/imported
/// screen PNGs in a debug-only folder without touching user Picell projects.
class StudioStorage {
  static const _kVariantsKey = 'debug_studio_variants_v1';
  static const _kFeatureSlotsKey = 'debug_studio_feature_slots_v1';
  static const _kScreenSourcesKey = 'debug_studio_screen_sources_v1';

  Future<Directory> _screensDir() async {
    final base = await getApplicationSupportDirectory();
    final dir = Directory('${base.path}/debug_screenshot_studio/screens');
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  String _screenKey(StudioSceneId scene, StudioLanguage locale, StudioPreset preset) =>
      '${locale.code}_${scene.id}_${preset.id}';

  Future<File> _screenFile(StudioSceneId scene, StudioLanguage locale, StudioPreset preset) async {
    final dir = await _screensDir();
    return File('${dir.path}/${_screenKey(scene, locale, preset)}.png');
  }

  Future<void> saveScreenBytes(
    Uint8List pngBytes, {
    required StudioSceneId scene,
    required StudioLanguage locale,
    required StudioPreset preset,
    required bool isAutoCaptured,
  }) async {
    final file = await _screenFile(scene, locale, preset);
    await file.writeAsBytes(pngBytes, flush: true);

    final prefs = await SharedPreferences.getInstance();
    final map = _readSourcesMap(prefs);
    map[_screenKey(scene, locale, preset)] = isAutoCaptured ? 'auto' : 'imported';
    await prefs.setString(_kScreenSourcesKey, jsonEncode(map));
  }

  Future<void> removeScreen({
    required StudioSceneId scene,
    required StudioLanguage locale,
    required StudioPreset preset,
  }) async {
    final file = await _screenFile(scene, locale, preset);
    if (await file.exists()) {
      await file.delete();
    }
    final prefs = await SharedPreferences.getInstance();
    final map = _readSourcesMap(prefs);
    map.remove(_screenKey(scene, locale, preset));
    await prefs.setString(_kScreenSourcesKey, jsonEncode(map));
  }

  /// Resolves screen bytes with fallback: own locale -> English -> null (sample).
  Future<(Uint8List?, ScreenSource)> loadScreenBytes({
    required StudioSceneId scene,
    required StudioLanguage locale,
    required StudioPreset preset,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final sources = _readSourcesMap(prefs);

    final ownFile = await _screenFile(scene, locale, preset);
    if (await ownFile.exists()) {
      final bytes = await ownFile.readAsBytes();
      final kind = sources[_screenKey(scene, locale, preset)] == 'auto'
          ? ScreenSource.autoCaptured
          : ScreenSource.imported;
      return (bytes, kind);
    }

    if (locale != StudioLanguage.en) {
      final enFile = await _screenFile(scene, StudioLanguage.en, preset);
      if (await enFile.exists()) {
        final bytes = await enFile.readAsBytes();
        return (bytes, ScreenSource.english);
      }
    }

    return (null, ScreenSource.sample);
  }

  Future<ScreenSource> sourceFor({
    required StudioSceneId scene,
    required StudioLanguage locale,
    required StudioPreset preset,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final sources = _readSourcesMap(prefs);
    final ownFile = await _screenFile(scene, locale, preset);
    if (await ownFile.exists()) {
      return sources[_screenKey(scene, locale, preset)] == 'auto'
          ? ScreenSource.autoCaptured
          : ScreenSource.imported;
    }
    if (locale != StudioLanguage.en) {
      final enFile = await _screenFile(scene, StudioLanguage.en, preset);
      if (await enFile.exists()) {
        return ScreenSource.english;
      }
    }
    return ScreenSource.sample;
  }

  Future<void> saveVariants(Map<VariantId, StudioVariant> variants) async {
    final prefs = await SharedPreferences.getInstance();
    final payload = {for (final e in variants.entries) e.key.id: e.value.toJson()};
    await prefs.setString(_kVariantsKey, jsonEncode(payload));
  }

  Future<Map<VariantId, StudioVariant>> loadVariants(
    Map<StudioLanguage, Map<StudioSceneId, ShotCopy>> defaultCopy,
  ) async {
    final defaults = buildDefaultVariants(defaultCopy);
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kVariantsKey);
    if (raw == null || raw.isEmpty) return defaults;

    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final result = <VariantId, StudioVariant>{};
      for (final variantId in VariantId.values) {
        final fallback = defaults[variantId]!;
        final saved = decoded[variantId.id];
        if (saved is! Map<String, dynamic>) {
          result[variantId] = fallback;
          continue;
        }
        final theme = StudioTheme.fromId(saved['theme'] as String?);
        final panorama = saved['panorama'] == true;
        final rawStyles = (saved['styles'] as Map<String, dynamic>?) ?? const {};
        final styles = {
          for (final scene in StudioSceneId.values)
            scene: rawStyles[scene.id] is Map<String, dynamic>
                ? ShotStyle.fromJson(rawStyles[scene.id] as Map<String, dynamic>, fallback.styles[scene]!)
                : fallback.styles[scene]!,
        };
        final rawCopy = (saved['copy'] as Map<String, dynamic>?) ?? const {};
        final copy = <StudioLanguage, Map<StudioSceneId, ShotCopy>>{};
        for (final lang in StudioLanguage.values) {
          final langMap = (rawCopy[lang.code] as Map<String, dynamic>?) ?? const {};
          copy[lang] = {
            for (final scene in StudioSceneId.values)
              scene: langMap[scene.id] is Map<String, dynamic>
                  ? ShotCopy.fromJson(langMap[scene.id] as Map<String, dynamic>)
                  : fallback.copy[lang]![scene]!,
          };
        }
        result[variantId] = StudioVariant(
          theme: theme,
          copy: copy,
          styles: styles,
          panorama: panorama,
        );
      }
      return result;
    } catch (_) {
      return defaults;
    }
  }

  Future<List<StudioSceneId>> loadFeatureSlots() async {
    const defaults = [StudioSceneId.drawing, StudioSceneId.effects, StudioSceneId.rig];
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_kFeatureSlotsKey);
    if (raw == null || raw.length != 3) return defaults;
    final parsed = raw.map(StudioSceneId.tryFromId).toList();
    if (parsed.any((e) => e == null)) return defaults;
    return parsed.cast<StudioSceneId>();
  }

  Future<void> saveFeatureSlots(List<StudioSceneId> slots) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_kFeatureSlotsKey, slots.map((e) => e.id).toList());
  }

  Map<String, String> _readSourcesMap(SharedPreferences prefs) {
    final raw = prefs.getString(_kScreenSourcesKey);
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return {for (final e in decoded.entries) e.key: e.value.toString()};
    } catch (_) {
      return {};
    }
  }
}
