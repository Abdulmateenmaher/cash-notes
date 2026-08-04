import 'package:cash_notes/core/widgets/date_picker_dialogs.dart';
import 'package:flutter/material.dart';
import 'package:cash_notes/core/localization/app_localizations.dart';
import 'package:cash_notes/core/widgets/localized_date_text.dart';

enum FilterType { day, week, month, year, all, custom }

class ExpenseFilterWidget extends StatefulWidget {
  final Function(FilterType, DateTimeRange?) onFilterChanged;

  const ExpenseFilterWidget({
    super.key,
    required this.onFilterChanged,
  });

  @override
  State<ExpenseFilterWidget> createState() => _ExpenseFilterWidgetState();
}

class _ExpenseFilterWidgetState extends State<ExpenseFilterWidget> {
  FilterType _selectedFilter = FilterType.all;
  DateTimeRange? _customRange;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppLocalizations.of(context)?.translate('filter_by_time') ??
                  'Filter by Time',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: [
                _buildFilterChip(
                    AppLocalizations.of(context)?.translate('today') ?? 'Today',
                    FilterType.day),
                _buildFilterChip(
                    AppLocalizations.of(context)?.translate('week') ?? 'Week',
                    FilterType.week),
                _buildFilterChip(
                    AppLocalizations.of(context)?.translate('month') ?? 'Month',
                    FilterType.month),
                _buildFilterChip(
                    AppLocalizations.of(context)?.translate('year') ?? 'Year',
                    FilterType.year),
                _buildFilterChip(
                    AppLocalizations.of(context)?.translate('all') ?? 'All',
                    FilterType.all),
                _buildFilterChip(
                    AppLocalizations.of(context)?.translate('custom') ??
                        'Custom',
                    FilterType.custom),
              ],
            ),
            if (_selectedFilter == FilterType.custom) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => _selectCustomRange(context),
                      child: Text(_customRange == null
                          ? (AppLocalizations.of(context)
                                  ?.translate('select_range') ??
                              'Select Range')
                          : 'Range Selected'),
                    ),
                  ),
                ],
              ),
              if (_customRange != null) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.start, size: 14, color: Colors.blue),
                          const SizedBox(width: 4),
                          Text(AppLocalizations.of(context)
                                  ?.translate('date_from') ??
                              'From: '),
                          LocalizedDateText(_customRange!.start,
                              style: const TextStyle(color: Colors.blue)),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.edit_note, size: 14, color: Colors.green),
                          const SizedBox(width: 4),
                          Text(AppLocalizations.of(context)
                                  ?.translate('date_to') ??
                              'To: '),
                          LocalizedDateText(_customRange!.end,
                              style: const TextStyle(color: Colors.green)),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip(String label, FilterType type) {
    return FilterChip(
      label: Text(label),
      selected: _selectedFilter == type,
      onSelected: (selected) {
        if (selected) {
          setState(() {
            _selectedFilter = type;
          });
          widget.onFilterChanged(type, _customRange);
        }
      },
    );
  }

  Future<void> _selectCustomRange(BuildContext context) async {
    final range = await showAdaptiveDateRangePicker(
      context,
      initialRange: _customRange,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (range != null) {
      setState(() {
        _customRange = range;
      });
      widget.onFilterChanged(FilterType.custom, range);
    }
  }
}
