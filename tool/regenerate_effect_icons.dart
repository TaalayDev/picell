// Run with flutter test --no-pub tool/regenerate_effect_icons.dart
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:picell/pixel/effects/effects.dart';
import 'package:picell/pixel/services/effect_icon_export_service.dart';
import 'package:picell/pixel/services/effect_preview_cache.dart';

void main() {
  test('render and verify every default effect preview and export', () async {
    final output = Directory('build/effect-icons')..createSync(recursive: true);
    final scratch = output.createTempSync('render-');
    final cache = EffectPreviewCache.instance..setCustomCacheDirectory(scratch);
    const exporter = EffectIconExportService();
    const size = EffectIconExportService.canvasSize;
    const frames = EffectIconExportService.animationFrameCount;
    final previews = Archive();
    var animations = 0;
    var generators = 0;
    for (final type in EffectType.values) {
      final effect = EffectsManager.createEffect(type);
      final descriptor = EffectCatalog.forType(type);
      final name = EffectPreviewCache.getFileNameBase(effect);
      if (descriptor.role == EffectRole.generator) generators++;
      final png = await cache.getFirstFrameImage(effect);
      final image = img.decodePng(png)!;
      expect([image.width, image.height], [size, size], reason: type.name);
      previews.addFile(ArchiveFile.bytes('${name}_frame.png', png));
      if (descriptor.isAnimated || descriptor.workspace == EffectWorkspace.animation) {
        final gif = await cache.getAnimatedImage(effect);
        final animation = img.decodeGif(gif)!;
        expect([animation.width, animation.height, animation.numFrames], [size, size, frames], reason: type.name);
        previews.addFile(ArchiveFile.bytes('${name}_anim.gif', gif));
        animations++;
      }
    }
    expect(previews.length, EffectType.values.length + animations);
    File('${output.path}/effect-previews-64px.zip').writeAsBytesSync(ZipEncoder().encodeBytes(previews));
    print('Verified ${EffectType.values.length} first frames, $animations animations, $generators generators');
    print('Cache directory: ${scratch.path}');
    final result = await exporter.buildArchive(EffectType.values.map(EffectsManager.createEffect));
    expect(result.failures, isEmpty);
    expect(result.exportedCount, EffectType.values.length);
    final files = ZipDecoder().decodeBytes(result.bytes, verify: true);
    const side = EffectIconExportService.defaultOutputSize;
    expect(files.length, EffectType.values.length + 1);
    for (final entry in files) {
      if (entry.name == 'manifest.json') continue;
      final animated = entry.name.endsWith('.gif');
      final image = animated ? img.decodeGif(entry.content)! : img.decodeJpg(entry.content)!;
      expect([image.width, image.height, image.numFrames], [side, side, animated ? frames : 1], reason: entry.name);
    }
    File('${output.path}/effect-icons-${side}px.zip').writeAsBytesSync(result.bytes);
  }, timeout: const Timeout(Duration(minutes: 5)));
}
