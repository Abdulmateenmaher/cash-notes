// core/bloc/settings/settings_bloc.dart

import 'package:flutter_bloc/flutter_bloc.dart';
import '../../constants/calendars.dart';
import '../../database/settings_database_helper.dart';
import '../../database/database_manager.dart';
import 'settings_event.dart';
import 'settings_state.dart';

class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  SettingsBloc() : super(SettingsInitial()) {
    on<LoadSettings>(_onLoadSettings);
    on<UpdateCalendarType>(_onUpdateCalendarType);
    on<UpdateCurrency>(_onUpdateCurrency);
    on<UpdateLanguage>(_onUpdateLanguage);
    on<UpdateAutoBackup>(_onUpdateAutoBackup); // Register the new event handler
  }

  Future<void> _onLoadSettings(
      LoadSettings event, Emitter<SettingsState> emit) async {
    try {
      emit(SettingsLoading());

      // Load existing settings
      final calendarString =
          await DatabaseManager().settingsDatabaseHelper.getSetting('calendar') ?? 'shamsi';
      final calendarType = CalendarType.values.firstWhere(
        (e) => e.toString().split('.').last == calendarString,
        orElse: () => CalendarType.shamsi,
      );
      final currency =
          await DatabaseManager().settingsDatabaseHelper.getSetting('currency') ?? 'AFN';
      final language =
          await DatabaseManager().settingsDatabaseHelper.getSetting('language') ?? 'en';

      // Load new setting for auto-backup
      final autoBackupString =
          await DatabaseManager().settingsDatabaseHelper.getSetting('autoBackup') ?? 'false';
      final autoBackupEnabled = autoBackupString == 'true';

      emit(SettingsLoaded(
        calendarType: calendarType,
        currency: currency,
        language: language,
        autoBackupEnabled: autoBackupEnabled, // Pass the loaded value
      ));
    } catch (e) {
      emit(SettingsError('Failed to load settings: $e'));
    }
  }

  Future<void> _onUpdateCalendarType(
      UpdateCalendarType event, Emitter<SettingsState> emit) async {
    try {
      await DatabaseManager().settingsDatabaseHelper.setSetting(
          'calendar', event.calendarType.toString().split('.').last);

      if (state is SettingsLoaded) {
        emit((state as SettingsLoaded)
            .copyWith(calendarType: event.calendarType));
      }
    } catch (e) {
      emit(SettingsError('Failed to update calendar type: $e'));
    }
  }

  Future<void> _onUpdateCurrency(
      UpdateCurrency event, Emitter<SettingsState> emit) async {
    try {
      await DatabaseManager().settingsDatabaseHelper.setSetting('currency', event.currency);

      if (state is SettingsLoaded) {
        emit((state as SettingsLoaded).copyWith(currency: event.currency));
      }
    } catch (e) {
      emit(SettingsError('Failed to update currency: $e'));
    }
  }

  Future<void> _onUpdateLanguage(
      UpdateLanguage event, Emitter<SettingsState> emit) async {
    try {
      await DatabaseManager().settingsDatabaseHelper.setSetting('language', event.language);

      if (state is SettingsLoaded) {
        emit((state as SettingsLoaded).copyWith(language: event.language));
      }
    } catch (e) {
      emit(SettingsError('Failed to update language: $e'));
    }
  }

  // Add the handler for the new event
  Future<void> _onUpdateAutoBackup(
      UpdateAutoBackup event, Emitter<SettingsState> emit) async {
    try {
      // Save the new value to the database
      await DatabaseManager().settingsDatabaseHelper
          .setSetting('autoBackup', event.isEnabled.toString());

      if (state is SettingsLoaded) {
        // Emit the updated state
        emit((state as SettingsLoaded)
            .copyWith(autoBackupEnabled: event.isEnabled));
      }
    } catch (e) {
      emit(SettingsError('Failed to update auto-backup setting: $e'));
    }
  }
}
