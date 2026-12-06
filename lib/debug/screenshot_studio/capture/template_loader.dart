import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/services.dart' show rootBundle;

import '../../../data/models/animation_frame_model.dart';
import '../../../data/models/layer.dart';
import '../../../data/models/project_model.dart';
import '../../../data/models/template.dart';
import '../../../pixel/effects/effects.dart';

class LoadedStudioTemplate {
  const LoadedStudioTemplate({
    required this.name,
    required this.width,
    required this.height,
    required this.frames,
    required this.layers,
  });

  final String name;
  final int width;
  final int height;
  final List<Uint32List> frames;
  final List<TemplateLayer> layers;

  Uint32List framePixels(int index) => frames[index % frames.length];

  Future<ui.Image> toUiImage({int frameIndex = 0}) {
    final pixels = framePixels(frameIndex);
    final rgba = Uint8List(width * height * 4);
    for (var i = 0; i < pixels.length && i < width * height; i++) {
      final argb = pixels[i];
      final o = i * 4;
      rgba[o] = (argb >> 16) & 0xFF;
      rgba[o + 1] = (argb >> 8) & 0xFF;
      rgba[o + 2] = argb & 0xFF;
      rgba[o + 3] = (argb >> 24) & 0xFF;
    }
    final completer = Completer<ui.Image>();
    ui.decodeImageFromPixels(
      rgba,
      width,
      height,
      ui.PixelFormat.rgba8888,
      completer.complete,
    );
    return completer.future;
  }

  /// Converts this template into an in-memory [Project] with negative ID so it
  /// never collides with real user projects in the database.
  Project toProject({
    required int id,
    String? title,
    List<Effect> effects = const [],
  }) {
    final now = DateTime.now();
    final stateModel = AnimationStateModel(
      id: 1,
      name: 'Idle',
      frameRate: 10,
    );

    final projectFrames = <AnimationFrame>[];
    if (frames.length > 1) {
      for (var i = 0; i < frames.length; i++) {
        projectFrames.add(
          AnimationFrame(
            id: i + 1,
            stateId: 1,
            name: 'Frame ${i + 1}',
            duration: 120,
            layers: [
              Layer(
                layerId: i + 1,
                id: 'layer_${id}_$i',
                name: 'Sprite',
                pixels: Uint32List.fromList(frames[i]),
                order: 0,
                effects: effects,
              ),
            ],
          ),
        );
      }
    } else if (layers.isNotEmpty) {
      projectFrames.add(
        AnimationFrame(
          id: 1,
          stateId: 1,
          name: 'Frame 1',
          duration: 100,
          layers: [
            for (var i = 0; i < layers.length; i++)
              Layer(
                layerId: i + 1,
                id: 'layer_${id}_$i',
                name: layers[i].name,
                pixels: Uint32List.fromList(layers[i].pixels),
                isVisible: layers[i].isVisible,
                isLocked: layers[i].isLocked,
                opacity: layers[i].opacity,
                order: i,
                effects: i == layers.length - 1 ? effects : const [],
              ),
          ],
        ),
      );
    } else {
      projectFrames.add(
        AnimationFrame(
          id: 1,
          stateId: 1,
          name: 'Frame 1',
          duration: 100,
          layers: [
            Layer(
              layerId: 1,
              id: 'layer_${id}_0',
              name: 'Layer 1',
              pixels: Uint32List.fromList(frames.first),
              order: 0,
              effects: effects,
            ),
          ],
        ),
      );
    }

    return Project(
      id: id,
      name: title ?? name,
      width: width,
      height: height,
      frames: projectFrames,
      states: [stateModel],
      selectedFrameId: 1,
      selectedLayerId: 1,
      createdAt: now,
      editedAt: now,
    );
  }
}

class StudioTemplateLoader {
  static final Map<String, LoadedStudioTemplate> _cache = {};

  static Future<LoadedStudioTemplate?> load(String templateName) async {
    if (_cache.containsKey(templateName)) return _cache[templateName];
    try {
      final raw = await rootBundle.loadString('assets/data/templates/$templateName.json');
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final width = (decoded['width'] as num).toInt();
      final height = (decoded['height'] as num).toInt();
      final name = (decoded['name'] as String?) ?? templateName;

      final layers = <TemplateLayer>[];
      final rawLayers = decoded['layers'];
      if (rawLayers is List) {
        for (final item in rawLayers) {
          if (item is Map<String, dynamic>) {
            layers.add(TemplateLayer.fromJson(item));
          }
        }
      }

      final frames = <Uint32List>[];
      final rawFrames = decoded['frames'];
      if (rawFrames is List && rawFrames.isNotEmpty) {
        for (final frame in rawFrames) {
          if (frame is List) {
            frames.add(Uint32List.fromList(frame.cast<int>()));
          } else if (frame is Map && frame['pixels'] is List) {
            frames.add(Uint32List.fromList((frame['pixels'] as List).cast<int>()));
          }
        }
      }
      if (frames.isEmpty) {
        final rawPixels = decoded['pixels'];
        if (rawPixels is List && rawPixels.isNotEmpty) {
          frames.add(Uint32List.fromList(rawPixels.cast<int>()));
        } else if (layers.isNotEmpty) {
          frames.add(compositeTemplateLayers(layers, width, height));
        } else {
          frames.add(Uint32List(width * height));
        }
      }

      final loaded = LoadedStudioTemplate(
        name: name,
        width: width,
        height: height,
        frames: frames,
        layers: layers,
      );
      _cache[templateName] = loaded;
      return loaded;
    } catch (_) {
      return null;
    }
  }
}
