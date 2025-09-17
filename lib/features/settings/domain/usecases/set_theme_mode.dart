import 'package:cash_notes/features/settings/domain/repositories/settings_repository.dart';
import 'package:flutter/material.dart';

class SetThemeMode {
  final SettingsRepository repository;

  SetThemeMode(this.repository);

  Future<void> call(ThemeMode themeMode) {
    return repository.setThemeMode(themeMode);
  }
}
