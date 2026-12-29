import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;
import 'package:share_plus/share_plus.dart';
import 'package:uuid/uuid.dart';

import '../../core.dart';
import '../../core/services/error_report_service.dart';
import '../../core/services/drop_handler_service.dart';
import '../../data.dart';
import '../../gifencoder/gifencoder.dart' as gifencoder;

const _kGifFps = 10;

/// Composites all animation frames and encodes the GIF (LZW compression is
/// CPU-heavy). Top-level so it can run in a background isolate via [compute].
Uint8List _encodeGifAnimation(
  ({
    int width,
    int height,
    int outputWidth,
    int outputHeight,
    bool wantTransparent,
    List<List<Layer>> frameLayers,
    int fps,
  }) args,
) {
  final needsResize =
      args.outputWidth != args.width || args.outputHeight != args.height;
  final gb = gifencoder.GifBuffer(args.outputWidth, args.outputHeight);

  for (final layers in args.frameLayers) {
    var pixelsAARRGGBB = PixelUtils.mergeLayersPixels(
      width: args.width,
      height: args.height,
      layers: layers,
    );

    Uint32List framePixels;
    if (args.wantTransparent) {
      // Snap alpha and set RGB to 0 for transparent to avoid fringes
      final snapped = Uint32List.fromList(pixelsAARRGGBB);
      for (int i = 0; i < snapped.length; i++) {
        final pixel = snapped[i];
        final a = (pixel >> 24) & 0xFF;
        if (a < 128) {
          snapped[i] = 0;
        } else {
          // Unpremultiply if needed
          if (a < 255) {
            final scale = 255.0 / a;
            int r = (((pixel >> 16) & 0xFF) * scale).round().clamp(0, 255);
            int g = (((pixel >> 8) & 0xFF) * scale).round().clamp(0, 255);
            int b = ((pixel & 0xFF) * scale).round().clamp(0, 255);
            snapped[i] = (255 << 24) | (r << 16) | (g << 8) | b;
          }
        }
      }
      framePixels = snapped;
    } else {
      // Blend with white for non-transparent background
      final forced = Uint32List.fromList(pixelsAARRGGBB);
      for (int i = 0; i < forced.length; i++) {
        final pixel = forced[i];
        final a = (pixel >> 24) & 0xFF;
        int r = ((pixel >> 16) & 0xFF) + 255 - a;
        int g = ((pixel >> 8) & 0xFF) + 255 - a;
        int b = (pixel & 0xFF) + 255 - a;
        r = r.clamp(0, 255);
        g = g.clamp(0, 255);
        b = b.clamp(0, 255);
        forced[i] = (255 << 24) | (r << 16) | (g << 8) | b;
      }
      framePixels = forced;
    }

    if (needsResize) {
      framePixels = PixelUtils.resizeWithImagePackage(
        framePixels,
        args.width,
        args.height,
        args.outputWidth,
        args.outputHeight,
        interpolation: img.Interpolation.nearest,
      );
    }

    final rgba = PixelUtils.aarrggbbToRgbaForGif(framePixels);

    gb.add(rgba);
  }

  return Uint8List.fromList(gb.build(args.fps));
}

class ImportExportService {
  /// Exports [project] to a `.pxv` file using the compressed `PXV\x02` binary
  /// container by default, or legacy JSON text when [asJson] is true.
  Future<bool> exportProject({
    required BuildContext context,
    required Project project,
    bool asJson = false,
  }) async {
    final files = FileUtils(context);
    final fileName = '${project.name}.pxv';
    if (asJson) {
      final jsonString = jsonEncode(project.toJson());
      return files.save(fileName, jsonString);
    }
    final bytes = await project.toBytesAsync();
    if (!context.mounted) return false;
    return files.saveProjectBytes(fileName, bytes);
  }

  Future<void> exportProjectAsJson({
    required BuildContext context,
    required Project project,
  }) async {
    await exportProject(context: context, project: project);
  }

  Future<bool> exportImage({
    required BuildContext context,
    required Project project,
    required List<Layer> layers,
    required bool withBackground,
    double? exportWidth,
    double? exportHeight,
  }) async {
    final pixels = PixelUtils.mergeLayersPixels(
      width: project.width,
      height: project.height,
      layers: layers,
    );

    if (withBackground) {
      for (int i = 0; i < pixels.length; i++) {
        if (pixels[i] == 0) {
          pixels[i] = Colors.white.value;
        }
      }
    }

    return FileUtils(context).save32Bit(
      pixels,
      project.width,
      project.height,
      exportWidth: exportWidth,
      exportHeight: exportHeight,
    );
  }

  Future<bool> exportAnimation({
    required BuildContext context,
    required Project project,
    required List<AnimationFrame> frames,
    required bool withBackground,
    double? exportWidth,
    double? exportHeight,
  }) async {
    final wantTransparent = !withBackground;

    final outputWidth = exportWidth?.toInt() ?? project.width;
    final outputHeight = exportHeight?.toInt() ?? project.height;

    // Frame composition + LZW encoding happens in a background isolate so a
    // long animation export doesn't freeze the UI.
    final data = await compute(_encodeGifAnimation, (
      width: project.width,
      height: project.height,
      outputWidth: outputWidth,
      outputHeight: outputHeight,
      wantTransparent: wantTransparent,
      frameLayers: [for (final frame in frames) frame.layers],
      fps: _kGifFps,
    ));

    if (!context.mounted) return false;
    return FileUtils(context).saveImage(data, '${project.name}.gif');
  }

  Future<void> shareProject({
    required BuildContext context,
    required Project project,
    required List<Layer> layers,
  }) async {
    final pixels = PixelUtils.mergeLayersPixels(
      width: project.width,
      height: project.height,
      layers: layers,
    );

    // iPad/macOS popovers need a non-zero anchor rect, or share_plus throws.
    final box = context.findRenderObject() as RenderBox?;
    final Rect origin;
    if (box != null && box.hasSize && !box.size.isEmpty) {
      origin = box.localToGlobal(Offset.zero) & box.size;
    } else {
      final size = MediaQuery.sizeOf(context);
      origin = Rect.fromCenter(
        center: Offset(size.width / 2, size.height / 2),
        width: 1,
        height: 1,
      );
    }

    await Share.shareXFiles(
      [
        XFile.fromData(
          ImageHelper.convertToBytes(pixels),
          name: '${project.name}.png',
          mimeType: 'image/png',
        ),
      ],
      sharePositionOrigin: origin,
    );
  }

  Future<Uint8List> importImageBytes({
    required BuildContext context,
    required int width,
    required int height,
  }) async {
    final img.Image? pickedImage = await FileUtils(context).pickImageFile();
    if (pickedImage == null) return Uint8List(0);

    // Resize to canvas size using area-average downscale for accuracy
    img.Image resized = pickedImage;
    if (pickedImage.width != width || pickedImage.height != height) {
      resized = img.copyResize(
        pickedImage,
        width: width,
        height: height,
        interpolation: img.Interpolation.average,
      );
    }

    return Uint8List.fromList(img.encodePng(resized));
  }

  /// Imports an image file and converts it to a pixel-art [Layer].
  ///
  /// Uses area-average downscaling for accurate colour sampling, followed by
  /// optional median-cut colour quantization and dithering as specified by
  /// [options].
  Future<Layer?> importImageAsLayer({
    required BuildContext context,
    required int width,
    required int height,
    String? layerName,
    PixelArtConversionOptions options = const PixelArtConversionOptions(),
  }) async {
    final img.Image? pickedImage = await FileUtils(context).pickImageFile();
    if (pickedImage == null) return null;

    final pixels = PixelArtConverter.convert(
      source: pickedImage,
      targetWidth: width,
      targetHeight: height,
      options: options,
    );

    return Layer(
      layerId: 0,
      id: const Uuid().v4(),
      name: layerName ?? 'Imported Image',
      pixels: pixels,
      isVisible: true,
      order: 0,
    );
  }

  Future<Uint8List?> importImageAsBackground({
    required BuildContext context,
  }) async {
    final img.Image? pickedImage = await FileUtils(context).pickImageFile();
    if (pickedImage == null) return null;

    return Uint8List.fromList(img.encodePng(pickedImage));
  }

  Future<Project?> importProject({
    required BuildContext context,
  }) async {
    try {
      return await DropHandlerService().pickProject(context);
    } catch (e, stack) {
      ErrorReportService.instance.report(e, stack, operation: 'project.import');
      debugPrint('Error importing project: $e');
      return null;
    }
  }

  Map<String, dynamic> createSpriteSheetMetadata({
    required List<AnimationFrame> frames,
    required int columns,
    required int frameWidth,
    required int frameHeight,
    required int spacing,
  }) {
    return {
      'version': '1.0',
      'frames': frames.length,
      'columns': columns,
      'frameWidth': frameWidth,
      'frameHeight': frameHeight,
      'spacing': spacing,
      'frameData': frames
          .map((frame) => {
                'name': frame.name,
                'duration': frame.duration,
              })
          .toList(),
    };
  }

  Future<bool> exportSpriteSheet({
    required BuildContext context,
    required Project project,
    required List<AnimationFrame> frames,
    required int columns,
    required int spacing,
    required bool includeAllFrames,
    bool withBackground = false,
    Color backgroundColor = Colors.white,
    double? exportWidth,
    double? exportHeight,
  }) async {
    // Calculate sprite sheet dimensions
    final framesToUse = includeAllFrames ? frames : [frames.first];
    final rows = (framesToUse.length / columns).ceil();

    // Calculate total dimensions including spacing
    final totalWidth = (project.width * columns) + (spacing * (columns - 1));
    final totalHeight = (project.height * rows) + (spacing * (rows - 1));

    // Create sprite sheet image
    var spriteSheet = img.Image(
      width: totalWidth,
      height: totalHeight,
      numChannels: 4,
    );

    // Fill background if needed
    if (withBackground) {
      for (int y = 0; y < totalHeight; y++) {
        for (int x = 0; x < totalWidth; x++) {
          spriteSheet.setPixelRgba(
            x,
            y,
            backgroundColor.red,
            backgroundColor.green,
            backgroundColor.blue,
            backgroundColor.alpha,
          );
        }
      }
    }

    // Draw each frame onto the sprite sheet
    for (int i = 0; i < framesToUse.length; i++) {
      final frame = framesToUse[i];
      final row = i ~/ columns;
      final col = i % columns;

      // Calculate position for this frame
      final xOffset = col * (project.width + spacing);
      final yOffset = row * (project.height + spacing);

      // Merge layers for this frame
      final framePixels = PixelUtils.mergeLayersPixels(
        width: project.width,
        height: project.height,
        layers: frame.layers,
      );

      // Draw frame pixels onto sprite sheet
      for (int y = 0; y < project.height; y++) {
        for (int x = 0; x < project.width; x++) {
          final pixel = framePixels[y * project.width + x];

          // Skip transparent pixels if we're using a background
          if (pixel == 0 && withBackground) continue;

          // Extract ARGB channels
          final a = (pixel >> 24) & 0xFF;
          final r = (pixel >> 16) & 0xFF;
          final g = (pixel >> 8) & 0xFF;
          final b = pixel & 0xFF;

          // Set pixel in sprite sheet
          if (a > 0) {
            spriteSheet.setPixelRgba(
              x + xOffset,
              y + yOffset,
              r,
              g,
              b,
              a,
            );
          }
        }
      }
    }

    if (exportWidth != null && exportHeight != null) {
      final resizedTotalWidth =
          (exportWidth * columns) + (spacing * (columns - 1));
      final resizedTotalHeight = (exportHeight * rows) + (spacing * (rows - 1));

      spriteSheet = img.copyResize(
        spriteSheet,
        width: resizedTotalWidth.toInt(),
        height: resizedTotalHeight.toInt(),
      );
    }

    // Save sprite sheet image
    final pngData = img.encodePng(spriteSheet);
    return FileUtils(context).saveImage(
      pngData,
      '${project.name}_sprite_sheet.png',
    );
  }
}
