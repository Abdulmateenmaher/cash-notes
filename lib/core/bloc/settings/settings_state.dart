// core/bloc/settings/settings_state.dart

import 'package:equatable/equatable.dart';
import '../../constants/calendars.dart';

abstract class SettingsState extends Equatable {
  const SettingsState();

  @override
  List<Object?> get props => [];
}

class SettingsInitial extends SettingsState {}

class SettingsLoading extends SettingsState {}

class SettingsLoaded extends SettingsState {
  final CalendarType calendarType;
  final String currency;
  final String language;
  final bool autoBackupEnabled; // Added this line

  const SettingsLoaded({
    required this.calendarType,
    required this.currency,
    required this.language,
    required this.autoBackupEnabled, // Added this line
  });

  @override
  List<Object?> get props =>
      [calendarType, currency, language, autoBackupEnabled]; // Updated props

  SettingsLoaded copyWith({
    CalendarType? calendarType,
    String? currency,
    String? language,
    bool? autoBackupEnabled, // Added this line
  }) {
    return SettingsLoaded(
      calendarType: calendarType ?? this.calendarType,
      currency: currency ?? this.currency,
      language: language ?? this.language,
      autoBackupEnabled:
          autoBackupEnabled ?? this.autoBackupEnabled, // Added this line
    );
  }
}

class SettingsError extends SettingsState {
  final String message;

  const SettingsError(this.message);

  @override
  List<Object?> get props => [message];
}
