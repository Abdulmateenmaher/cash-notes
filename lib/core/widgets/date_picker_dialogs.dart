import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shamsi_date/shamsi_date.dart';
import '../bloc/settings/settings_bloc.dart';
import '../bloc/settings/settings_state.dart';
import '../localization/app_localizations.dart';
import 'localized_date_text.dart';

/// Shamsi date picker dialog
class ShamsiDatePickerDialog extends StatefulWidget {
  final int initialYear;
  final int initialMonth;
  final int initialDay;
  final String language;

  const ShamsiDatePickerDialog({
    super.key,
    required this.initialYear,
    required this.initialMonth,
    required this.initialDay,
    required this.language,
  });

  @override
  State<ShamsiDatePickerDialog> createState() => _ShamsiDatePickerDialogState();
}

class _ShamsiDatePickerDialogState extends State<ShamsiDatePickerDialog> {
  late int selectedYear;
  late int selectedMonth;
  late int selectedDay;

  final Map<String, List<String>> _monthNames = {
    'ps': [
      'وری',
      'غويی',
      'غبرګولی',
      'چنګاښ',
      'زمری',
      'وږی',
      'تله',
      'لړم',
      'لیندۍ',
      'مرغومی',
      'سلواغه',
      'کب'
    ],
    'en': [
      'Hamal',
      'Sawr',
      'Jawza',
      'Saratan',
      'Asad',
      'Sonbola',
      'Mizan',
      'Aqrab',
      'Qaws',
      'Jadi',
      'Dalwa',
      'Hoot'
    ],
    'da': [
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
    ],
  };

  @override
  void initState() {
    super.initState();
    selectedYear = widget.initialYear;
    selectedMonth = widget.initialMonth;
    selectedDay = widget.initialDay;
  }

  List<String> _getMonths() {
    print("-------------------------------------------------------------");
    print(widget.language);
    return _monthNames[widget.language] ?? _monthNames['da']!;
  }

  @override
  Widget build(BuildContext context) {
    final months = _getMonths();

    return AlertDialog(
      title: Text(AppLocalizations.of(context)?.translate('select_date') ??
          'Select Date'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Year
          DropdownButton<int>(
            value: selectedYear,
            isExpanded: true,
            items: List.generate(100, (i) {
              final year = 1350 + i;
              return DropdownMenuItem(
                value: year,
                child: Text(year.toString()),
              );
            }),
            onChanged: (val) {
              if (val != null) {
                setState(() => selectedYear = val);
              }
            },
          ),
          const SizedBox(height: 16),
          // Month
          DropdownButton<int>(
            value: selectedMonth,
            isExpanded: true,
            items: List.generate(months.length, (i) {
              return DropdownMenuItem(
                value: i + 1,
                child: Text(months[i]),
              );
            }),
            onChanged: (val) {
              if (val != null) {
                setState(() => selectedMonth = val);
              }
            },
          ),
          const SizedBox(height: 16),
          // Day
          DropdownButton<int>(
            value: selectedDay,
            isExpanded: true,
            items: List.generate(31, (i) {
              return DropdownMenuItem(
                value: i + 1,
                child: Text("${i + 1}"),
              );
            }),
            onChanged: (val) {
              if (val != null) {
                setState(() => selectedDay = val);
              }
            },
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(
              AppLocalizations.of(context)?.translate('cancel') ?? 'Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            final picked =
                Jalali(selectedYear, selectedMonth, selectedDay).toDateTime();
            Navigator.of(context).pop(picked);
          },
          child: Text(AppLocalizations.of(context)?.translate('ok') ?? 'OK'),
        ),
      ],
    );
  }
}

/// Helper function to show Shamsi date picker
Future<DateTime?> showShamsiDatePickerDialog(
  BuildContext context, {
  DateTime? initialDate,
  required String language,
}) {
  final systemDate = initialDate ?? DateTime.now();
  final shamsiDate = Jalali.fromDateTime(systemDate);

  return showDialog<DateTime>(
    context: context,
    builder: (context) => ShamsiDatePickerDialog(
      initialYear: shamsiDate.year,
      initialMonth: shamsiDate.month,
      initialDay: shamsiDate.day,
      language: language,
    ),
  ).then((result) {
    // Ensure we return a proper DateTime object
    if (result != null) {
      // Return the date without timezone conversion to preserve the intended date
      return DateTime(result.year, result.month, result.day);
    }
    return null;
  });
}

/// Adaptive date range picker dialog
class DateRangePickerDialog extends StatefulWidget {
  final DateTimeRange? initialRange;
  final DateTime? firstDate;
  final DateTime? lastDate;

  const DateRangePickerDialog({
    super.key,
    this.initialRange,
    this.firstDate,
    this.lastDate,
  });

  @override
  State<DateRangePickerDialog> createState() => _DateRangePickerDialogState();
}

class _DateRangePickerDialogState extends State<DateRangePickerDialog> {
  DateTime? _startDate;
  DateTime? _endDate;

  @override
  void initState() {
    super.initState();
    _startDate = widget.initialRange?.start;
    _endDate = widget.initialRange?.end;
  }

  Future<void> _selectStartDate() async {
    final settingsState = context.read<SettingsBloc>().state;
    final language =
        (settingsState is SettingsLoaded) ? settingsState.language : "dari";

    final picked = await showShamsiDatePickerDialog(
      context,
      initialDate:
          _startDate ?? DateTime.now().subtract(const Duration(days: 30)),
      language: language,
    );

    if (picked != null) {
      setState(() {
        _startDate = picked;

        // Ensure end date is not before start date
        if (_endDate != null && picked.isAfter(_endDate!)) {
          _endDate = picked;
        }
      });
    }
  }

  Future<void> _selectEndDate() async {
    final settingsState = context.read<SettingsBloc>().state;
    final language =
        (settingsState is SettingsLoaded) ? settingsState.language : "dari";

    final picked = await showShamsiDatePickerDialog(
      context,
      initialDate: _endDate ?? DateTime.now(),
      language: language,
    );

    if (picked != null) {
      setState(() {
        _endDate = picked;

        // Ensure start date is not after end date
        if (_startDate != null && picked.isBefore(_startDate!)) {
          _startDate = picked;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
          AppLocalizations.of(context)?.translate('select_date_range') ??
              'Select Date Range'),
      content: SizedBox(
        width: 300,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Card(
              child: ListTile(
                leading: const Icon(Icons.start, color: Colors.blue),
                title: Text(
                  AppLocalizations.of(context)?.translate('start_date') ??
                      'Start Date',
                ),
                subtitle: _startDate != null
                    ? LocalizedDateText(_startDate!)
                    : Text(
                        AppLocalizations.of(context)
                                ?.translate('select_start_date') ??
                            'Select start date',
                      ),
                onTap: _selectStartDate,
                trailing: const Icon(Icons.calendar_today),
              ),
            ),
            const SizedBox(height: 8),
            Card(
              child: ListTile(
                leading: const Icon(Icons.edit_note, color: Colors.green),
                title: Text(
                  AppLocalizations.of(context)?.translate('end_date') ??
                      'End Date',
                ),
                subtitle: _endDate != null
                    ? LocalizedDateText(_endDate!)
                    : Text(
                        AppLocalizations.of(context)
                                ?.translate('select_end_date') ??
                            'Select end date',
                      ),
                onTap: _selectEndDate,
                trailing: const Icon(Icons.calendar_today),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(
              AppLocalizations.of(context)?.translate('cancel') ?? 'Cancel'),
        ),
        TextButton(
          onPressed: _startDate != null && _endDate != null
              ? () => Navigator.pop(
                  context, DateTimeRange(start: _startDate!, end: _endDate!))
              : null,
          child: Text(AppLocalizations.of(context)?.translate('ok') ?? 'OK'),
        ),
      ],
    );
  }
}

/// Helper function to show adaptive date range picker
Future<DateTimeRange?> showAdaptiveDateRangePicker(
  BuildContext context, {
  DateTimeRange? initialRange,
  DateTime? firstDate,
  DateTime? lastDate,
}) async {
  return await showDialog<DateTimeRange>(
    context: context,
    builder: (context) => DateRangePickerDialog(
      initialRange: initialRange,
      firstDate: firstDate,
      lastDate: lastDate,
    ),
  );
}
