import 'package:flutter/material.dart';
import '../constants/calendars.dart';
import 'calendar_service.dart' hide CalendarType;
import 'settings_service.dart';

class DatePickerService {
  static Future<DateTime?> showCalendarAwareDatePicker({
    required BuildContext context,
    required DateTime initialDate,
    DateTime? firstDate,
    DateTime? lastDate,
  }) async {
    final calendarType = await SettingsService.getCalendar();

    if (calendarType == CalendarType.gregorian) {
      return await showDatePicker(
        context: context,
        initialDate: initialDate,
        firstDate: firstDate ?? DateTime(2000),
        lastDate: lastDate ?? DateTime(2101),
      );
    }

    // For non-Gregorian calendars, show date picker with calendar conversion
    return await _showCustomCalendarPicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate ?? DateTime(2000),
      lastDate: lastDate ?? DateTime(2101),
      calendarType: calendarType,
    );
  }

  static Future<DateTime?> _showCustomCalendarPicker({
    required BuildContext context,
    required DateTime initialDate,
    required DateTime firstDate,
    required DateTime lastDate,
    required CalendarType calendarType,
  }) async {
    // Show native date picker and convert display
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: lastDate,
      builder: (context, child) {
        return Directionality(
          textDirection: _getTextDirection(calendarType),
          child: child!,
        );
      },
    );

    return selectedDate;
  }

  static TextDirection _getTextDirection(CalendarType calendarType) {
    return (calendarType == CalendarType.shamsi ||
            calendarType == CalendarType.qamari)
        ? TextDirection.rtl
        : TextDirection.ltr;
  }
}
