import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:picell/pixel/services/palette_service.dart';

void main() {
  group('PaletteService codecs', () {
    test('encodes and parses GIMP .gpl palettes round-trip', () {
      const sample = [Color(0xFF6FCF97), Color(0xFF1A1C2C), Color(0xFFFFFFFF)];
      final gpl = PaletteService.encodeGpl('Frog Palette', sample);
      expect(gpl, startsWith('GIMP Palette'));
      final parsed = PaletteService.parsePaletteText(gpl);
      expect(parsed, sample);
    });

    test('encodes and parses Lospec .hex palettes round-trip', () {
      const sample = [Color(0xFF8E80FF), Color(0xFF0F1115), Color(0xFF5FD39A)];
      final hex = PaletteService.encodeHex(sample);
      final parsed = PaletteService.parsePaletteText(hex);
      expect(parsed, sample);
    });

    test('parses JASC-PAL .pal palettes', () {
      const pal = 'JASC-PAL\n0100\n3\n255 0 0\n0 255 0\n0 0 255\n';
      final parsed = PaletteService.parsePaletteText(pal);
      expect(parsed, const [Color(0xFFFF0000), Color(0xFF00FF00), Color(0xFF0000FF)]);
    });

    test('extracts unique opaque colors from PNG strip bytes', () {
      final image = img.Image(width: 3, height: 1, numChannels: 4);
      image.setPixelRgba(0, 0, 255, 0, 0, 255);
      image.setPixelRgba(1, 0, 0, 255, 0, 255);
      image.setPixelRgba(2, 0, 0, 0, 255, 0); // transparent, ignored
      final png = Uint8List.fromList(img.encodePng(image));

      final parsed = PaletteService.parsePngBytes(png);
      expect(parsed, const [Color(0xFFFF0000), Color(0xFF00FF00)]);
    });

    test('extractFromPixels ignores transparent pixels and sorts by frequency', () {
      final pixels = Uint32List.fromList([
        0x00000000,
        0xFFFF0000,
        0xFF00FF00,
        0xFF00FF00,
        0xFF00FF00,
        0xFFFF0000,
      ]);
      final extracted = PaletteService.extractFromPixels(pixels);
      expect(extracted, const [Color(0xFF00FF00), Color(0xFFFF0000)]);
    });

    test('replaceColorInPixels supports exact and tolerance-based replacement', () {
      final pixels = Uint32List.fromList([0xFF102030, 0xFF122232, 0xFFFFFFFF]);
      final exact = PaletteService.replaceColorInPixels(pixels, 0xFF102030, 0xFF00FF00);
      expect(exact.replaced, 1);
      expect(exact.pixels, [0xFF00FF00, 0xFF122232, 0xFFFFFFFF]);

      final fuzzy = PaletteService.replaceColorInPixels(
        pixels,
        0xFF102030,
        0xFF00FF00,
        tolerance: 4,
      );
      expect(fuzzy.replaced, 2);
      expect(fuzzy.pixels, [0xFF00FF00, 0xFF00FF00, 0xFFFFFFFF]);
    });

    test('built-in presets are non-empty and uniquely identified', () {
      final ids = PaletteService.builtInPresets.map((p) => p.id).toSet();
      expect(ids.length, PaletteService.builtInPresets.length);
      for (final preset in PaletteService.builtInPresets) {
        expect(preset.colors, isNotEmpty);
        expect(preset.isBuiltIn, isTrue);
      }
    });
  });
}
