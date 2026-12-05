import 'dart:typed_data';
import 'dart:ui';

/// Indexed representation of a pixel buffer (`indices[i] == -1` means transparent).
class IndexedSpriteBuffer {
  const IndexedSpriteBuffer({
    required this.indices,
    required this.palette,
  });

  final Int32List indices;
  final List<Color> palette;

  /// Reconstructs an RGBA `Uint32List` from [indices] and [palette].
  Uint32List toRgbaPixels() {
    final out = Uint32List(indices.length);
    for (var i = 0; i < indices.length; i++) {
      final idx = indices[i];
      if (idx >= 0 && idx < palette.length) {
        out[i] = palette[idx].toARGB32();
      }
    }
    return out;
  }

  /// Returns a copy with [paletteIndex] swapped to [newColor].
  IndexedSpriteBuffer withSwappedEntry(int paletteIndex, Color newColor) {
    if (paletteIndex < 0 || paletteIndex >= palette.length) return this;
    final nextPalette = List<Color>.of(palette)..[paletteIndex] = newColor;
    return IndexedSpriteBuffer(indices: indices, palette: nextPalette);
  }
}

/// Indexed color quantization and live palette swapping utilities.
abstract final class IndexedColorService {
  /// Maps every opaque pixel in [pixels] to the nearest color in [palette].
  static IndexedSpriteBuffer quantizeToPalette(
    Uint32List pixels,
    List<Color> palette,
  ) {
    final indices = Int32List(pixels.length);
    if (palette.isEmpty) {
      indices.fillRange(0, indices.length, -1);
      return IndexedSpriteBuffer(indices: indices, palette: const []);
    }

    final paletteArgb = [for (final c in palette) c.toARGB32()];
    final cache = <int, int>{};

    for (var i = 0; i < pixels.length; i++) {
      final px = pixels[i];
      if (((px >> 24) & 0xFF) == 0) {
        indices[i] = -1;
        continue;
      }
      final opaque = 0xFF000000 | (px & 0x00FFFFFF);
      indices[i] = cache.putIfAbsent(opaque, () => _nearestIndex(opaque, paletteArgb));
    }

    return IndexedSpriteBuffer(
      indices: indices,
      palette: List<Color>.unmodifiable(palette),
    );
  }

  /// Live-remaps every pixel matching a color in [fromPalette] to the
  /// corresponding index in [toPalette] (classic indexed palette swap).
  static Uint32List remapPalette(
    Uint32List pixels,
    List<Color> fromPalette,
    List<Color> toPalette,
  ) {
    final map = <int, int>{};
    final count = fromPalette.length < toPalette.length ? fromPalette.length : toPalette.length;
    for (var i = 0; i < count; i++) {
      map[fromPalette[i].toARGB32() & 0x00FFFFFF] = toPalette[i].toARGB32() & 0x00FFFFFF;
    }

    final out = Uint32List(pixels.length);
    for (var i = 0; i < pixels.length; i++) {
      final px = pixels[i];
      final a = (px >> 24) & 0xFF;
      if (a == 0) continue;
      final rgb = px & 0x00FFFFFF;
      final mapped = map[rgb];
      out[i] = mapped != null ? (a << 24) | mapped : px;
    }
    return out;
  }

  static int _nearestIndex(int argb, List<int> paletteArgb) {
    final r = (argb >> 16) & 0xFF;
    final g = (argb >> 8) & 0xFF;
    final b = argb & 0xFF;
    var bestIdx = 0;
    var bestDist = 1 << 30;

    for (var i = 0; i < paletteArgb.length; i++) {
      final p = paletteArgb[i];
      final dr = r - ((p >> 16) & 0xFF);
      final dg = g - ((p >> 8) & 0xFF);
      final db = b - (p & 0xFF);
      final dist = dr * dr + dg * dg + db * db;
      if (dist < bestDist) {
        bestDist = dist;
        bestIdx = i;
        if (dist == 0) break;
      }
    }
    return bestIdx;
  }
}
