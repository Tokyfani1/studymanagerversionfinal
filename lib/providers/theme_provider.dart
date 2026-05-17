import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

final themeModeProvider = StateNotifierProvider<ThemeModeNotifier, ThemeMode>((ref) {
  return ThemeModeNotifier();
});

class ThemeModeNotifier extends StateNotifier<ThemeMode> {
  final Box _settingsBox;

  ThemeModeNotifier()
      : _settingsBox = Hive.box('settings'),
        super(ThemeMode.system) {
    _loadThemeMode();
  }

  void _loadThemeMode() {
    final themeModeIndex = _settingsBox.get('themeMode', defaultValue: 0);
    state = ThemeMode.values[themeModeIndex];
  }

  void toggleTheme() {
    final nextIndex = (state.index + 1) % ThemeMode.values.length;
    state = ThemeMode.values[nextIndex];
    _settingsBox.put('themeMode', nextIndex);
  }

  void setThemeMode(ThemeMode mode) {
    state = mode;
    _settingsBox.put('themeMode', mode.index);
  }
}