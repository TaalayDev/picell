import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;

import '../capture/template_loader.dart';
import '../data/studio_storage.dart';
import '../models/studio_models.dart';
import 'studio_backdrops.dart';
import 'studio_devices.dart';
import 'studio_text.dart';

class RenderedShot {
  const RenderedShot({
    required this.pngBytes,
    required this.report,
    required this.scale,
    required this.width,
    required this.height,
    required this.source,
    required this.sourceWidth,
    required this.sourceHeight,
    this.backdropRgba,
  });

  final Uint8List pngBytes;
  final ShotReport report;
  final double scale;
  final int width;
  final int height;
  final ScreenSource source;
  final int sourceWidth;
  final int sourceHeight;
  final Uint8List? backdropRgba;
}

/// Renders promotional screenshots and Play Store / App Store feature graphics
/// onto an offscreen `dart:ui.Canvas` in a resolution-independent `w = 1000`
/// design space.
class StudioRenderer {
  StudioRenderer(this.storage);

  final StudioStorage storage;
  ui.Image? _logoCache;

  /// Renders a single [ShotSpec] at preview resolution or full store resolution.
  Future<RenderedShot> renderShot(
    ShotSpec spec, {
    bool fullSize = false,
    bool captureBackdrop = false,
  }) async {
    final preset = spec.preset;
    final outW = fullSize ? preset.width : (preset.isBanner ? 720 : 420);
    final outH = fullSize ? preset.height : (outW * preset.height / preset.width).round();
    const w = 1000.0;
    final h = preset.height / preset.width * w;
    final scale = outW / w;

    final (screenImage, source) = await _loadScreenOrSample(spec.scene, spec.locale, preset);
    final isFullscreen = spec.style.layout == PortraitLayoutId.fullscreen;
    final accent = spec.style.accent ?? spec.scene.color;
    final soft = spec.scene.soft;
    final rtl = spec.locale.isRtl;
    final wide = preset.isLandscape || preset.isBanner;

    Uint8List? backdropRgba;
    if (captureBackdrop && !isFullscreen) {
      final bgRecorder = ui.PictureRecorder();
      final bgCanvas = Canvas(bgRecorder);
      bgCanvas.scale(scale, scale);
      await _drawBackdropOrPanorama(bgCanvas, w, h, spec, accent, soft, wide, rtl);
      final bgPic = bgRecorder.endRecording();
      final bgImg = await bgPic.toImage(outW, outH);
      final bgData = await bgImg.toByteData(format: ui.ImageByteFormat.rawRgba);
      backdropRgba = bgData?.buffer.asUint8List();
      bgImg.dispose();
      bgPic.dispose();
    }

    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    canvas.scale(scale, scale);

    final report = ShotReport();

    try {
      if (isFullscreen) {
        _drawCoverImage(canvas, screenImage, Rect.fromLTWH(0, 0, w, h));
      } else {
        await _drawBackdropOrPanorama(canvas, w, h, spec, accent, soft, wide, rtl);

        if (preset.isBanner) {
          await _drawBannerLayout(canvas, w, h, spec, screenImage, accent, rtl, report);
        } else if (preset.isLandscape) {
          _drawDesktopLayout(canvas, w, h, spec, screenImage, accent, rtl, report);
        } else {
          await _drawPortraitLayout(canvas, w, h, spec, screenImage, accent, rtl, report);
        }
      }

      final picture = recorder.endRecording();
      final outImage = await picture.toImage(outW, outH);
      try {
        final byteData = await outImage.toByteData(format: ui.ImageByteFormat.png);
        return RenderedShot(
          pngBytes: byteData!.buffer.asUint8List(),
          report: report,
          scale: scale,
          width: outW,
          height: outH,
          source: source,
          sourceWidth: screenImage.width,
          sourceHeight: screenImage.height,
          backdropRgba: backdropRgba,
        );
      } finally {
        outImage.dispose();
        picture.dispose();
      }
    } finally {
      screenImage.dispose();
    }
  }

  /// Renders the Play Store Feature Graphic (1024×500) or App Store Header +
  /// Search Results graphic (5244×2950) with 3 fanned screens.
  Future<Uint8List> renderFeatureGraphic({
    required bool isAppStore,
    required StudioLanguage locale,
    required StudioPreset screenPreset,
    required List<String> words,
    required List<StudioSceneId> slots,
    bool fullSize = false,
  }) async {
    final targetW = isAppStore ? 5244 : 1024;
    final targetH = isAppStore ? 2950 : 500;
    final outW = fullSize ? targetW : 960;
    final outH = fullSize ? targetH : (outW * targetH / targetW).round();

    const w = 1000.0;
    final h = targetH / targetW * w;
    final scale = outW / w;
    final rtl = locale.isRtl;

    final screens = <ui.Image>[];
    for (final scene in slots) {
      final (img, _) = await _loadScreenOrSample(scene, locale, screenPreset);
      screens.add(img);
    }
    final logo = await _loadLogo();

    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    canvas.scale(scale, scale);

    try {
      StudioBackdrops.draw(
        canvas: canvas,
        w: w,
        h: h,
        scene: StudioSceneId.drawing,
        accent: const Color(0xFFC6F135),
        soft: StudioSceneId.drawing.soft,
        bgTop: StudioSceneId.drawing.bgTop,
        secondary: StudioSceneId.drawing.secondary,
        theme: StudioTheme.playful,
        wide: true,
        mirror: rtl,
        detail: 0.9,
        background: BackgroundId.gallery,
      );

      // Copy side
      final textLeft = rtl ? w * 0.54 : 56.0;
      final textWidth = w * 0.40;
      final align = rtl ? TextAlign.right : TextAlign.left;

      // Brand header
      if (logo != null) {
        final logoSize = h * 0.13;
        final logoX = rtl ? textLeft + textWidth - logoSize : textLeft;
        final logoY = h * 0.13;
        canvas.drawImageRect(
          logo,
          Rect.fromLTWH(0, 0, logo.width.toDouble(), logo.height.toDouble()),
          Rect.fromLTWH(logoX, logoY, logoSize, logoSize),
          Paint()..filterQuality = FilterQuality.none,
        );
        final brandPainter = TextPainter(
          text: TextSpan(
            text: 'Picell',
            style: TextStyle(
              color: Colors.white,
              fontSize: logoSize * 0.65,
              fontWeight: FontWeight.w900,
            ),
          ),
          textDirection: rtl ? ui.TextDirection.rtl : ui.TextDirection.ltr,
        )..layout();
        final bx = rtl ? logoX - 16 - brandPainter.width : logoX + logoSize + 16;
        brandPainter.paint(canvas, Offset(bx, logoY + (logoSize - brandPainter.height) / 2));
      }

      final line1 = words.isNotEmpty ? words[0] : 'Create,';
      final line2 = words.length > 1 ? words[1] : 'Animate';
      final tagline = words.length > 2 ? words[2] : 'Pro effects & filters';

      drawFittedHeadline(
        canvas: canvas,
        text: '$line1\n*$line2*',
        bounds: Rect.fromLTWH(textLeft, h * 0.34, textWidth, h * 0.36),
        baseColor: Colors.white,
        accentColor: const Color(0xFFC6F135),
        align: align,
        rtl: rtl,
        maxFontSize: h * 0.16,
      );
      drawFittedSubtitle(
        canvas: canvas,
        text: tagline,
        bounds: Rect.fromLTWH(textLeft, h * 0.73, textWidth, h * 0.18),
        color: Colors.white.withValues(alpha: 0.85),
        align: align,
        rtl: rtl,
        maxFontSize: h * 0.068,
      );

      // 3 fanned phones on the opposite side
      final fanCenterX = rtl ? w * 0.27 : w * 0.73;
      final fanCenterY = h * 0.56;
      final deviceChoice = isAppStore ? DeviceChoice.iphone : DeviceChoice.pixel;
      // Left, Right, then Centre in front
      StudioDevices.drawFramedScreen(
        canvas: canvas,
        screen: screens[0],
        center: Offset(fanCenterX - 115, fanCenterY + 26),
        maxWidth: 195,
        maxHeight: h * 0.74,
        device: deviceChoice,
        preset: screenPreset,
        tiltDegrees: -10,
      );
      StudioDevices.drawFramedScreen(
        canvas: canvas,
        screen: screens[2],
        center: Offset(fanCenterX + 115, fanCenterY + 26),
        maxWidth: 195,
        maxHeight: h * 0.74,
        device: deviceChoice,
        preset: screenPreset,
        tiltDegrees: 10,
      );
      StudioDevices.drawFramedScreen(
        canvas: canvas,
        screen: screens[1],
        center: Offset(fanCenterX, fanCenterY - 8),
        maxWidth: 225,
        maxHeight: h * 0.84,
        device: deviceChoice,
        preset: screenPreset,
        tiltDegrees: 0,
        accentGlow: slots[1].color,
      );

      final picture = recorder.endRecording();
      final outImage = await picture.toImage(outW, outH);
      try {
        final data = await outImage.toByteData(format: ui.ImageByteFormat.png);
        return data!.buffer.asUint8List();
      } finally {
        outImage.dispose();
        picture.dispose();
      }
    } finally {
      for (final img in screens) {
        img.dispose();
      }
    }
  }

  Future<void> _drawBackdropOrPanorama(
    Canvas canvas,
    double w,
    double h,
    ShotSpec spec,
    Color accent,
    Color soft,
    bool wide,
    bool rtl,
  ) async {
    if (spec.hasPanorama) {
      final count = spec.panoramaCount;
      final slot = rtl ? (count - 1 - spec.panoramaIndex!) : spec.panoramaIndex!;
      canvas.save();
      canvas.clipRect(Rect.fromLTWH(0, 0, w, h));
      canvas.translate(-slot * w, 0);
      StudioBackdrops.draw(
        canvas: canvas,
        w: w * count,
        h: h,
        scene: StudioSceneId.drawing,
        accent: StudioSceneId.drawing.color,
        soft: StudioSceneId.drawing.soft,
        theme: spec.theme,
        wide: false,
        mirror: false,
        detail: spec.panoramaMotif ?? spec.style.motif,
        background: spec.panoramaBackground ?? spec.style.background,
      );
      final walker = await StudioTemplateLoader.load('trail_scout_walk_cycle_8_frames');
      if (walker != null) {
        const size = 160.0;
        for (var seam = 1; seam < count; seam++) {
          final sprite = await walker.toUiImage(frameIndex: (seam * 3) % walker.frames.length);
          canvas.drawImageRect(
            sprite,
            Rect.fromLTWH(0, 0, sprite.width.toDouble(), sprite.height.toDouble()),
            Rect.fromLTWH(seam * w - size / 2, h - 40 - size, size, size),
            Paint()..filterQuality = FilterQuality.none,
          );
          sprite.dispose();
        }
      }
      canvas.restore();
    } else {
      StudioBackdrops.draw(
        canvas: canvas,
        w: w,
        h: h,
        scene: spec.scene,
        accent: accent,
        soft: soft,
        theme: spec.theme,
        wide: wide,
        mirror: rtl,
        detail: spec.style.motif,
        background: spec.style.background,
      );
    }
  }

  Future<void> _drawPortraitLayout(
    Canvas canvas,
    double w,
    double h,
    ShotSpec spec,
    ui.Image screen,
    Color accent,
    bool rtl,
    ShotReport report,
  ) async {
    final style = spec.style;
    final hasSub = spec.copy.subtitle.trim().isNotEmpty;
    final padX = 72.0;
    final topY = h * 0.055;
    final headlineH = h * (hasSub ? 0.16 : 0.21);

    final headBox = drawFittedHeadline(
      canvas: canvas,
      text: spec.copy.headline,
      bounds: Rect.fromLTWH(padX, topY, w - padX * 2, headlineH),
      baseColor: Colors.white,
      accentColor: accent,
      align: TextAlign.center,
      rtl: rtl,
      maxFontSize: 96,
    );
    report.text.add(headBox);

    var contentTop = headBox.y + headBox.h + 24;
    if (hasSub) {
      final subBox = drawFittedSubtitle(
        canvas: canvas,
        text: spec.copy.subtitle,
        bounds: Rect.fromLTWH(padX + 16, contentTop, w - (padX + 16) * 2, h * 0.11),
        color: Colors.white.withValues(alpha: 0.86),
        align: TextAlign.center,
        rtl: rtl,
        maxFontSize: 36,
      );
      report.text.add(subBox);
      contentTop = subBox.y + subBox.h + 28;
    }

    final defaultTilt = spec.theme == StudioTheme.minimal ? 0.0 : spec.scene.defaultTilt;
    final tilt = style.tilt ?? defaultTilt;
    final availH = (h - contentTop - 48).clamp(400.0, h);

    switch (style.layout) {
      case PortraitLayoutId.art:
        final tpl = await StudioTemplateLoader.load(style.art) ??
            await StudioTemplateLoader.load('dragon_boss');
        if (tpl != null) {
          final artImg = await tpl.toUiImage();
          final artSize = math.min(w * 0.84, availH * 0.88) * style.scale;
          final dst = Rect.fromCenter(
            center: Offset(w / 2, contentTop + availH / 2 + style.offsetY),
            width: artSize,
            height: artSize * (artImg.height / artImg.width),
          );
          canvas.drawImageRect(
            artImg,
            Rect.fromLTWH(0, 0, artImg.width.toDouble(), artImg.height.toDouble()),
            dst,
            Paint()..filterQuality = FilterQuality.none,
          );
          artImg.dispose();
        }

      case PortraitLayoutId.hero:
        final heroCenter = Offset(w / 2, contentTop + availH * 0.62 + style.offsetY);
        StudioDevices.drawFramedScreen(
          canvas: canvas,
          screen: screen,
          center: heroCenter,
          maxWidth: w * 0.88 * style.scale,
          maxHeight: availH * 1.18 * style.scale,
          device: style.device,
          preset: spec.preset,
          tiltDegrees: tilt,
          accentGlow: accent,
        );

      case PortraitLayoutId.duo:
        final (backImg, _) = await _loadScreenOrSample(style.duoScene, spec.locale, spec.preset);
        try {
          StudioDevices.drawFramedScreen(
            canvas: canvas,
            screen: backImg,
            center: Offset(w * (rtl ? 0.68 : 0.32), contentTop + availH * 0.48 + style.offsetY),
            maxWidth: w * 0.64 * style.scale,
            maxHeight: availH * 0.84 * style.scale,
            device: style.device,
            preset: spec.preset,
            tiltDegrees: rtl ? 7 : -7,
            opacity: 0.62,
          );
        } finally {
          backImg.dispose();
        }
        StudioDevices.drawFramedScreen(
          canvas: canvas,
          screen: screen,
          center: Offset(w * (rtl ? 0.40 : 0.60), contentTop + availH * 0.56 + style.offsetY),
          maxWidth: w * 0.72 * style.scale,
          maxHeight: availH * 0.94 * style.scale,
          device: style.device,
          preset: spec.preset,
          tiltDegrees: tilt,
        );

      case PortraitLayoutId.callout:
        final screenRect = StudioDevices.drawFramedScreen(
          canvas: canvas,
          screen: screen,
          center: Offset(w / 2, contentTop + availH * 0.52 + style.offsetY),
          maxWidth: w * 0.74 * style.scale,
          maxHeight: availH * 0.90 * style.scale,
          device: style.device,
          preset: spec.preset,
          tiltDegrees: tilt,
        );
        final crop = (style.callout ?? const StudioFracRect(x: 0.16, y: 0.24, w: 0.68, h: 0.34)).sanitized();
        final srcRect = Rect.fromLTWH(
          crop.x * screen.width,
          crop.y * screen.height,
          crop.w * screen.width,
          crop.h * screen.height,
        );
        final calloutW = w * 0.74;
        final calloutH = (calloutW * (srcRect.height / srcRect.width)).clamp(150.0, 310.0);
        final calloutRect = RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(w / 2, screenRect.bottom - calloutH * 0.28),
            width: calloutW,
            height: calloutH,
          ),
          const Radius.circular(24),
        );
        canvas.drawRRect(
          calloutRect.shift(const Offset(0, 14)),
          Paint()
            ..color = const Color(0xAA040614)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 20),
        );
        canvas.save();
        canvas.clipRRect(calloutRect);
        canvas.drawImageRect(
          screen,
          srcRect,
          calloutRect.outerRect,
          Paint()..filterQuality = FilterQuality.none,
        );
        canvas.restore();
        canvas.drawRRect(
          calloutRect,
          Paint()
            ..color = accent
            ..style = PaintingStyle.stroke
            ..strokeWidth = 6,
        );

      case PortraitLayoutId.portrait:
      case PortraitLayoutId.fullscreen:
        StudioDevices.drawFramedScreen(
          canvas: canvas,
          screen: screen,
          center: Offset(w / 2, contentTop + availH * 0.52 + style.offsetY),
          maxWidth: w * 0.78 * style.scale,
          maxHeight: availH * 0.94 * style.scale,
          device: style.device,
          preset: spec.preset,
          tiltDegrees: tilt,
          accentGlow: accent,
        );
    }

    if (spec.copy.badge != null && spec.copy.badge!.trim().isNotEmpty) {
      final badgeBox = drawPixelBadge(
        canvas: canvas,
        badge: spec.copy.badge!,
        anchor: Offset(rtl ? 190 : w - 190, contentTop + 56),
        accentColor: accent,
        rtl: rtl,
      );
      report.text.add(badgeBox);
    }
  }

  void _drawDesktopLayout(
    Canvas canvas,
    double w,
    double h,
    ShotSpec spec,
    ui.Image screen,
    Color accent,
    bool rtl,
    ShotReport report,
  ) {
    final textX = rtl ? w * 0.62 : 52.0;
    final textW = w * 0.33;
    final align = rtl ? TextAlign.right : TextAlign.left;

    final head = drawFittedHeadline(
      canvas: canvas,
      text: spec.copy.headline,
      bounds: Rect.fromLTWH(textX, h * 0.16, textW, h * 0.34),
      baseColor: Colors.white,
      accentColor: accent,
      align: align,
      rtl: rtl,
      maxFontSize: 74,
    );
    report.text.add(head);

    if (spec.copy.subtitle.trim().isNotEmpty) {
      final sub = drawFittedSubtitle(
        canvas: canvas,
        text: spec.copy.subtitle,
        bounds: Rect.fromLTWH(textX, head.y + head.h + 22, textW, h * 0.28),
        color: Colors.white.withValues(alpha: 0.86),
        align: align,
        rtl: rtl,
        maxFontSize: 28,
      );
      report.text.add(sub);
    }

    final deviceCenter = Offset(rtl ? w * 0.32 : w * 0.68, h * 0.53);
    StudioDevices.drawFramedScreen(
      canvas: canvas,
      screen: screen,
      center: deviceCenter,
      maxWidth: w * 0.56,
      maxHeight: h * 0.82,
      device: spec.preset == StudioPreset.macos ? DeviceChoice.none : DeviceChoice.ipad,
      preset: spec.preset,
      isMacWindow: spec.preset == StudioPreset.macos,
    );
  }

  Future<void> _drawBannerLayout(
    Canvas canvas,
    double w,
    double h,
    ShotSpec spec,
    ui.Image screen,
    Color accent,
    bool rtl,
    ShotReport report,
  ) async {
    final textX = rtl ? w * 0.54 : 84.0;
    final textW = w * 0.38;
    final align = rtl ? TextAlign.right : TextAlign.left;

    final head = drawFittedHeadline(
      canvas: canvas,
      text: spec.copy.headline,
      bounds: Rect.fromLTWH(textX, h * 0.24, textW, h * 0.52),
      baseColor: Colors.white,
      accentColor: accent,
      align: align,
      rtl: rtl,
      maxFontSize: 82,
    );
    report.text.add(head);

    StudioDevices.drawFramedScreen(
      canvas: canvas,
      screen: screen,
      center: Offset(rtl ? w * 0.30 : w * 0.70, h * 0.62),
      maxWidth: w * 0.32,
      maxHeight: h * 0.96,
      device: DeviceChoice.iphone,
      preset: spec.preset,
      tiltDegrees: rtl ? 4 : -4,
    );
  }

  void _drawCoverImage(Canvas canvas, ui.Image image, Rect dst) {
    final imgRatio = image.width / image.height;
    final dstRatio = dst.width / dst.height;
    Rect src;
    if (imgRatio > dstRatio) {
      final cropW = image.height * dstRatio;
      src = Rect.fromLTWH((image.width - cropW) / 2, 0, cropW, image.height.toDouble());
    } else {
      final cropH = image.width / dstRatio;
      src = Rect.fromLTWH(0, (image.height - cropH) / 2, image.width.toDouble(), cropH);
    }
    canvas.drawImageRect(image, src, dst, Paint()..filterQuality = FilterQuality.high);
  }

  Future<(ui.Image, ScreenSource)> _loadScreenOrSample(
    StudioSceneId scene,
    StudioLanguage locale,
    StudioPreset preset,
  ) async {
    final (bytes, source) = await storage.loadScreenBytes(
      scene: scene,
      locale: locale,
      preset: preset,
    );
    if (bytes != null) {
      final codec = await ui.instantiateImageCodec(bytes);
      final frame = await codec.getNextFrame();
      codec.dispose();
      return (frame.image, source);
    }
    final sample = await _renderSampleScreen(scene, preset);
    return (sample, ScreenSource.sample);
  }

  Future<ui.Image> _renderSampleScreen(StudioSceneId scene, StudioPreset preset) async {
    final w = preset.viewport.width.round();
    final h = preset.viewport.height.round();
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);

    // Dark editor mock background
    canvas.drawRect(Rect.fromLTWH(0, 0, w.toDouble(), h.toDouble()), Paint()..color = const Color(0xFF141824));
    // Top bar
    canvas.drawRect(Rect.fromLTWH(0, 0, w.toDouble(), 52), Paint()..color = const Color(0xFF1C2233));

    final tplName = switch (scene) {
      StudioSceneId.drawing => 'floating_watchtower_64',
      StudioSceneId.rig => 'simple_hero_32x32',
      StudioSceneId.effects => 'magical_campfire',
      StudioSceneId.animation => 'trail_scout_walk_cycle_8_frames',
      StudioSceneId.filters => 'midnight_ramen_shop',
      StudioSceneId.materials => 'paladin_knight',
      StudioSceneId.export => 'dragon_boss',
    };
    final tpl = await StudioTemplateLoader.load(tplName);
    if (tpl != null) {
      final img = await tpl.toUiImage();
      final box = math.min(w, h) * 0.62;
      final dst = Rect.fromCenter(center: Offset(w / 2, h / 2), width: box, height: box);
      canvas.drawRect(dst.inflate(12), Paint()..color = const Color(0xFF20263A));
      canvas.drawImageRect(
        img,
        Rect.fromLTWH(0, 0, img.width.toDouble(), img.height.toDouble()),
        dst,
        Paint()..filterQuality = FilterQuality.none,
      );
      img.dispose();
    }

    // Clear SAMPLE watermark pill
    final label = TextPainter(
      text: TextSpan(
        text: 'SAMPLE · ${scene.label.toUpperCase()}',
        style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w800),
      ),
      textDirection: ui.TextDirection.ltr,
    )..layout();
    final pill = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(w / 2, h - 42),
        width: label.width + 24,
        height: 28,
      ),
      const Radius.circular(14),
    );
    canvas.drawRRect(pill, Paint()..color = scene.color.withValues(alpha: 0.25));
    canvas.drawRRect(
      pill,
      Paint()
        ..color = scene.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
    label.paint(canvas, Offset(w / 2 - label.width / 2, h - 42 - label.height / 2));

    final pic = recorder.endRecording();
    final out = await pic.toImage(w, h);
    pic.dispose();
    return out;
  }

  Future<ui.Image?> _loadLogo() async {
    if (_logoCache != null) return _logoCache;
    try {
      final data = await rootBundle.load('assets/images/logo_cat.png');
      final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
      final frame = await codec.getNextFrame();
      codec.dispose();
      _logoCache = frame.image;
      return _logoCache;
    } catch (_) {
      return null;
    }
  }
}
