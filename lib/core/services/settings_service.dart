import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/material.dart';
import '../constants/calendars.dart';
import '../database/settings_database_helper.dart';
import '../database/database_manager.dart';

class SettingsService {
  static const String _currencyKey = 'currency';
  static const String _calendarKey = 'calendar';
  static const String _languageKey = 'language';
  static const String _complianceExportKey = 'complianceExport';
  static const String _encryptedExportKey = 'encryptedExport';
  static const String _includeAuditTrailKey = 'includeAuditTrail';
  static const String _requireExportApprovalKey = 'requireExportApproval';
  static const String _exportFormatKey = 'exportFormat';
  static const String _dataRangeKey = 'dataRange';
  static const String _autoExportKey = 'autoExport';
  static const String _autoExportScheduleKey = 'autoExportSchedule';
  static const String _exportDestinationKey = 'exportDestination';


  static Future<String> getCurrency() async {
    final currency = await DatabaseManager().settingsDatabaseHelper.getSetting('currency');
    return currency ?? 'AFN';
  }

  static Future<void> setCurrency(String currency) async {
    await DatabaseManager().settingsDatabaseHelper.setSetting('currency', currency);
  }

  static Future<CalendarType> getCalendar() async {
    final calendarString = await DatabaseManager().settingsDatabaseHelper.getSetting('calendar') ?? 'shamsi';
    return CalendarType.values.firstWhere(
      (e) => e.toString().split('.').last == calendarString,
      orElse: () => CalendarType.shamsi,
    );
  }

  static Future<void> setCalendar(CalendarType calendar) async {
    await DatabaseManager().settingsDatabaseHelper.setSetting('calendar', calendar.toString().split('.').last);
  }

  static Future<String> getLanguage() async {
    final language = await DatabaseManager().settingsDatabaseHelper.getSetting('language');
    return language ?? 'en';
  }

  static Future<void> setLanguage(String language) async {
    await DatabaseManager().settingsDatabaseHelper.setSetting('language', language);
  }

  static Future<ThemeMode> getTheme() async {
    final themeString = await DatabaseManager().settingsDatabaseHelper.getSetting('theme') ?? 'system';
    switch (themeString) {
      case 'dark':
        return ThemeMode.dark;
      case 'light':
        return ThemeMode.light;
      default:
        return ThemeMode.system;
    }
  }

  static Future<void> setTheme(ThemeMode theme) async {
    await DatabaseManager().settingsDatabaseHelper.setSetting('theme', theme.toString().split('.').last);
  }
  
  // Export Settings Methods
  static Future<bool> getComplianceExport() async {
    final setting = await DatabaseManager().settingsDatabaseHelper.getSetting(_complianceExportKey);
    return setting == 'true';
  }
  
  static Future<void> setComplianceExport(bool value) async {
    await DatabaseManager().settingsDatabaseHelper.setSetting(_complianceExportKey, value.toString());
  }
  
  static Future<bool> getEncryptedExport() async {
    final setting = await DatabaseManager().settingsDatabaseHelper.getSetting(_encryptedExportKey);
    return setting == 'true';
  }
  
  static Future<void> setEncryptedExport(bool value) async {
    await DatabaseManager().settingsDatabaseHelper.setSetting(_encryptedExportKey, value.toString());
  }
  
  static Future<bool> getIncludeAuditTrail() async {
    final setting = await DatabaseManager().settingsDatabaseHelper.getSetting(_includeAuditTrailKey);
    return setting == 'true';
  }
  
  static Future<void> setIncludeAuditTrail(bool value) async {
    await DatabaseManager().settingsDatabaseHelper.setSetting(_includeAuditTrailKey, value.toString());
  }
  
  static Future<bool> getRequireExportApproval() async {
    final setting = await DatabaseManager().settingsDatabaseHelper.getSetting(_requireExportApprovalKey);
    return setting == 'true';
  }
  
  static Future<void> setRequireExportApproval(bool value) async {
    await DatabaseManager().settingsDatabaseHelper.setSetting(_requireExportApprovalKey, value.toString());
  }
  
  static Future<String> getExportFormat() async {
    final setting = await DatabaseManager().settingsDatabaseHelper.getSetting(_exportFormatKey);
    return setting ?? 'pdf';
  }
  
  static Future<void> setExportFormat(String format) async {
    await DatabaseManager().settingsDatabaseHelper.setSetting(_exportFormatKey, format);
  }
  
  static Future<String> getDataRange() async {
    final setting = await DatabaseManager().settingsDatabaseHelper.getSetting(_dataRangeKey);
    return setting ?? 'all';
  }
  
  static Future<void> setDataRange(String range) async {
    await DatabaseManager().settingsDatabaseHelper.setSetting(_dataRangeKey, range);
  }
  
  static Future<bool> getAutoExport() async {
    final setting = await DatabaseManager().settingsDatabaseHelper.getSetting(_autoExportKey);
    return setting == 'true';
  }
  
  static Future<void> setAutoExport(bool enabled) async {
    await DatabaseManager().settingsDatabaseHelper.setSetting(_autoExportKey, enabled.toString());
  }
  
  static Future<String> getAutoExportSchedule() async {
    final setting = await DatabaseManager().settingsDatabaseHelper.getSetting(_autoExportScheduleKey);
    return setting ?? 'monthly';
  }
  
  static Future<void> setAutoExportSchedule(String schedule) async {
    await DatabaseManager().settingsDatabaseHelper.setSetting(_autoExportScheduleKey, schedule);
  }
  
  static Future<String> getExportDestination() async {
    final setting = await DatabaseManager().settingsDatabaseHelper.getSetting(_exportDestinationKey);
    return setting ?? 'downloads';
  }
  
  static Future<void> setExportDestination(String destination) async {
    await DatabaseManager().settingsDatabaseHelper.setSetting(_exportDestinationKey, destination);
  }
}
