import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/material.dart';
import '../constants/calendars.dart';
import '../database/database_helper.dart';

class SettingsService {
  static const String _currencyKey = 'currency';
  static const String _calendarKey = 'calendar';
  static const String _languageKey = 'language';


  static Future<String> getCurrency() async {
    final currency = await DatabaseHelper.instance.getSetting('currency');
    return currency ?? 'AFN';
  }

  static Future<void> setCurrency(String currency) async {
    await DatabaseHelper.instance.setSetting('currency', currency);
  }

  static Future<CalendarType> getCalendar() async {
    final calendarString = await DatabaseHelper.instance.getSetting('calendar') ?? 'shamsi';
    return CalendarType.values.firstWhere(
      (e) => e.toString().split('.').last == calendarString,
      orElse: () => CalendarType.shamsi,
    );
  }

  static Future<void> setCalendar(CalendarType calendar) async {
    await DatabaseHelper.instance.setSetting('calendar', calendar.toString().split('.').last);
  }

  static Future<String> getLanguage() async {
    final language = await DatabaseHelper.instance.getSetting('language');
    return language ?? 'en';
  }

  static Future<void> setLanguage(String language) async {
    await DatabaseHelper.instance.setSetting('language', language);
  }

  static Future<ThemeMode> getTheme() async {
    final themeString = await DatabaseHelper.instance.getSetting('theme') ?? 'system';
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
    await DatabaseHelper.instance.setSetting('theme', theme.toString().split('.').last);
  }
}
