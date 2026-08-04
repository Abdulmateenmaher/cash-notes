import 'package:cash_notes/core/widgets/date_picker_dialogs.dart'
    show showShamsiDatePickerDialog;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/settings/settings_bloc.dart';
import '../bloc/settings/settings_event.dart';
import '../bloc/settings/settings_state.dart';
import '../constants/calendars.dart';
import '../widgets/localized_date_text.dart';
import '../utils/date_converter.dart';

/// Example screen showing how to use the calendar system
class CalendarUsageExample extends StatefulWidget {
  const CalendarUsageExample({super.key});

  @override
  State<CalendarUsageExample> createState() => _CalendarUsageExampleState();
}

class _CalendarUsageExampleState extends State<CalendarUsageExample> {
  DateTime selectedDate = DateTime.now();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Calendar System Example'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Calendar Type Selector
            const Text('Select Calendar Type:',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            ...CalendarType.values.map((type) => RadioListTile<CalendarType>(
                  title: Text(type.displayName),
                  value: type,
                  groupValue: context.watch<SettingsBloc>().state
                          is SettingsLoaded
                      ? (context.watch<SettingsBloc>().state as SettingsLoaded)
                          .calendarType
                      : CalendarType.gregorian,
                  onChanged: (value) {
                    if (value != null) {
                      context
                          .read<SettingsBloc>()
                          .add(UpdateCalendarType(value));
                    }
                  },
                )),

            const SizedBox(height: 24),

            // Date Display
            const Text('Selected Date:',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('System Date: ${selectedDate.toIso8601String()}'),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Text('Localized: '),
                        LocalizedDateText(selectedDate,
                            style:
                                const TextStyle(fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Date Picker Button
            ElevatedButton.icon(
              onPressed: () async {
                // Get the current language from SettingsBloc
                final settingsState = context.read<SettingsBloc>().state;
                final language = (settingsState is SettingsLoaded)
                    ? settingsState.language
                    : "dari";

                // Show Shamsi adaptive date picker
                final picked = await showShamsiDatePickerDialog(
                  context,
                  initialDate: selectedDate,
                  language: language,
                );

                if (picked != null) {
                  setState(() => selectedDate = picked);
                }
              },
              icon: const Icon(Icons.calendar_today),
              label: const Text('Pick Date'),
            ),

            const SizedBox(height: 24),

            // Manual Date Conversion Examples
            const Text('Manual Conversion Examples:',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                        'Gregorian: ${DateConverter.formatDate(selectedDate, CalendarType.gregorian)}'),
                    Text(
                        'Shamsi: ${DateConverter.formatDate(selectedDate, CalendarType.shamsi)}'),
                    Text(
                        'Qamari: ${DateConverter.formatDate(selectedDate, CalendarType.qamari)}'),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Parse Date Example
            const Text('Parse Date Example:',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: () {
                // Example: Parse a Shamsi date string
                const shamsiDateString = '1402/12/15';
                final parsedDate = DateConverter.parseToSystemDate(
                    shamsiDateString, CalendarType.shamsi);

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                        'Parsed "$shamsiDateString" to: ${parsedDate.toIso8601String()}'),
                  ),
                );
              },
              child: const Text('Parse Shamsi Date "1402/12/15"'),
            ),
          ],
        ),
      ),
    );
  }
}
