import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract class SettingsLocalDataSource {
  Future<ThemeMode> getThemeMode();
  Future<void> setThemeMode(ThemeMode themeMode);
}

class SettingsLocalDataSourceImpl implements SettingsLocalDataSource {
  final SharedPreferences sharedPreferences;
  static const String _themeModeKey = 'themeMode';

  SettingsLocalDataSourceImpl({required this.sharedPreferences});

  @override
  Future<ThemeMode> getThemeMode() async {
    final themeString = sharedPreferences.getString(_themeModeKey);
    if (themeString == 'ThemeMode.dark') {
      return ThemeMode.dark;
    } else if (themeString == 'ThemeMode.light') {
      return ThemeMode.light;
    }
    return ThemeMode.system; // Default to system theme
  }

  @override
  Future<void> setThemeMode(ThemeMode themeMode) async {
    await sharedPreferences.setString(_themeModeKey, themeMode.toString());
  }
}
