import 'dart:convert';

import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../data/storage/local_storage.dart';
import 'providers.dart';

const _kShortcutProfileKey = 'editor_shortcut_profile_v1';
const _kShortcutOverridesKey = 'editor_shortcut_overrides_v1';

/// Built-in keyboard shortcut profiles.
enum ShortcutProfile {
  picell('Picell'),
  aseprite('Aseprite'),
  photoshop('Photoshop');

  const ShortcutProfile(this.label);
  final String label;
}

/// Persisted shortcut profile + per-action custom key overrides.
class ShortcutBindingsState {
  const ShortcutBindingsState({
    this.profile = ShortcutProfile.picell,
    this.overrides = const {},
  });

  final ShortcutProfile profile;
  final Map<String, String> overrides;

  /// Effective key label for an action ID (e.g. `'tool.pencil'`).
  String keyFor(String actionId) {
    return overrides[actionId] ?? _defaultsFor(profile)[actionId] ?? '';
  }

  static Map<String, String> _defaultsFor(ShortcutProfile profile) => switch (profile) {
        ShortcutProfile.picell => const {
            'tool.pencil': 'B',
            'tool.eraser': 'E',
            'tool.fill': 'G',
            'tool.eyedropper': 'I',
            'tool.select': 'M',
            'tool.lasso': 'Q',
            'tool.line': 'L',
            'tool.rectangle': 'R',
            'tool.circle': 'O',
            'tool.move': 'H',
          },
        ShortcutProfile.aseprite => const {
            'tool.pencil': 'B',
            'tool.eraser': 'E',
            'tool.fill': 'G',
            'tool.eyedropper': 'I',
            'tool.select': 'M',
            'tool.lasso': 'Q',
            'tool.line': 'L',
            'tool.rectangle': 'U',
            'tool.circle': 'Shift+U',
            'tool.move': 'V',
          },
        ShortcutProfile.photoshop => const {
            'tool.pencil': 'B',
            'tool.eraser': 'E',
            'tool.fill': 'G',
            'tool.eyedropper': 'I',
            'tool.select': 'M',
            'tool.lasso': 'L',
            'tool.line': 'U',
            'tool.rectangle': 'U',
            'tool.circle': 'Shift+U',
            'tool.move': 'V',
          },
      };

  ShortcutBindingsState copyWith({
    ShortcutProfile? profile,
    Map<String, String>? overrides,
  }) =>
      ShortcutBindingsState(
        profile: profile ?? this.profile,
        overrides: overrides ?? this.overrides,
      );
}

class ShortcutBindingsNotifier extends StateNotifier<ShortcutBindingsState> {
  ShortcutBindingsNotifier(this._storage) : super(_load(_storage));

  final LocalStorage _storage;

  static ShortcutBindingsState _load(LocalStorage storage) {
    final profileIdx = storage.getInt(_kShortcutProfileKey) ?? 0;
    final profile = ShortcutProfile.values[profileIdx.clamp(0, ShortcutProfile.values.length - 1)];
    final raw = storage.getString(_kShortcutOverridesKey);
    var overrides = const <String, String>{};
    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is Map) {
          overrides = {
            for (final entry in decoded.entries)
              if (entry.key is String && entry.value is String) entry.key as String: entry.value as String,
          };
        }
      } catch (_) {}
    }
    return ShortcutBindingsState(profile: profile, overrides: overrides);
  }

  void _persist() {
    _storage.setInt(_kShortcutProfileKey, state.profile.index);
    _storage.setString(_kShortcutOverridesKey, jsonEncode(state.overrides));
  }

  void setProfile(ShortcutProfile profile) {
    state = state.copyWith(profile: profile, overrides: const {});
    _persist();
  }

  void setBinding(String actionId, String keyLabel) {
    state = state.copyWith(overrides: {...state.overrides, actionId: keyLabel});
    _persist();
  }

  void resetAll() {
    state = const ShortcutBindingsState();
    _persist();
  }
}

final shortcutBindingsProvider =
    StateNotifierProvider<ShortcutBindingsNotifier, ShortcutBindingsState>((ref) {
  return ShortcutBindingsNotifier(ref.read(localStorageProvider));
});
