import 'package:cash_notes/core/constants/calendars.dart';
import 'package:cash_notes/core/constants/currencies.dart';
import 'package:cash_notes/core/database/database_manager.dart';
import 'package:cash_notes/core/services/calendar_service.dart' hide CalendarType;
import 'package:cash_notes/features/income/domain/entities/income_entity.dart';
import 'package:cash_notes/features/income/presentation/bloc/income_event.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cash_notes/core/localization/app_localizations.dart';
import 'package:cash_notes/core/services/calendar_service.dart' hide CalendarType;
import 'package:cash_notes/core/services/settings_service.dart';
import 'package:cash_notes/features/income/presentation/bloc/income_bloc.dart';
import 'package:cash_notes/core/database/database_helper.dart';

import 'add_edit_income_screen.dart';

class IncomeDetailScreen extends StatefulWidget {
  final IncomeEntity income;

  const IncomeDetailScreen({super.key, required this.income});

  @override
  State<IncomeDetailScreen> createState() => _IncomeDetailScreenState();
}

class _IncomeDetailScreenState extends State<IncomeDetailScreen> {
  String _selectedCurrency = 'AFN';
  CalendarType _calendarType = CalendarType.shamsi;
  String _accountName = '';

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  void _loadSettings() async {
    final currency = await SettingsService.getCurrency();
    final calendar = await SettingsService.getCalendar();

    // Get account name
    String accountName = 'Unknown Account';
    if (widget.income.accountId != null) {
      final accounts = await DatabaseManager().accountsDatabaseHelper.readAllAccounts();
      final account = accounts.firstWhere(
        (acc) => acc['id'] == widget.income.accountId,
        orElse: () => {'name': 'Unknown Account'},
      );
      accountName = account['name'];
    }

    setState(() {
      _selectedCurrency = currency;
      _calendarType = calendar;
      _accountName = accountName;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)?.translate('income_details') ??
            'Income Details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              Navigator.of(context)
                  .push(
                    MaterialPageRoute(
                      builder: (_) =>
                          AddEditIncomeScreen(income: widget.income),
                    ),
                  )
                  .then((_) => Navigator.of(context).pop());
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () => _showDeleteDialog(),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: Colors.green.withValues(alpha: 0.2),
                          radius: 30,
                          child: const Icon(Icons.add,
                              color: Colors.green, size: 30),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.income.title,
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineSmall
                                    ?.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${Currencies.symbols[_selectedCurrency] ?? '؋'}${widget.income.amount.toStringAsFixed(2)}',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleLarge
                                    ?.copyWith(
                                      color: Colors.green,
                                      fontWeight: FontWeight.bold,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    _buildDetailRow(
                      AppLocalizations.of(context)?.translate('category') ??
                          'Category',
                      widget.income.category,
                      Icons.category,
                    ),
                    const Divider(),
                    _buildDetailRow(
                      AppLocalizations.of(context)?.translate('date') ?? 'Date',
                      CalendarService.formatDateSync(
                          widget.income.date, _calendarType as CalendarType),
                      Icons.calendar_today,
                    ),
                    const Divider(),
                    _buildDetailRow(
                      AppLocalizations.of(context)?.translate('amount') ??
                          'Amount',
                      '${Currencies.symbols[_selectedCurrency] ?? '؋'}${widget.income.amount.toStringAsFixed(2)}',
                      Icons.attach_money,
                    ),
                    const Divider(),
                    _buildDetailRow(
                      AppLocalizations.of(context)?.translate('account_credited') ??
                          'Account Credited',
                      _accountName,
                      Icons.account_balance_wallet,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Icon(icon, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.outline,
                      ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showDeleteDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
              AppLocalizations.of(context)?.translate('delete') ?? 'Delete'),
          content: Text(AppLocalizations.of(context)
                  ?.translate('delete_income_confirm') ??
              'Are you sure you want to delete this income?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(AppLocalizations.of(context)?.translate('cancel') ??
                  'Cancel'),
            ),
            TextButton(
              onPressed: () {
                context
                    .read<IncomeBloc>()
                    .add(DeleteIncomeEvent(widget.income.id!));
                Navigator.of(context).pop(); // Close dialog
                Navigator.of(context).pop(); // Close detail screen
              },
              child: Text(
                AppLocalizations.of(context)?.translate('delete') ?? 'Delete',
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          ],
        );
      },
    );
  }
}
