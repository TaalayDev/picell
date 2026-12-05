import 'dart:typed_data';
import 'dart:ui';

import 'package:image/image.dart' as img;

/// A named palette of colors (built-in preset or user-saved).
class NamedPalette {
  const NamedPalette({
    required this.id,
    required this.name,
    required this.colors,
    this.isBuiltIn = false,
  });

  final String id;
  final String name;
  final List<Color> colors;
  final bool isBuiltIn;

  NamedPalette copyWith({String? name, List<Color>? colors}) => NamedPalette(
        id: id,
        name: name ?? this.name,
        colors: colors ?? this.colors,
        isBuiltIn: isBuiltIn,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'colors': [for (final c in colors) c.toARGB32()],
      };

  factory NamedPalette.fromJson(Map<String, dynamic> json) {
    final raw = json['colors'];
    final list = <Color>[];
    if (raw is List) {
      for (final item in raw) {
        if (item is int) list.add(Color(item));
      }
    }
    return NamedPalette(
      id: (json['id'] as String?) ?? '',
      name: (json['name'] as String?) ?? 'Custom',
      colors: list,
    );
  }
}

/// Curated pixel-art palettes and `.gpl` / `.hex` / `.pal` / PNG codecs.
abstract final class PaletteService {
  static const List<NamedPalette> builtInPresets = [
    NamedPalette(
      id: 'preset_pico8',
      name: 'PICO-8',
      isBuiltIn: true,
      colors: [
        Color(0xFF000000), Color(0xFF1D2B53), Color(0xFF7E2553), Color(0xFF008751),
        Color(0xFFAB5236), Color(0xFF5F574F), Color(0xFFC2C3C7), Color(0xFFFFF1E8),
        Color(0xFFFF004D), Color(0xFFFFA300), Color(0xFFFFEC27), Color(0xFF00E436),
        Color(0xFF29ADFF), Color(0xFF83769C), Color(0xFFFF77A8), Color(0xFFFFCCAA),
      ],
    ),
    NamedPalette(
      id: 'preset_sweetie16',
      name: 'Sweetie 16',
      isBuiltIn: true,
      colors: [
        Color(0xFF1A1C2C), Color(0xFF5D275D), Color(0xFFB13E53), Color(0xFFEF7D57),
        Color(0xFFFFCD75), Color(0xFFA7F070), Color(0xFF38B764), Color(0xFF257179),
        Color(0xFF29366F), Color(0xFF3B5DC9), Color(0xFF41A6F6), Color(0xFF73EFF7),
        Color(0xFFF4F4F4), Color(0xFF94B0C2), Color(0xFF566C86), Color(0xFF333C57),
      ],
    ),
    NamedPalette(
      id: 'preset_endesga32',
      name: 'Endesga 32',
      isBuiltIn: true,
      colors: [
        Color(0xFFBE4A2F), Color(0xFFD77643), Color(0xFFEAD4AA), Color(0xFFE4A672),
        Color(0xFFB86F50), Color(0xFF733E39), Color(0xFF3E2731), Color(0xFFA22633),
        Color(0xFFE43B44), Color(0xFFF77622), Color(0xFFFEAE34), Color(0xFFFEE761),
        Color(0xFF63C74D), Color(0xFF3E8948), Color(0xFF265C42), Color(0xFF193C3E),
        Color(0xFF124E89), Color(0xFF0099DB), Color(0xFF2CE8F5), Color(0xFFFFFFFF),
        Color(0xFFC0CBDC), Color(0xFF8B9BB4), Color(0xFF5A6988), Color(0xFF3A4466),
        Color(0xFF262B44), Color(0xFF181425), Color(0xFFFF0044), Color(0xFF68386C),
        Color(0xFFB55088), Color(0xFFF6757A), Color(0xFFE8B796), Color(0xFFC28569),
      ],
    ),
    NamedPalette(
      id: 'preset_gameboy',
      name: 'GameBoy',
      isBuiltIn: true,
      colors: [
        Color(0xFF0F380F),
        Color(0xFF306230),
        Color(0xFF8BAC0F),
        Color(0xFF9BBC0F),
      ],
    ),
    NamedPalette(
      id: 'preset_nes',
      name: 'NES Classic',
      isBuiltIn: true,
      colors: [
        Color(0xFF000000), Color(0xFFFCF8FC), Color(0xFFF8F8F8), Color(0xFFBCBCBC),
        Color(0xFF7C7C7C), Color(0xFFA4E4FC), Color(0xFF3CBCFC), Color(0xFF0078F8),
        Color(0xFF0000FC), Color(0xFFB8B8F8), Color(0xFF6888FC), Color(0xFF0058F8),
        Color(0xFF0000BC), Color(0xFFD8B8F8), Color(0xFF9878F8), Color(0xFF6844FC),
        Color(0xFF4428BC), Color(0xFFF8B8F8), Color(0xFFF878F8), Color(0xFFD800CC),
        Color(0xFF940084), Color(0xFFF8A4C0), Color(0xFFF85898), Color(0xFFE40058),
        Color(0xFFA80020), Color(0xFFF0D0B0), Color(0xFFF87858), Color(0xFFF83800),
        Color(0xFFA81000), Color(0xFFFCE0A8), Color(0xFFFCA044), Color(0xFFE45C10),
        Color(0xFF881400), Color(0xFFF8D878), Color(0xFFF8B800), Color(0xFFAC7C00),
        Color(0xFF503000), Color(0xFFD8F878), Color(0xFFB8F818), Color(0xFF00B800),
        Color(0xFF007800), Color(0xFFB8F8B8), Color(0xFF58D854), Color(0xFF00A800),
        Color(0xFF006800), Color(0xFFB8F8D8), Color(0xFF58F898), Color(0xFF00A844),
        Color(0xFF005800), Color(0xFF00FCFC), Color(0xFF00E8D8), Color(0xFF008888),
        Color(0xFF004058), Color(0xFFF8D8F8), Color(0xFF787878), Color(0xFF000000),
      ],
    ),
  ];

  /// Parses `.gpl` (GIMP/Aseprite), `.pal` (JASC-PAL), or `.hex` (Lospec) text.
  static List<Color> parsePaletteText(String content) {
    final trimmed = content.trim();
    if (trimmed.isEmpty) return const [];
    if (trimmed.startsWith('GIMP Palette')) {
      return parseGpl(trimmed);
    }
    if (trimmed.startsWith('JASC-PAL')) {
      return parseJascPal(trimmed);
    }
    return parseHex(trimmed);
  }

  /// Parses GIMP/Aseprite `.gpl` palette format.
  static List<Color> parseGpl(String content) {
    final colors = <Color>[];
    final rgbPattern = RegExp(r'^\s*(\d{1,3})\s+(\d{1,3})\s+(\d{1,3})\b');
    for (final line in content.split(RegExp(r'\r?\n'))) {
      final t = line.trim();
      if (t.isEmpty ||
          t.startsWith('#') ||
          t.startsWith('GIMP') ||
          t.startsWith('Name:') ||
          t.startsWith('Columns:')) {
        continue;
      }
      final match = rgbPattern.firstMatch(t);
      if (match != null) {
        final r = int.parse(match.group(1)!).clamp(0, 255);
        final g = int.parse(match.group(2)!).clamp(0, 255);
        final b = int.parse(match.group(3)!).clamp(0, 255);
        colors.add(Color.fromARGB(255, r, g, b));
      }
    }
    return colors;
  }

  /// Serializes a palette into standard GIMP/Aseprite `.gpl` text.
  static String encodeGpl(String name, List<Color> colors) {
    final buf = StringBuffer()
      ..writeln('GIMP Palette')
      ..writeln('Name: $name')
      ..writeln('Columns: 7')
      ..writeln('#');
    for (final c in colors) {
      final r = (c.r * 255).round().clamp(0, 255);
      final g = (c.g * 255).round().clamp(0, 255);
      final b = (c.b * 255).round().clamp(0, 255);
      final hex = c.toARGB32().toRadixString(16).padLeft(8, '0').toUpperCase().substring(2);
      buf.writeln('${r.toString().padLeft(3)} ${g.toString().padLeft(3)} ${b.toString().padLeft(3)}\t#$hex');
    }
    return buf.toString();
  }

  /// Parses JASC-PAL `.pal` format.
  static List<Color> parseJascPal(String content) {
    final lines = content.split(RegExp(r'\r?\n')).map((l) => l.trim()).where((l) => l.isNotEmpty).toList();
    if (lines.length < 4 || lines[0] != 'JASC-PAL') return const [];
    final colors = <Color>[];
    final rgbPattern = RegExp(r'^(\d{1,3})\s+(\d{1,3})\s+(\d{1,3})$');
    for (var i = 3; i < lines.length; i++) {
      final match = rgbPattern.firstMatch(lines[i]);
      if (match != null) {
        final r = int.parse(match.group(1)!).clamp(0, 255);
        final g = int.parse(match.group(2)!).clamp(0, 255);
        final b = int.parse(match.group(3)!).clamp(0, 255);
        colors.add(Color.fromARGB(255, r, g, b));
      }
    }
    return colors;
  }

  /// Parses Lospec `.hex` format (one `#RRGGBB` or `RRGGBB` per line).
  static List<Color> parseHex(String content) {
    final colors = <Color>[];
    final hexPattern = RegExp(r'#?([0-9a-fA-F]{6})\b');
    for (final line in content.split(RegExp(r'\r?\n'))) {
      final t = line.trim();
      if (t.isEmpty || t.startsWith('//') || t.startsWith(';')) continue;
      final match = hexPattern.firstMatch(t);
      if (match != null) {
        final rgb = int.parse(match.group(1)!, radix: 16);
        colors.add(Color(0xFF000000 | rgb));
      }
    }
    return colors;
  }

  /// Serializes a palette into Lospec `.hex` format.
  static String encodeHex(List<Color> colors) {
    final buf = StringBuffer();
    for (final c in colors) {
      buf.writeln(c.toARGB32().toRadixString(16).padLeft(8, '0').toLowerCase().substring(2));
    }
    return buf.toString();
  }

  /// Extracts unique opaque colors from PNG image bytes (e.g., Lospec PNG strips).
  static List<Color> parsePngBytes(Uint8List bytes, {int maxColors = 64}) {
    final decoded = img.decodeImage(bytes);
    if (decoded == null) return const [];
    final seen = <int>{};
    final result = <Color>[];
    for (var y = 0; y < decoded.height; y++) {
      for (var x = 0; x < decoded.width; x++) {
        final pixel = decoded.getPixel(x, y);
        if (pixel.a.toInt() == 0) continue;
        final argb = Color.fromARGB(
          255,
          pixel.r.toInt().clamp(0, 255),
          pixel.g.toInt().clamp(0, 255),
          pixel.b.toInt().clamp(0, 255),
        ).toARGB32();
        if (seen.add(argb)) {
          result.add(Color(argb));
          if (result.length >= maxColors) return result;
        }
      }
    }
    return result;
  }

  /// Extracts unique opaque colors from a pixel buffer, ordered by frequency.
  static List<Color> extractFromPixels(Uint32List pixels, {int maxColors = 64}) {
    final counts = <int, int>{};
    for (final argb in pixels) {
      if (((argb >> 24) & 0xFF) == 0) continue;
      final opaque = 0xFF000000 | (argb & 0x00FFFFFF);
      counts[opaque] = (counts[opaque] ?? 0) + 1;
    }
    final sorted = counts.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    return [for (final e in sorted.take(maxColors)) Color(e.key)];
  }

  /// Replaces pixels matching [fromArgb] (within [tolerance] 0..255 per channel)
  /// with [toArgb], returning the updated buffer and replaced count.
  static ({Uint32List pixels, int replaced}) replaceColorInPixels(
    Uint32List pixels,
    int fromArgb,
    int toArgb, {
    int tolerance = 0,
  }) {
    final out = Uint32List.fromList(pixels);
    final fa = (fromArgb >> 24) & 0xFF;
    final fr = (fromArgb >> 16) & 0xFF;
    final fg = (fromArgb >> 8) & 0xFF;
    final fb = fromArgb & 0xFF;
    var replaced = 0;

    for (var i = 0; i < out.length; i++) {
      final px = out[i];
      if (tolerance == 0) {
        if (px == fromArgb) {
          out[i] = toArgb;
          replaced++;
        }
      } else {
        final a = (px >> 24) & 0xFF;
        final r = (px >> 16) & 0xFF;
        final g = (px >> 8) & 0xFF;
        final b = px & 0xFF;
        if ((a - fa).abs() <= tolerance &&
            (r - fr).abs() <= tolerance &&
            (g - fg).abs() <= tolerance &&
            (b - fb).abs() <= tolerance) {
          out[i] = toArgb;
          replaced++;
        }
      }
    }
    return (pixels: out, replaced: replaced);
  }
}
