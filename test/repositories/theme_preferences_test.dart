import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:southsea_cinema/repositories/theme_preferences.dart';

void main() {
  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  test('Defaults to dark mode', () async {
    final ThemePreferences preferences = ThemePreferences();

    final ThemeMode result = await preferences.loadTheme();

    expect(result, ThemeMode.dark);
  });

  test('Saves and loads light mode', () async {
    final ThemePreferences preferences = ThemePreferences();

    await preferences.saveTheme(ThemeMode.light);

    expect(await preferences.loadTheme(), ThemeMode.light);

    final SharedPreferencesAsync stored = SharedPreferencesAsync();
    expect(
      await stored.getString(ThemePreferences.themeKey),
      'light',
    );
  });

  test('Saves and loads dark mode', () async {
    final ThemePreferences preferences = ThemePreferences();

    await preferences.saveTheme(ThemeMode.dark);

    expect(await preferences.loadTheme(), ThemeMode.dark);

    final SharedPreferencesAsync stored = SharedPreferencesAsync();
    expect(
      await stored.getString(ThemePreferences.themeKey),
      'dark',
    );
  });

  test('Unknown saved value defaults to dark mode', () async {
    final SharedPreferencesAsync stored = SharedPreferencesAsync();

    await stored.setString(
      ThemePreferences.themeKey,
      'unknown',
    );

    final ThemePreferences preferences = ThemePreferences();

    expect(await preferences.loadTheme(), ThemeMode.dark);
  });
}
