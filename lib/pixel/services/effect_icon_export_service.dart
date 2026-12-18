import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:image/image.dart' as img;

import '../effects/effect_animation_renderer.dart';
import '../effects/effects.dart';
import '../pixel_utils.dart';

class EffectIconAsset {
  const EffectIconAsset({
    required this.fileName,
    required this.bytes,
    required this.isAnimated,
  });

  final String fileName;
  final Uint8List bytes;
  final bool isAnimated;
}

class EffectIconArchiveResult {
  const EffectIconArchiveResult({
    required this.bytes,
    required this.exportedCount,
    required this.failures,
  });

  final Uint8List bytes;
  final int exportedCount;
  final Map<EffectType, String> failures;
}

/// Builds the image assets used by the effect picker.
///
/// Modifiers and overlays receive the same pixel-art smiley source. Generators
/// receive a transparent layer because they are responsible for every output
/// pixel themselves. Animated effects are exported as GIF; all others use JPG.
class EffectIconExportService {
  const EffectIconExportService();

  static const int canvasSize = 64;
  static const int defaultOutputSize = 256;
  static const int animationFrameCount = 12;
  static const int animationFps = 12;

  Uint32List sourcePixelsFor(Effect effect) {
    final descriptor = EffectCatalog.forType(effect.type);
    return descriptor.role == EffectRole.generator ? Uint32List(canvasSize * canvasSize) : buildSmileyPixels();
  }

  Future<Uint32List> renderPreview(
    Effect effect, {
    double progress = 0.35,
  }) async {
    final descriptor = EffectCatalog.forType(effect.type);
    final isAnimated = descriptor.isAnimated ||
        descriptor.workspace == EffectWorkspace.animation;
    final source = sourcePixelsFor(effect);
    if (!isAnimated) {
      return effect.apply(source, canvasSize, canvasSize);
    }

    return EffectAnimationRenderer.renderFrame(
      pixels: source,
      width: canvasSize,
      height: canvasSize,
      effects: [effect],
      animatedEffectIndex: 0,
      progress: progress,
    );
  }

  Future<List<Uint32List>> renderPreviewFrames(
    Effect effect, {
    int frameCount = animationFrameCount,
  }) async {
    final descriptor = EffectCatalog.forType(effect.type);
    final isAnimated = descriptor.isAnimated ||
        descriptor.workspace == EffectWorkspace.animation;
    final source = sourcePixelsFor(effect);
    if (!isAnimated) {
      final singleFrame = await effect.apply(source, canvasSize, canvasSize);
      return [singleFrame];
    }

    return Future.wait(
      List.generate(frameCount, (frame) {
        final progress = frame / frameCount;
        return EffectAnimationRenderer.renderFrame(
          pixels: Uint32List.fromList(source),
          width: canvasSize,
          height: canvasSize,
          effects: [effect],
          animatedEffectIndex: 0,
          progress: progress,
        );
      }),
    );
  }

  Future<EffectIconAsset> buildAsset(
    Effect effect, {
    int outputSize = defaultOutputSize,
  }) async {
    final descriptor = EffectCatalog.forType(effect.type);
    if (descriptor.isAnimated) {
      return _buildGif(effect, outputSize: outputSize);
    }
    return _buildJpg(effect, outputSize: outputSize);
  }

  Future<EffectIconArchiveResult> buildArchive(
    Iterable<Effect> effects, {
    int outputSize = defaultOutputSize,
    void Function(int completed, int total)? onProgress,
  }) async {
    final requested = effects.toList(growable: false);
    final archive = Archive();
    final failures = <EffectType, String>{};
    var exportedCount = 0;

    for (var index = 0; index < requested.length; index++) {
      final effect = requested[index];
      try {
        final asset = await buildAsset(effect, outputSize: outputSize);
        final workspace = EffectCatalog.forType(effect.type).workspace.name;
        archive.addFile(
          ArchiveFile.bytes('$workspace/${asset.fileName}', asset.bytes),
        );
        exportedCount++;
      } catch (error) {
        failures[effect.type] = error.toString();
      }
      onProgress?.call(index + 1, requested.length);
    }

    if (failures.isNotEmpty) {
      final report = failures.entries.map((entry) => '${entry.key.name}: ${entry.value}').join('\n');
      archive.addFile(
        ArchiveFile.string('export-errors.txt', report),
      );
    }

    final manifest = <String, Object>{
      'canvasSize': canvasSize,
      'outputSize': outputSize,
      'animationFrames': animationFrameCount,
      'animationFps': animationFps,
      'exported': exportedCount,
      'failed': failures.length,
    };
    archive.addFile(
      ArchiveFile.string(
        'manifest.json',
        const JsonEncoder.withIndent('  ').convert(manifest),
      ),
    );

    return EffectIconArchiveResult(
      bytes: ZipEncoder().encodeBytes(archive),
      exportedCount: exportedCount,
      failures: Map.unmodifiable(failures),
    );
  }

  Future<EffectIconAsset> _buildJpg(
    Effect effect, {
    required int outputSize,
  }) async {
    final pixels = await renderPreview(effect);
    var image = PixelUtils.imageFromAarrggbb(
      pixels,
      canvasSize,
      canvasSize,
    );
    image = PixelUtils.compositeOnMatte(image);
    if (outputSize != canvasSize) {
      image = img.copyResize(
        image,
        width: outputSize,
        height: outputSize,
        interpolation: img.Interpolation.nearest,
      );
    }
    return EffectIconAsset(
      fileName: '${effect.type.name}.jpg',
      bytes: Uint8List.fromList(img.encodeJpg(image, quality: 92)),
      isAnimated: false,
    );
  }

  Future<EffectIconAsset> _buildGif(
    Effect effect, {
    required int outputSize,
  }) async {
    final source = sourcePixelsFor(effect);
    final encoder = img.GifEncoder(
      delay: (100 / animationFps).round(),
      repeat: 0,
    );

    for (var frame = 0; frame < animationFrameCount; frame++) {
      final progress = frame / animationFrameCount;
      final pixels = await EffectAnimationRenderer.renderFrame(
        pixels: source,
        width: canvasSize,
        height: canvasSize,
        effects: [effect],
        animatedEffectIndex: 0,
        progress: progress,
      );
      var image = PixelUtils.imageFromAarrggbb(
        pixels,
        canvasSize,
        canvasSize,
        hardAlphaForGif: true,
      );
      if (outputSize != canvasSize) {
        image = img.copyResize(
          image,
          width: outputSize,
          height: outputSize,
          interpolation: img.Interpolation.nearest,
        );
      }
      encoder.addFrame(image);
    }

    return EffectIconAsset(
      fileName: '${effect.type.name}.gif',
      bytes: encoder.finish()!,
      isAnimated: true,
    );
  }

  static Uint32List buildSmileyPixels() {
    final pixels = Uint32List(canvasSize * canvasSize);
    const yellow = 0xFFFFCF36;
    const ink = 0xFF30231C;
    const center = (canvasSize - 1) / 2;

    for (var y = 0; y < canvasSize; y++) {
      for (var x = 0; x < canvasSize; x++) {
        final dx = x - center;
        final dy = y - center;
        if (dx * dx + dy * dy <= 26 * 26) pixels[y * canvasSize + x] = yellow;
      }
    }

    void mark(int x, int y, int width, int height) {
      for (var row = y; row < y + height; row++) {
        final start = row * canvasSize + x;
        pixels.fillRange(start, start + width, ink);
      }
    }

    // Bold, symmetric features stay legible in small picker thumbnails.
    for (final x in [21, 38]) {
      mark(x, 21, 5, 8);
    }
    mark(18, 35, 4, 5);
    mark(42, 35, 4, 5);
    mark(21, 39, 5, 4);
    mark(38, 39, 5, 4);
    mark(25, 42, 14, 4);
    return pixels;
  }
}
