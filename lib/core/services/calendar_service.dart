import 'package:hijri/hijri_calendar.dart';
import 'package:shamsi_date/shamsi_date.dart';
import 'package:cash_notes/core/constants/calendars.dart'; // Added import

class CalendarService {
  static String formatDate(DateTime date, CalendarType calendarType) {
    switch (calendarType) {
      case CalendarType.shamsi:
        return _toShamsi(date);
      case CalendarType.qamari:
        return _toHijri(date);
      default:
        return '${date.year}/${_twoDigits(date.month)}/${_twoDigits(date.day)}';
    }
  }

  static String formatDateSync(DateTime date, CalendarType calendarType) {
    return formatDate(date, calendarType);
  }

  static String _twoDigits(int n) {
    if (n >= 10) return '$n';
    return '0$n';
  }

  static String _toShamsi(DateTime gregorian) {
    try {
      final jalali = Jalali.fromDateTime(gregorian);
      final monthIndex = (jalali.month - 1).clamp(0, 11);
      // Use CalendarConstants from the imported file
      return '${jalali.day} ${CalendarConstants.shamsiMonths[monthIndex]} ${jalali.year}';
    } catch (e) {
      return '${gregorian.year}/${_twoDigits(gregorian.month)}/${_twoDigits(gregorian.day)}';
    }
  }

  static String _toHijri(DateTime gregorian) {
    try {
      final hijri = HijriCalendar.fromDate(gregorian);
      final monthIndex = (hijri.hMonth - 1).clamp(0, 11);
      // Use CalendarConstants from the imported file
      return '${hijri.hDay} ${CalendarConstants.hijriMonths[monthIndex]} ${hijri.hYear}';
    } catch (e) {
      return '${gregorian.year}/${_twoDigits(gregorian.month)}/${_twoDigits(gregorian.day)}';
    }
  }

  static DateTime convertToGregorian(
      DateTime userDate, CalendarType calendarType) {
    switch (calendarType) {
      case CalendarType.shamsi:
        return _shamsiToGregorian(userDate);
      case CalendarType.qamari:
        return _hijriToGregorian(userDate);
      default:
        return userDate;
    }
  }

  static DateTime _shamsiToGregorian(DateTime shamsiDate) {
    try {
      final jalali = Jalali(shamsiDate.year, shamsiDate.month, shamsiDate.day);
      return jalali.toDateTime();
    } catch (e) {
      return DateTime.now();
    }
  }

  static DateTime _hijriToGregorian(DateTime hijriDate) {
    try {
      final hijri = HijriCalendar();
      hijri.hYear = hijriDate.year;
      hijri.hMonth = hijriDate.month;
      hijri.hDay = hijriDate.day;
      return DateTime(hijri.hYear, hijri.hMonth, hijri.hDay);
    } catch (e) {
      return DateTime.now();
    }
  }

  static DateTime parseDate(String dateString, CalendarType calendarType) {
    try {
      switch (calendarType) {
        case CalendarType.shamsi:
          return _parseShamsiDate(dateString);
        case CalendarType.qamari:
          return _parseHijriDate(dateString);
        default:
          try {
            return DateTime.parse(dateString);
          } catch (e) {
            final parts = dateString.split('/');
            if (parts.length == 3) {
              return DateTime(
                int.parse(parts[0]),
                int.parse(parts[1]),
                int.parse(parts[2]),
              );
            }
            throw const FormatException('Invalid date format');
          }
      }
    } catch (e) {
      return DateTime.now();
    }
  }

  static DateTime _parseShamsiDate(String dateString) {
    try {
      final parts = dateString.split(' ');
      if (parts.length >= 3) {
        final day = int.tryParse(parts[0]) ?? 1;
        final monthName = parts[1];
        final year = int.tryParse(parts[2]) ?? 1400;

        final monthIndex = CalendarConstants.shamsiMonths.indexOf(monthName);
        if (monthIndex == -1) {
          throw const FormatException('Invalid month name');
        }

        final jalali = Jalali(year, monthIndex + 1, day);
        return jalali.toDateTime();
      }
      throw const FormatException('Invalid date format');
    } catch (e) {
      return DateTime.now();
    }
  }

  static DateTime _parseHijriDate(String dateString) {
    try {
      final parts = dateString.split(' ');
      if (parts.length >= 3) {
        final day = int.tryParse(parts[0]) ?? 1;
        final monthName = parts[1];
        final year = int.tryParse(parts[2]) ?? 1440;

        final monthIndex = CalendarConstants.hijriMonths.indexOf(monthName);
        if (monthIndex == -1) {
          throw const FormatException('Invalid month name');
        }

        final hijri = HijriCalendar();
        hijri.hYear = year;
        hijri.hMonth = monthIndex + 1;
        hijri.hDay = day;
        return DateTime(hijri.hYear, hijri.hMonth, hijri.hDay);
      }
      throw const FormatException('Invalid date format');
    } catch (e) {
      return DateTime.now();
    }
  }

  static Map<String, int> gregorianToShamsi(DateTime gregorian) {
    try {
      final jalali = Jalali.fromDateTime(gregorian);
      return {'year': jalali.year, 'month': jalali.month, 'day': jalali.day};
    } catch (e) {
      return {
        'year': gregorian.year,
        'month': gregorian.month,
        'day': gregorian.day
      };
    }
  }

  static Map<String, int> gregorianToHijri(DateTime gregorian) {
    try {
      final hijri = HijriCalendar.fromDate(gregorian);
      return {'year': hijri.hYear, 'month': hijri.hMonth, 'day': hijri.hDay};
    } catch (e) {
      return {
        'year': gregorian.year,
        'month': gregorian.month,
        'day': gregorian.day
      };
    }
  }

  static DateTime shamsiToGregorian(int year, int month, int day) {
    try {
      final jalali = Jalali(year, month, day);
      return jalali.toDateTime();
    } catch (e) {
      return DateTime.now();
    }
  }

  static DateTime hijriToGregorian(int year, int month, int day) {
    try {
      final hijri = HijriCalendar();
      hijri.hYear = year;
      hijri.hMonth = month;
      hijri.hDay = day;
      return DateTime(hijri.hYear, hijri.hMonth, hijri.hDay);
    } catch (e) {
      return DateTime.now();
    }
  }
}
