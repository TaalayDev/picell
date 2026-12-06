import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../models/studio_models.dart';
import '../render/studio_renderer.dart';

class ExportCancelToken {
  bool _cancelled = false;
  bool get isCancelled => _cancelled;
  void cancel() => _cancelled = true;
}

typedef ExportProgressCallback = void Function(int done, int total, String label);

/// Encodes PNGs as opaque 8-bit RGB (no alpha channel, required by App Store
/// Connect) in a background isolate and packages ZIP bundles with manifest.json.
class StudioExporter {
  StudioExporter(this.renderer);

  final StudioRenderer renderer;

  /// Converts an RGBA PNG buffer to an opaque 8-bit RGB PNG in a background isolate.
  static Future<Uint8List> toOpaqueRgbPng(Uint8List sourcePng) {
    return Isolate.run(() {
      final decoded = img.decodePng(sourcePng);
      if (decoded == null) return sourcePng;
      final rgb = img.Image(width: decoded.width, height: decoded.height, numChannels: 3);
      for (var y = 0; y < decoded.height; y++) {
        for (var x = 0; x < decoded.width; x++) {
          final p = decoded.getPixel(x, y);
          rgb.setPixelRgb(x, y, p.r.toInt(), p.g.toInt(), p.b.toInt());
        }
      }
      return Uint8List.fromList(img.encodePng(rgb));
    });
  }

  Future<String?> exportSinglePng({
    required ShotSpec spec,
    required VariantId variantId,
    ExportProgressCallback? onProgress,
    ExportCancelToken? cancelToken,
  }) async {
    onProgress?.call(0, 1, 'Rendering ${spec.scene.label} (${spec.preset.width}×${spec.preset.height})…');
    final rendered = await renderer.renderShot(spec, fullSize: true);
    if (cancelToken?.isCancelled == true) return null;
    onProgress?.call(0, 1, 'Encoding opaque RGB PNG…');
    final rgbPng = await toOpaqueRgbPng(rendered.pngBytes);
    if (cancelToken?.isCancelled == true) return null;
    onProgress?.call(1, 1, 'Saving PNG…');

    final filename = '${variantId.id}-${spec.preset.filenameFor(spec.locale, spec.scene)}';
    return _saveOutputFile(rgbPng, filename);
  }

  Future<String?> exportZip({
    required List<StudioLanguage> locales,
    required StudioPreset preset,
    required StudioVariant variant,
    required VariantId variantId,
    ExportProgressCallback? onProgress,
    ExportCancelToken? cancelToken,
  }) async {
    final archive = Archive();
    final total = locales.length * StudioSceneId.values.length;
    var done = 0;
    final sources = <String, Map<String, String>>{};

    for (final lang in locales) {
      sources[lang.code] = {};
      for (final scene in StudioSceneId.values) {
        if (cancelToken?.isCancelled == true) return null;
        onProgress?.call(done, total, 'Rendering ${scene.label} · ${lang.label}…');
        final spec = buildShotSpec(variant, scene, lang, preset);
        final rendered = await renderer.renderShot(spec, fullSize: true);
        if (cancelToken?.isCancelled == true) return null;
        final rgbPng = await toOpaqueRgbPng(rendered.pngBytes);
        final path = '${lang.storeLocale}/${preset.filenameFor(lang, scene)}';
        archive.addFile(ArchiveFile(path, rgbPng.length, rgbPng));
        sources[lang.code]![scene.id] = rendered.source.name;
        done++;
        onProgress?.call(done, total, 'Packed $path');
      }
    }

    final manifest = jsonEncode({
      'app': 'Picell',
      'variant': variantId.id,
      'format': preset.id,
      'width': preset.width,
      'height': preset.height,
      'theme': variant.theme.id,
      'locales': locales.map((e) => e.code).toList(),
      'sources': sources,
      'note': 'Opaque 8-bit RGB PNGs exported by Picell Debug Screenshot Studio.',
    });
    final manifestBytes = utf8.encode(manifest);
    archive.addFile(ArchiveFile('manifest.json', manifestBytes.length, manifestBytes));

    final zipBytes = Uint8List.fromList(ZipEncoder().encode(archive));
    final scopeLabel = locales.length == 1 ? locales.first.code : 'all-${locales.length}locales';
    final zipName = 'picell-screenshots-${variantId.id}-${preset.id}-$scopeLabel.zip';
    return _saveOutputFile(zipBytes, zipName);
  }

  Future<String?> exportAbcZip({
    required StudioLanguage locale,
    required StudioPreset preset,
    required Map<VariantId, StudioVariant> variants,
    ExportProgressCallback? onProgress,
    ExportCancelToken? cancelToken,
  }) async {
    final archive = Archive();
    final total = VariantId.values.length * StudioSceneId.values.length;
    var done = 0;

    for (final variantId in VariantId.values) {
      final variant = variants[variantId]!;
      for (final scene in StudioSceneId.values) {
        if (cancelToken?.isCancelled == true) return null;
        onProgress?.call(done, total, 'Variant ${variantId.id} · ${scene.label}…');
        final spec = buildShotSpec(variant, scene, locale, preset);
        final rendered = await renderer.renderShot(spec, fullSize: true);
        if (cancelToken?.isCancelled == true) return null;
        final rgbPng = await toOpaqueRgbPng(rendered.pngBytes);
        final path = '${variantId.id}/${locale.storeLocale}/${preset.filenameFor(locale, scene)}';
        archive.addFile(ArchiveFile(path, rgbPng.length, rgbPng));
        done++;
        onProgress?.call(done, total, 'Packed $path');
      }
    }

    final zipBytes = Uint8List.fromList(ZipEncoder().encode(archive));
    final zipName = 'picell-screenshots-ABC-${preset.id}-${locale.code}.zip';
    return _saveOutputFile(zipBytes, zipName);
  }

  Future<String?> exportFeatureGraphic({
    required bool isAppStore,
    required StudioLanguage locale,
    required StudioPreset screenPreset,
    required List<String> words,
    required List<StudioSceneId> slots,
    ExportProgressCallback? onProgress,
  }) async {
    final dims = isAppStore ? '5244x2950' : '1024x500';
    onProgress?.call(0, 1, 'Rendering feature graphic ($dims)…');
    final raw = await renderer.renderFeatureGraphic(
      isAppStore: isAppStore,
      locale: locale,
      screenPreset: screenPreset,
      words: words,
      slots: slots,
      fullSize: true,
    );
    final rgb = await toOpaqueRgbPng(raw);
    onProgress?.call(1, 1, 'Saving feature graphic…');
    final name = isAppStore
        ? 'picell-appstore-header-search-${locale.code}-5244x2950.png'
        : 'picell-play-store-feature-${locale.code}-1024x500.png';
    return _saveOutputFile(rgb, name);
  }

  Future<String?> _saveOutputFile(Uint8List bytes, String filename) async {
    final isDesktop = !kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.macOS ||
            defaultTargetPlatform == TargetPlatform.windows ||
            defaultTargetPlatform == TargetPlatform.linux);

    if (isDesktop) {
      final path = await FilePicker.platform.saveFile(
        dialogTitle: 'Save $filename',
        fileName: filename,
      );
      if (path == null) return null;
      await File(path).writeAsBytes(bytes, flush: true);
      return path;
    }

    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/$filename');
    await file.writeAsBytes(bytes, flush: true);
    await Share.shareXFiles([XFile(file.path)], text: filename);
    return file.path;
  }
}
