import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cash_notes/core/services/settings_service.dart';

class ThemeCubit extends Cubit<ThemeMode> {
  ThemeCubit() : super(ThemeMode.system);

  void loadTheme() async {
    try {
      final theme = await SettingsService.getTheme();
      emit(theme);
    } catch (e) {
      emit(ThemeMode.system);
    }
  }

  void toggleTheme(bool isDarkMode) {
    final newTheme = isDarkMode ? ThemeMode.dark : ThemeMode.light;
    SettingsService.setTheme(newTheme);
    emit(newTheme);
  }

  void changeTheme(ThemeMode themeMode) {
    SettingsService.setTheme(themeMode);
    emit(themeMode);
  }

  void setSystemTheme() {
    SettingsService.setTheme(ThemeMode.system);
    emit(ThemeMode.system);
  }
}
