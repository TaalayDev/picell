import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../models/studio_models.dart';

/// Draws phone, tablet, macOS, or frameless device chrome around a captured
/// screen image, preserving its aspect ratio without stretching.
class StudioDevices {
  static DeviceChoice resolveDevice(DeviceChoice choice, StudioPreset preset) {
    if (choice != DeviceChoice.auto) return choice;
    return switch (preset) {
      StudioPreset.iphone || StudioPreset.universal => DeviceChoice.iphone,
      StudioPreset.play => DeviceChoice.pixel,
      StudioPreset.ipad => DeviceChoice.ipad,
      StudioPreset.macos => DeviceChoice.none,
    };
  }

  /// Draws the device centered at [center] fitting within [maxWidth] x [maxHeight].
  /// Returns the screen rect in local design coordinates.
  static Rect drawFramedScreen({
    required Canvas canvas,
    required ui.Image screen,
    required Offset center,
    required double maxWidth,
    required double maxHeight,
    required DeviceChoice device,
    required StudioPreset preset,
    double tiltDegrees = 0,
    double opacity = 1.0,
    bool isMacWindow = false,
    Color? accentGlow,
  }) {
    final resolved = resolveDevice(device, preset);
    final imgAspect = screen.width / screen.height;

    final bezel = switch (resolved) {
      DeviceChoice.none => isMacWindow ? 0.0 : 0.0,
      DeviceChoice.ipad => 18.0,
      _ => 14.0,
    };
    final titleBarH = isMacWindow ? 34.0 : 0.0;
    final radius = switch (resolved) {
      DeviceChoice.none => isMacWindow ? 18.0 : 28.0,
      DeviceChoice.ipad => 34.0,
      DeviceChoice.pixel => 38.0,
      _ => 50.0,
    };

    var screenW = maxWidth - bezel * 2;
    var screenH = screenW / imgAspect;
    if (screenH + bezel * 2 + titleBarH > maxHeight) {
      screenH = maxHeight - bezel * 2 - titleBarH;
      screenW = screenH * imgAspect;
    }

    final outerW = screenW + bezel * 2;
    final outerH = screenH + bezel * 2 + titleBarH;
    final outerRect = Rect.fromCenter(center: center, width: outerW, height: outerH);
    final screenRect = Rect.fromLTWH(
      outerRect.left + bezel,
      outerRect.top + bezel + titleBarH,
      screenW,
      screenH,
    );

    canvas.save();
    if (tiltDegrees.abs() > 0.01) {
      canvas.translate(center.dx, center.dy);
      canvas.rotate(tiltDegrees * math.pi / 180.0);
      canvas.translate(-center.dx, -center.dy);
    }
    if (opacity < 0.999) {
      canvas.saveLayer(
        outerRect.inflate(80),
        Paint()..color = Colors.white.withValues(alpha: opacity),
      );
    }

    final outerRRect = RRect.fromRectAndRadius(outerRect, Radius.circular(radius));

    // Scene-matched ambient back-glow behind the hero device
    if (accentGlow != null && opacity >= 0.999) {
      final glowR = math.max(outerW, outerH) * 0.66;
      canvas.drawRect(
        Rect.fromCenter(center: center.translate(0, outerH * 0.04), width: glowR * 2, height: glowR * 2),
        Paint()
          ..shader = ui.Gradient.radial(
            center.translate(0, outerH * 0.04),
            glowR,
            [
              accentGlow.withValues(alpha: 0.26),
              accentGlow.withValues(alpha: 0.08),
              accentGlow.withValues(alpha: 0),
            ],
            const [0.0, 0.55, 1.0],
          ),
      );
    }

    // Two-stage elevation shadow (wide diffuse + tighter contact shadow)
    canvas.drawRRect(
      outerRRect.shift(const Offset(0, 28)),
      Paint()
        ..color = const Color(0xB8040310)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 44),
    );
    canvas.drawRRect(
      outerRRect.shift(const Offset(0, 10)),
      Paint()
        ..color = const Color(0x8C040310)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14),
    );

    if (isMacWindow) {
      // macOS window chrome
      canvas.drawRRect(outerRRect, Paint()..color = const Color(0xFF1E2233));
      final dotY = outerRect.top + titleBarH / 2;
      const dotColors = [Color(0xFFFF5F56), Color(0xFFFFBD2E), Color(0xFF27C93F)];
      for (var i = 0; i < 3; i++) {
        canvas.drawCircle(Offset(outerRect.left + 20 + i * 20, dotY), 6, Paint()..color = dotColors[i]);
      }
    } else if (resolved != DeviceChoice.none) {
      // Sculpted titanium/obsidian bezel body
      canvas.drawRRect(
        outerRRect,
        Paint()
          ..shader = ui.Gradient.linear(
            outerRect.topLeft,
            outerRect.bottomRight,
            const [Color(0xFF2B314D), Color(0xFF15192E), Color(0xFF0C0F1F), Color(0xFF1E243C)],
            const [0.0, 0.28, 0.75, 1.0],
          ),
      );
      canvas.drawRRect(
        outerRRect,
        Paint()
          ..shader = ui.Gradient.linear(
            outerRect.topLeft,
            outerRect.bottomRight,
            [
              (accentGlow ?? const Color(0xFFDCE8FF)).withValues(alpha: 0.58),
              const Color(0x52B4C4EB),
              const Color(0x3D414C70),
              const Color(0x6BC3D2F5),
            ],
            const [0.0, 0.32, 0.70, 1.0],
          )
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      );
    }

    // Screen image
    final innerRadius = math.max(8.0, radius - bezel * 0.7);
    final screenRRect = isMacWindow
        ? RRect.fromRectAndCorners(
            screenRect,
            bottomLeft: Radius.circular(radius),
            bottomRight: Radius.circular(radius),
          )
        : RRect.fromRectAndRadius(screenRect, Radius.circular(innerRadius));

    canvas.save();
    canvas.clipRRect(screenRRect);
    canvas.drawImageRect(
      screen,
      Rect.fromLTWH(0, 0, screen.width.toDouble(), screen.height.toDouble()),
      screenRect,
      Paint()..filterQuality = FilterQuality.high,
    );

    // Camera cutout for phone frames
    if (!isMacWindow && resolved == DeviceChoice.iphone) {
      final islandW = screenRect.width * 0.28;
      final islandH = math.max(14.0, screenRect.width * 0.068);
      final islandRect = RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(screenRect.center.dx, screenRect.top + islandH * 0.95),
          width: islandW,
          height: islandH,
        ),
        Radius.circular(islandH / 2),
      );
      canvas.drawRRect(islandRect, Paint()..color = const Color(0xFF0A0C14));
    } else if (!isMacWindow && resolved == DeviceChoice.pixel) {
      final holeR = math.max(6.0, screenRect.width * 0.024);
      canvas.drawCircle(
        Offset(screenRect.center.dx, screenRect.top + holeR * 2.2),
        holeR,
        Paint()..color = const Color(0xFF0A0C14),
      );
    }
    canvas.restore();

    if (resolved == DeviceChoice.none || isMacWindow) {
      canvas.drawRRect(
        outerRRect,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.18)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    }

    if (opacity < 0.999) {
      canvas.restore();
    }
    canvas.restore();

    return screenRect;
  }
}
