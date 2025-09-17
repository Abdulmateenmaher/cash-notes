import 'package:cash_notes/features/settings/data/datasources/settings_local_data_source.dart';
import 'package:cash_notes/features/settings/domain/repositories/settings_repository.dart';
import 'package:flutter/material.dart';

class SettingsRepositoryImpl implements SettingsRepository {
  final SettingsLocalDataSource localDataSource;

  SettingsRepositoryImpl({required this.localDataSource});

  @override
  Future<ThemeMode> getThemeMode() {
    return localDataSource.getThemeMode();
  }

  @override
  Future<void> setThemeMode(ThemeMode themeMode) {
    return localDataSource.setThemeMode(themeMode);
  }
}
