import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/settings/settings_bloc.dart';
import '../bloc/settings/settings_state.dart';
import '../constants/calendars.dart';
import '../enums/calendar_type.dart';
import '../utils/date_converter.dart';

/// Widget that displays dates in the user's preferred calendar format
class LocalizedDateText extends StatelessWidget {
  final DateTime systemDate;
  final TextStyle? style;
  final TextAlign? textAlign;

  const LocalizedDateText(
    this.systemDate, {
    super.key,
    this.style,
    this.textAlign,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SettingsBloc, SettingsState>(
      builder: (context, state) {
        if (state is SettingsLoaded) {
          final formattedDate =
              DateConverter.formatDate(systemDate, state.calendarType);
          return Text(
            formattedDate,
            style: style,
            textAlign: textAlign,
            textDirection: _getTextDirection(state.calendarType),
          );
        }

        // Fallback to Gregorian format
        final fallbackDate =
            DateConverter.formatDate(systemDate, CalendarType.gregorian);
        return Text(
          fallbackDate,
          style: style,
          textAlign: textAlign,
        );
      },
    );
  }

  TextDirection _getTextDirection(CalendarType calendarType) {
    switch (calendarType) {
      case CalendarType.shamsi:
      case CalendarType.qamari:
        return TextDirection.rtl;
      case CalendarType.gregorian:
        return TextDirection.ltr;
        throw UnimplementedError();
    }
  }
}

/// Extension method for easy date formatting
extension DateTimeExtension on DateTime {
  String toLocalizedString(CalendarType calendarType) {
    return DateConverter.formatDate(this, calendarType);
  }
}
