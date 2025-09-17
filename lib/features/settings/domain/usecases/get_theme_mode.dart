import 'package:cash_notes/features/settings/domain/repositories/settings_repository.dart';
import 'package:flutter/material.dart';

class GetThemeMode {
  final SettingsRepository repository;

  GetThemeMode(this.repository);

  Future<ThemeMode> call() {
    return repository.getThemeMode();
  }
}
