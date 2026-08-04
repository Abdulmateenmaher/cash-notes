// core/bloc/settings/settings_event.dart

import 'package:equatable/equatable.dart';
import '../../constants/calendars.dart';

abstract class SettingsEvent extends Equatable {
  const SettingsEvent();

  @override
  List<Object?> get props => [];
}

class LoadSettings extends SettingsEvent {}

class UpdateCalendarType extends SettingsEvent {
  final CalendarType calendarType;

  const UpdateCalendarType(this.calendarType);

  @override
  List<Object?> get props => [calendarType];
}

class UpdateCurrency extends SettingsEvent {
  final String currency;

  const UpdateCurrency(this.currency);

  @override
  List<Object?> get props => [currency];
}

class UpdateLanguage extends SettingsEvent {
  final String language;

  const UpdateLanguage(this.language);

  @override
  List<Object?> get props => [language];
}

// Added this new event for the backup switch
class UpdateAutoBackup extends SettingsEvent {
  final bool isEnabled;

  const UpdateAutoBackup(this.isEnabled);

  @override
  List<Object?> get props => [isEnabled];
}
