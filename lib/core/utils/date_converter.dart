import 'package:shamsi_date/shamsi_date.dart';
import 'package:hijri/hijri_calendar.dart';
import '../constants/calendars.dart';
import '../enums/calendar_type.dart';

class DateConverter {
  /// Formats a UTC DateTime from DB to localized string
  static String formatDate(DateTime systemDate, CalendarType calendarType) {
    try {
      switch (calendarType) {
        case CalendarType.gregorian:
          return '${systemDate.year}/${systemDate.month.toString().padLeft(2, '0')}/${systemDate.day.toString().padLeft(2, '0')}';
        case CalendarType.shamsi:
          final shamsi = Jalali.fromDateTime(systemDate);
          return '${shamsi.year}/${shamsi.month.toString().padLeft(2, '0')}/${shamsi.day.toString().padLeft(2, '0')}';
        case CalendarType.qamari:
          final hijri = HijriCalendar.fromDate(systemDate);
          return '${hijri.hYear}/${hijri.hMonth.toString().padLeft(2, '0')}/${hijri.hDay.toString().padLeft(2, '0')}';
        case CalendarType.qamari:
          // TODO: Handle this case.
          throw UnimplementedError();
      }
    } catch (e) {
      return '${systemDate.year}/${systemDate.month.toString().padLeft(2, '0')}/${systemDate.day.toString().padLeft(2, '0')}';
    }
  }

  /// Converts user input date string to UTC DateTime for storage
  static DateTime parseToSystemDate(
      String userInputDate, CalendarType sourceCalendar) {
    try {
      final parts = userInputDate.split('/');
      if (parts.length != 3) throw FormatException('Invalid date format');

      final year = int.parse(parts[0]);
      final month = int.parse(parts[1]);
      final day = int.parse(parts[2]);

      switch (sourceCalendar) {
        case CalendarType.gregorian:
          return DateTime(year, month, day).toUtc();
        case CalendarType.shamsi:
          final jalali = Jalali(year, month, day);
          return jalali.toDateTime().toUtc();
        case CalendarType.qamari:
          final hijri = HijriCalendar();
          hijri.hYear = year;
          hijri.hMonth = month;
          hijri.hDay = day;
          return hijri.hijriToGregorian(year, month, day).toUtc();
        case CalendarType.qamari:
          // TODO: Handle this case.
          throw UnimplementedError();
      }
    } catch (e) {
      return DateTime.now().toUtc();
    }
  }

  /// Returns date format pattern for calendar type
  static String getDatePattern(CalendarType type) {
    switch (type) {
      case CalendarType.gregorian:
        return 'yyyy/MM/dd';
      case CalendarType.shamsi:
        return 'yyyy/MM/dd';
      case CalendarType.qamari:
        return 'yyyy/MM/dd';
        // TODO: Handle this case.
        throw UnimplementedError();
    }
  }
}
