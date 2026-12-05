import 'dart:convert';
import 'dart:ui';

import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../data/storage/local_storage.dart';
import '../pixel/services/palette_service.dart';
import 'providers.dart';

const _kSavedPalettesKey = 'editor_saved_palettes_v1';
const kDefaultCustomPaletteId = 'user_custom_default';

/// Persistent named user palettes backed by [LocalStorage].
class SavedPalettesNotifier extends StateNotifier<List<NamedPalette>> {
  SavedPalettesNotifier(this._storage) : super(_load(_storage));

  final LocalStorage _storage;

  static List<NamedPalette> _load(LocalStorage storage) {
    final raw = storage.getString(_kSavedPalettesKey);
    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is List) {
          final parsed = [
            for (final item in decoded)
              if (item is Map<String, dynamic>) NamedPalette.fromJson(item),
          ];
          if (parsed.isNotEmpty) return parsed;
        }
      } catch (_) {}
    }
    return const [
      NamedPalette(id: kDefaultCustomPaletteId, name: 'Custom', colors: []),
    ];
  }

  void _persist() {
    _storage.setString(
      _kSavedPalettesKey,
      jsonEncode([for (final p in state) p.toJson()]),
    );
  }

  NamedPalette createPalette(String name, List<Color> colors) {
    final trimmed = name.trim().isEmpty ? 'Palette ${state.length + 1}' : name.trim();
    final id = 'user_${DateTime.now().microsecondsSinceEpoch}';
    final palette = NamedPalette(
      id: id,
      name: trimmed,
      colors: List<Color>.unmodifiable(colors),
    );
    state = [...state, palette];
    _persist();
    return palette;
  }

  void deletePalette(String id) {
    if (id == kDefaultCustomPaletteId) return;
    state = [for (final p in state) if (p.id != id) p];
    _persist();
  }

  void addColor(String paletteId, Color color) {
    final targetArgb = color.toARGB32();
    state = [
      for (final p in state)
        if (p.id == paletteId && !p.colors.any((c) => c.toARGB32() == targetArgb))
          p.copyWith(colors: [...p.colors, color])
        else
          p,
    ];
    _persist();
  }

  void removeColorAt(String paletteId, int index) {
    state = [
      for (final p in state)
        if (p.id == paletteId && index >= 0 && index < p.colors.length)
          p.copyWith(colors: [
            for (var i = 0; i < p.colors.length; i++)
              if (i != index) p.colors[i],
          ])
        else
          p,
    ];
    _persist();
  }

  NamedPalette? importFromText(String name, String text) {
    final colors = PaletteService.parsePaletteText(text);
    if (colors.isEmpty) return null;
    return createPalette(name, colors);
  }
}

final savedPalettesProvider =
    StateNotifierProvider<SavedPalettesNotifier, List<NamedPalette>>((ref) {
  return SavedPalettesNotifier(ref.read(localStorageProvider));
});
