import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemePreferences {
  final SharedPreferencesAsync _preferences;

  ThemePreferences({SharedPreferencesAsync? preferences})
      : _preferences = preferences ?? SharedPreferencesAsync();

  static const String themeKey = 'theme_mode';

  Future<ThemeMode> loadTheme() async {
    final String? savedTheme = await _preferences.getString(themeKey);

    if (savedTheme == 'light') {
      return ThemeMode.light;
    }

    return ThemeMode.dark;
  }

  Future<void> saveTheme(ThemeMode themeMode) async {
    final String value = themeMode == ThemeMode.light ? 'light' : 'dark';

    await _preferences.setString(themeKey, value);
  }
}
