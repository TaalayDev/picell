import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import '../models/studio_models.dart';
import '../render/studio_renderer.dart';
import '../render/studio_text.dart';

enum CheckLevel { error, warning }

class StudioCheckIssue {
  const StudioCheckIssue(this.level, this.message);
  final CheckLevel level;
  final String message;
}

const double kMinHeadlineShare = 0.028;
const double kMinSubtitleShare = 0.0105;

class StudioChecks {
  static List<StudioCheckIssue> evaluate({
    required ShotSpec spec,
    required ShotCopy englishCopy,
    required RenderedShot rendered,
  }) {
    final issues = <StudioCheckIssue>[];
    final copy = spec.copy;
    final isFullscreen = spec.style.layout == PortraitLayoutId.fullscreen;

    // Source checks
    if (spec.style.layout != PortraitLayoutId.art) {
      if (rendered.source == ScreenSource.sample) {
        issues.add(
          const StudioCheckIssue(
            CheckLevel.warning,
            'Using sample layout — click Auto-Capture or import a real app screen.',
          ),
        );
      } else if (rendered.source == ScreenSource.english) {
        issues.add(
          const StudioCheckIssue(
            CheckLevel.warning,
            'Using English screen fallback for this locale.',
          ),
        );
      }
      if (rendered.source != ScreenSource.sample && rendered.sourceWidth < spec.preset.width * 0.6) {
        issues.add(
          StudioCheckIssue(
            CheckLevel.warning,
            'Source width (${rendered.sourceWidth}px) is below 60% of output (${spec.preset.width}px).',
          ),
        );
      }
    }

    if (isFullscreen) return issues;

    // Copy checks
    if (spec.locale != StudioLanguage.en) {
      if (copy.headline.trim().isNotEmpty &&
          stripMarkup(copy.headline) == stripMarkup(englishCopy.headline)) {
        issues.add(
          const StudioCheckIssue(
            CheckLevel.warning,
            'Headline is identical to English; it may be untranslated.',
          ),
        );
      }
      if (copy.subtitle.trim().isNotEmpty && copy.subtitle == englishCopy.subtitle) {
        issues.add(
          const StudioCheckIssue(
            CheckLevel.warning,
            'Supporting line is identical to English; it may be untranslated.',
          ),
        );
      }
    }
    if (hasUnbalancedMarkup(copy.headline)) {
      issues.add(
        const StudioCheckIssue(
          CheckLevel.warning,
          'Headline has an unmatched * accent marker.',
        ),
      );
    }
    if ((copy.badge?.length ?? 0) > kMaxBadgeLength) {
      issues.add(
        const StudioCheckIssue(
          CheckLevel.warning,
          'Badge is longer than $kMaxBadgeLength characters.',
        ),
      );
    }

    // Layout & size checks
    final designH = spec.preset.height / spec.preset.width * 1000.0;
    for (final box in rendered.report.text) {
      if (box.w < 1) continue;
      if (box.overflowed) {
        issues.add(
          StudioCheckIssue(
            CheckLevel.error,
            '${box.role == TextBoxRole.headline ? 'Headline' : 'Supporting line'} overflows its container.',
          ),
        );
      }
      final share = box.fontSize / designH;
      if (box.role == TextBoxRole.headline && share < kMinHeadlineShare) {
        issues.add(
          StudioCheckIssue(
            CheckLevel.warning,
            'Headline shrank to ${(share * 100).toStringAsFixed(1)}% of height; shorten for search results.',
          ),
        );
      }
      if (box.role == TextBoxRole.subtitle && share < kMinSubtitleShare) {
        issues.add(
          StudioCheckIssue(
            CheckLevel.warning,
            'Supporting line shrank to ${(share * 100).toStringAsFixed(1)}% of height.',
          ),
        );
      }
    }

    // WCAG contrast against median backdrop luminance
    final bgRgba = rendered.backdropRgba;
    if (bgRgba != null) {
      for (final box in rendered.report.text) {
        if (box.role == TextBoxRole.badge || box.w < 1) continue;
        final bgLum = _medianLuminance(bgRgba, rendered.width, rendered.height, box, rendered.scale);
        final fgLum = _colorLuminance(box.color);
        final ratio = (math.max(fgLum, bgLum) + 0.05) / (math.min(fgLum, bgLum) + 0.05);
        final minRatio = box.role == TextBoxRole.headline ? 3.0 : 4.5;
        if (ratio < minRatio) {
          issues.add(
            StudioCheckIssue(
              CheckLevel.warning,
              '${box.role == TextBoxRole.headline ? 'Headline' : 'Supporting line'} contrast is '
              '${ratio.toStringAsFixed(1)}:1 (needs ${minRatio.toStringAsFixed(1)}:1).',
            ),
          );
        }
      }
    }

    return issues;
  }

  static double _colorLuminance(Color c) {
    double lin(double v) => v <= 0.03928 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
    return 0.2126 * lin(c.r) + 0.7152 * lin(c.g) + 0.0722 * lin(c.b);
  }

  static double _medianLuminance(
    Uint8List rgba,
    int imgW,
    int imgH,
    TextBoxReport box,
    double scale,
  ) {
    final x0 = (box.x * scale).floor().clamp(0, imgW - 1);
    final y0 = (box.y * scale).floor().clamp(0, imgH - 1);
    final x1 = ((box.x + box.w) * scale).ceil().clamp(x0 + 1, imgW);
    final y1 = ((box.y + box.h) * scale).ceil().clamp(y0 + 1, imgH);
    final step = math.max(1, math.min(x1 - x0, y1 - y0) ~/ 20);
    final vals = <double>[];
    for (var y = y0; y < y1; y += step) {
      for (var x = x0; x < x1; x += step) {
        final i = (y * imgW + x) * 4;
        if (i + 2 >= rgba.length) continue;
        vals.add(_colorLuminance(Color.fromARGB(255, rgba[i], rgba[i + 1], rgba[i + 2])));
      }
    }
    if (vals.isEmpty) return 0;
    vals.sort();
    return vals[vals.length ~/ 2];
  }
}
