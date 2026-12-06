import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../app/theme/mix/pv_mix_tokens.dart';
import '../../../data/models/project_model.dart';
import '../../../ui/widgets/theme_selector.dart';
import '../data/studio_storage.dart';
import '../models/studio_models.dart';
import 'scene_recipes.dart';

class CaptureCancelToken {
  bool _cancelled = false;
  bool get isCancelled => _cancelled;
  void cancel() => _cancelled = true;
}

typedef CaptureProgressCallback = void Function(int done, int total, String label);

/// Renders real Picell screens inside a virtual [MediaQuery], [PvMixScope],
/// [Localizations.override], and nested [Navigator] at the exact target
/// [StudioPreset] viewport, captures them via [RenderRepaintBoundary], and
/// saves them into [StudioStorage].
class ScreenCaptureEngine {
  ScreenCaptureEngine(this.storage);

  final StudioStorage storage;

  /// Captures a single live Flutter screen for [scene], [locale], [preset].
  Future<Uint8List> captureOne(
    BuildContext context, {
    required StudioSceneId scene,
    required StudioLanguage locale,
    required StudioPreset preset,
    Project? userProject,
  }) async {
    final overlayState = Overlay.maybeOf(context, rootOverlay: true);
    if (overlayState == null) {
      throw StateError('No root Overlay available for screen capture.');
    }

    final container = ProviderScope.containerOf(context, listen: false);
    final appTheme = container.read(themeProvider).theme;

    final sceneWidget = await StudioSceneRecipes.buildSceneWidget(
      scene: scene,
      preset: preset,
      userProject: userProject,
    );

    final boundaryKey = GlobalKey();
    final viewport = preset.viewport;
    final pixelRatio = preset.capturePixelRatio;

    // Mounted at (0, 0) with opacity 0.01 (alpha ~= 3/255, visually invisible
    // while still > 0 so RenderOpacity ALWAYS paints its child RepaintBoundary).
    final entry = OverlayEntry(
      builder: (_) => Positioned(
        left: 0,
        top: 0,
        width: viewport.width,
        height: viewport.height,
        child: IgnorePointer(
          child: Opacity(
            opacity: 0.01,
            child: MediaQuery(
              data: MediaQueryData(
                size: viewport,
                devicePixelRatio: pixelRatio,
                padding: preset.isPortrait
                    ? const EdgeInsets.only(top: 44, bottom: 20)
                    : EdgeInsets.zero,
                viewPadding: preset.isPortrait
                    ? const EdgeInsets.only(top: 44, bottom: 20)
                    : EdgeInsets.zero,
              ),
              child: Localizations.override(
                context: context,
                locale: locale.flutterLocale,
                child: Directionality(
                  textDirection: locale.isRtl ? TextDirection.rtl : TextDirection.ltr,
                  child: Theme(
                    data: appTheme.themeData,
                    child: PvMixScope(
                      theme: appTheme,
                      child: RepaintBoundary(
                        key: boundaryKey,
                        child: ClipRect(
                          child: SizedBox(
                            width: viewport.width,
                            height: viewport.height,
                            child: Navigator(
                              onGenerateRoute: (_) => PageRouteBuilder<void>(
                                transitionDuration: Duration.zero,
                                reverseTransitionDuration: Duration.zero,
                                pageBuilder: (_, __, ___) => Material(
                                  color: appTheme.themeData.colorScheme.surface,
                                  child: sceneWidget,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    overlayState.insert(entry);
    try {
      // Allow initial layout, async canvas textures, and viewport fit to settle.
      await _waitForFrames(4);
      await Future<void>.delayed(const Duration(milliseconds: 380));
      await _waitForFrames(2);

      RenderRepaintBoundary? boundary;
      for (var attempt = 0; attempt < 12; attempt++) {
        final ro = boundaryKey.currentContext?.findRenderObject();
        if (ro is RenderRepaintBoundary) {
          boundary = ro;
          if (!ro.debugNeedsPaint) break;
        }
        await WidgetsBinding.instance.endOfFrame;
        await Future<void>.delayed(const Duration(milliseconds: 24));
      }
      if (boundary == null) {
        throw StateError('RepaintBoundary not mounted for ${scene.id}.');
      }
      if (boundary.debugNeedsPaint) {
        // Force one final synchronous frame flush if an animation kept dirtying it.
        WidgetsBinding.instance.scheduleFrame();
        await WidgetsBinding.instance.endOfFrame;
      }

      final image = await boundary.toImage(pixelRatio: pixelRatio);
      try {
        final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
        if (byteData == null) {
          throw StateError('Failed to encode captured screen for ${scene.id}.');
        }
        final pngBytes = byteData.buffer.asUint8List();
        await storage.saveScreenBytes(
          pngBytes,
          scene: scene,
          locale: locale,
          preset: preset,
          isAutoCaptured: true,
        );
        return pngBytes;
      } finally {
        image.dispose();
      }
    } finally {
      entry.remove();
    }
  }

  /// Auto-captures all 7 scenes (or only missing ones when [onlyMissing] is true).
  Future<int> captureAllScenes(
    BuildContext context, {
    required StudioLanguage locale,
    required StudioPreset preset,
    Project? userProject,
    bool onlyMissing = false,
    CaptureProgressCallback? onProgress,
    CaptureCancelToken? cancelToken,
  }) async {
    final targets = <StudioSceneId>[];
    for (final scene in StudioSceneId.values) {
      if (onlyMissing) {
        final src = await storage.sourceFor(scene: scene, locale: locale, preset: preset);
        if (src != ScreenSource.sample) continue;
      }
      targets.add(scene);
    }
    if (targets.isEmpty) return 0;

    var done = 0;
    final total = targets.length;
    for (final scene in targets) {
      if (cancelToken?.isCancelled == true) break;
      onProgress?.call(done, total, 'Capturing real ${scene.label} screen (${locale.code})…');
      await captureOne(
        context,
        scene: scene,
        locale: locale,
        preset: preset,
        userProject: userProject,
      );
      done++;
      onProgress?.call(done, total, 'Captured ${scene.label}');
    }
    return done;
  }

  /// Auto-captures all 7 scenes across all 12 languages for [preset].
  Future<int> captureAllLocales(
    BuildContext context, {
    required StudioPreset preset,
    Project? userProject,
    CaptureProgressCallback? onProgress,
    CaptureCancelToken? cancelToken,
  }) async {
    var done = 0;
    final total = StudioLanguage.values.length * StudioSceneId.values.length;
    for (final lang in StudioLanguage.values) {
      for (final scene in StudioSceneId.values) {
        if (cancelToken?.isCancelled == true) return done;
        onProgress?.call(done, total, 'Capturing ${scene.label} · ${lang.label}…');
        await captureOne(
          context,
          scene: scene,
          locale: lang,
          preset: preset,
          userProject: userProject,
        );
        done++;
        onProgress?.call(done, total, 'Captured ${scene.label} · ${lang.label}');
      }
    }
    return done;
  }

  /// Manual override: lets the user pick a PNG/JPG/WebP from disk.
  Future<bool> importManual({
    required StudioSceneId scene,
    required StudioLanguage locale,
    required StudioPreset preset,
  }) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['png', 'jpg', 'jpeg', 'webp'],
      withData: true,
    );
    if (result == null || result.files.isEmpty) return false;
    final picked = result.files.first;
    Uint8List? bytes = picked.bytes;
    if (bytes == null && picked.path != null) {
      bytes = await File(picked.path!).readAsBytes();
    }
    if (bytes == null || bytes.isEmpty) return false;
    await storage.saveScreenBytes(
      bytes,
      scene: scene,
      locale: locale,
      preset: preset,
      isAutoCaptured: false,
    );
    return true;
  }

  Future<void> _waitForFrames(int count) async {
    for (var i = 0; i < count; i++) {
      final completer = Completer<void>();
      WidgetsBinding.instance.addPostFrameCallback((_) => completer.complete());
      WidgetsBinding.instance.scheduleFrame();
      await completer.future;
    }
  }
}
