import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeModeRepository {
  final SharedPreferencesAsync _preferences = SharedPreferencesAsync();

  static const String prefThemeMode = 'theme_mode';

  Future<ThemeMode> loadThemeMode() async {
    final Map<String, Object?> preferences = await _preferences.getAll(
      allowList: <String>{prefThemeMode},
    );
    final Object? savedThemeMode = preferences[prefThemeMode];

    return switch (savedThemeMode) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.dark,
    };
  }

  Future<void> saveThemeMode(ThemeMode themeMode) async {
    final String savedThemeMode = switch (themeMode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => throw ArgumentError.value(
          themeMode,
          'themeMode',
          'Only light and dark themes can be saved.',
        ),
    };

    await _preferences.setString(
      prefThemeMode,
      savedThemeMode,
    );
  }
}

final ThemeModeRepository themeModeRepository = ThemeModeRepository();
