enum CalendarType {
  gregorian,
  shamsi,
  qamari; // Consolidated from qamari

  String get displayName {
    switch (this) {
      case CalendarType.gregorian:
        return 'Gregorian';
      case CalendarType.shamsi:
        return 'Shamsi (Solar)';
      case CalendarType.qamari:
        return 'Hijri (Lunar)'; // Updated from Qamari
        // TODO: Handle this case.
        throw UnimplementedError();
    }
  }
}

class CalendarConstants {
  static const Map<CalendarType, String> calendarNames = {
    CalendarType.gregorian: 'Gregorian',
    CalendarType.shamsi: 'Shamsi (Solar)',
    CalendarType.qamari: 'Hijri (Lunar)', // Updated from Qamari
  };

  static const List<String> shamsiMonths = [
    'حمل',
    'ثور',
    'جوزا',
    'سرطان',
    'اسد',
    'سنبله',
    'میزان',
    'عقرب',
    'قوس',
    'جدی',
    'دلو',
    'حوت'
  ];

  // Renamed from qamariMonths to hijriMonths
  static const List<String> hijriMonths = [
    'محرم',
    'صفر',
    'ربیع الاول',
    'ربیع الثانی',
    'جمادی الاول',
    'جمادی الثانی',
    'رجب',
    'شعبان',
    'رمضان',
    'شوال',
    'ذی القعده',
    'ذی الحجه'
  ];

  static const List<String> gregorianMonths = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December'
  ];
}
