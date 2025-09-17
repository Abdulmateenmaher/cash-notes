import 'package:cash_notes/core/constants/calendars.dart';
import 'package:cash_notes/core/widgets/date_picker_dialogs.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shamsi_date/shamsi_date.dart';
import '../bloc/settings/settings_bloc.dart';
import '../bloc/settings/settings_state.dart';
import '../enums/calendar_type.dart';
import '../utils/date_converter.dart';
import '../localization/app_localizations.dart';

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
      default:
        return TextDirection.ltr;
    }
  }
}

/// Localized date input field that adapts to user's calendar preference
class LocalizedDateTextField extends StatefulWidget {
  final DateTime? initialDate;
  final String? labelText;
  final Icon? prefixIcon;
  final ValueChanged<DateTime>? onDateChanged;
  final String? Function(DateTime?)? validator;
  final InputDecoration? decoration;

  const LocalizedDateTextField({
    super.key,
    this.initialDate,
    this.labelText,
    this.prefixIcon,
    this.onDateChanged,
    this.validator,
    this.decoration,
  });

  @override
  State<LocalizedDateTextField> createState() => _LocalizedDateTextFieldState();
}

class _LocalizedDateTextFieldState extends State<LocalizedDateTextField> {
  late TextEditingController _controller;
  DateTime? _selectedDate;

  @override
  void initState() {
    super.initState();
    _selectedDate = widget.initialDate;
    _controller = TextEditingController();
    _updateController();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _updateController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _updateController() {
    if (_selectedDate != null) {
      final settingsState = context.read<SettingsBloc>().state;
      if (settingsState is SettingsLoaded) {
        _controller.text = DateConverter.formatDate(
            _selectedDate!, settingsState.calendarType);
      } else {
        _controller.text =
            DateConverter.formatDate(_selectedDate!, CalendarType.gregorian);
      }
    } else {
      _controller.clear();
    }
  }

  Future<void> _selectDate() async {
    final settingsState = context.read<SettingsBloc>().state;
    final language =
        (settingsState is SettingsLoaded) ? settingsState.language : "dari";

    final picked = await showShamsiDatePickerDialog(
      context,
      initialDate: _selectedDate,
      language: language,
    );

    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        _updateController();
      });
      widget.onDateChanged?.call(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<SettingsBloc, SettingsState>(
      listener: (context, state) {
        // Update display when calendar type changes
        _updateController();
      },
      child: TextFormField(
        controller: _controller,
        readOnly: true,
        onTap: _selectDate,
        decoration: widget.decoration ??
            InputDecoration(
              labelText: widget.labelText ?? 'Date',
              prefixIcon: widget.prefixIcon ?? const Icon(Icons.calendar_today),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
        validator: widget.validator != null
            ? (value) => widget.validator!(_selectedDate)
            : null,
      ),
    );
  }
}

/// Widget for date range selection
class AdaptiveDateRangeField extends StatefulWidget {
  final DateTimeRange? initialRange;
  final String? labelText;
  final ValueChanged<DateTimeRange?>? onRangeChanged;
  final InputDecoration? decoration;

  const AdaptiveDateRangeField({
    super.key,
    this.initialRange,
    this.labelText,
    this.onRangeChanged,
    this.decoration,
  });

  @override
  State<AdaptiveDateRangeField> createState() => _AdaptiveDateRangeFieldState();
}

class _AdaptiveDateRangeFieldState extends State<AdaptiveDateRangeField> {
  DateTimeRange? _selectedRange;

  @override
  void initState() {
    super.initState();
    _selectedRange = widget.initialRange;
  }

  Future<void> _selectRange() async {
    final picked = await showAdaptiveDateRangePicker(
      context,
      initialRange: _selectedRange,
    );

    if (picked != null) {
      setState(() {
        _selectedRange = picked;
      });
      widget.onRangeChanged?.call(picked);
    }
  }

  Widget _getRangeWidget() {
    if (_selectedRange == null) {
      return Text(
        AppLocalizations.of(context)?.translate('select_date_range') ??
            'Select date range',
        style: TextStyle(color: Colors.grey[600]),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.blue.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.blue.withOpacity(0.3)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.calendar_today, size: 16, color: Colors.blue),
                const SizedBox(width: 4),
                LocalizedDateText(
                  _selectedRange!.start,
                  style: const TextStyle(
                      color: Colors.blue, fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 8),
            child: Icon(Icons.arrow_forward, size: 16, color: Colors.grey),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.green.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.green.withOpacity(0.3)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.calendar_today, size: 16, color: Colors.green),
                const SizedBox(width: 4),
                LocalizedDateText(
                  _selectedRange!.end,
                  style: const TextStyle(
                      color: Colors.green, fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: _selectRange,
      child: InputDecorator(
        decoration: widget.decoration ??
            InputDecoration(
              labelText: widget.labelText ??
                  AppLocalizations.of(context)?.translate('date_range') ??
                  'Date Range',
              prefixIcon: const Icon(Icons.date_range),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
        child: _getRangeWidget(),
      ),
    );
  }
}

/// Extension method for easy date formatting
extension DateTimeExtension on DateTime {
  String toLocalizedString(CalendarType calendarType) {
    return DateConverter.formatDate(this, calendarType);
  }
}
