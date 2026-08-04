import 'package:cash_notes/core/database/database_manager.dart';
import 'package:cash_notes/core/widgets/date_picker_dialogs.dart';
import 'package:flutter/material.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/constants/currencies.dart';
import '../../../../core/services/settings_service.dart';
import '../../../../core/widgets/localized_date_text.dart';
import '../../domain/entities/expense.dart';

class ExpenseStatisticsScreen extends StatefulWidget {
  const ExpenseStatisticsScreen({super.key});

  @override
  State<ExpenseStatisticsScreen> createState() =>
      _ExpenseStatisticsScreenState();
}

class _ExpenseStatisticsScreenState extends State<ExpenseStatisticsScreen> {
  List<Expense> _expenses = [];
  List<Expense> _filteredExpenses = [];
  String _selectedCurrency = 'AFN';
  Map<String, double> _categoryTotals = {};
  List<Map<String, dynamic>> _accounts = [];
  String? _selectedAccount;
  DateTimeRange? _dateRange;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() async {
    final currency = await SettingsService.getCurrency();
    final expenses =
        await DatabaseManager().expensesDatabaseHelper.readAllExpenses();
    final accounts =
        await DatabaseManager().accountsDatabaseHelper.readAllAccounts();

    if (mounted) {
      setState(() {
        _selectedCurrency = currency;
        _expenses = expenses;
        _filteredExpenses = expenses;
        _accounts = accounts;
      });
      _calculateCategoryTotals();
    }
  }

  void _calculateCategoryTotals() {
    final categoryTotals = <String, double>{};
    for (var expense in _filteredExpenses) {
      categoryTotals[expense.category] =
          (categoryTotals[expense.category] ?? 0) + expense.amount;
    }
    setState(() => _categoryTotals = categoryTotals);
  }

  void _applyFilters() {
    var filtered = _expenses.where((expense) {
      bool accountMatch = _selectedAccount == null ||
          expense.accountId.toString() == _selectedAccount;
      bool dateMatch = _dateRange == null ||
          (expense.date
                  .isAfter(_dateRange!.start.subtract(const Duration(days: 1))) &&
              expense.date.isBefore(_dateRange!.end.add(const Duration(days: 1))));
      return accountMatch && dateMatch;
    }).toList();

    setState(() => _filteredExpenses = filtered);
    _calculateCategoryTotals();
  }

  Future<void> _selectDateRange() async {
    final picked = await showAdaptiveDateRangePicker(
      context,
      initialRange: _dateRange,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() => _dateRange = picked);
      _applyFilters();
    }
  }

  @override
  Widget build(BuildContext context) {
    final totalAmount =
        _filteredExpenses.fold(0.0, (sum, expense) => sum + expense.amount);

    return Scaffold(
      body: Column(
        children: [
          // Filters Section
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              boxShadow: const [
                BoxShadow(
                    color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))
              ],
            ),
            child: Column(
              children: [
                DropdownButtonFormField<String>(
                  initialValue: _selectedAccount,
                  decoration: InputDecoration(
                    labelText:
                        AppLocalizations.of(context)?.translate('account') ??
                            'Account',
                    prefixIcon: const Icon(Icons.account_balance_wallet),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8)),
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                  items: [
                    DropdownMenuItem(
                        value: null,
                        child: Text(AppLocalizations.of(context)
                                ?.translate('all_accounts') ??
                            'All Accounts')),
                    ..._accounts.map((account) => DropdownMenuItem(
                          value: account['id'].toString(),
                          child: Text(account['name']),
                        )),
                  ],
                  onChanged: (value) {
                    setState(() => _selectedAccount = value);
                    _applyFilters();
                  },
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: _selectDateRange,
                  icon: const Icon(Icons.date_range),
                  label: Text(_dateRange == null
                      ? (AppLocalizations.of(context)
                              ?.translate('select_range') ??
                          'Select Date Range')
                      : (AppLocalizations.of(context)
                              ?.translate('selected_range') ??
                          'Selected Range')),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 48),
                  ),
                ),
                if (_dateRange != null) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surface,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.start, size: 16, color: Colors.blue),
                            const SizedBox(width: 8),
                            Text(AppLocalizations.of(context)
                                    ?.translate('date_from') ??
                                'From: ',
                                style: TextStyle(fontWeight: FontWeight.w500)),
                            LocalizedDateText(_dateRange!.start,
                                style: const TextStyle(color: Colors.blue)),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(Icons.edit_note,
                                size: 16, color: Colors.green),
                            const SizedBox(width: 8),
                            Text(AppLocalizations.of(context)
                                    ?.translate('date_to') ??
                                'To: ',
                                style: TextStyle(fontWeight: FontWeight.w500)),
                            LocalizedDateText(_dateRange!.end,
                                style: const TextStyle(color: Colors.green)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
                if (_dateRange != null) ...[
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton.icon(
                        onPressed: () {
                          setState(() => _dateRange = null);
                          _applyFilters();
                        },
                        icon: const Icon(Icons.clear),
                        label: Text(AppLocalizations.of(context)
                                ?.translate('clear_date_filter') ??
                            'Clear Date Filter'),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),

          // Summary Card
          Container(
            margin: const EdgeInsets.all(16),
            child: Card(
              elevation: 4,
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  gradient: LinearGradient(
                    colors: [
                      Theme.of(context).colorScheme.primary,
                      Theme.of(context).colorScheme.secondary
                    ],
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Column(
                      children: [
                        Text(
                            AppLocalizations.of(context)
                                    ?.translate('total_expenses') ??
                                'Monthly Trend',
                            style:
                                const TextStyle(color: Colors.white70, fontSize: 14)),
                        Text(
                            '${Currencies.symbols[_selectedCurrency]}${totalAmount.toStringAsFixed(2)}',
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.bold)),
                      ],
                    ),
                    Column(
                      children: [
                        Text(
                            AppLocalizations.of(context)
                                    ?.translate('categories') ??
                                'Categories',
                            style:
                                const TextStyle(color: Colors.white70, fontSize: 14)),
                        Text('${_categoryTotals.length}',
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.bold)),
                      ],
                    ),
                    Column(
                      children: [
                        Text(
                            AppLocalizations.of(context)
                                    ?.translate('transactions') ??
                                'Transactions',
                            style:
                                const TextStyle(color: Colors.white70, fontSize: 14)),
                        Text('${_filteredExpenses.length}',
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),

// Content - wrapped in scrollable view
          Expanded(
            child: _filteredExpenses.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.bar_chart, size: 64, color: Colors.grey),
                        const SizedBox(height: 16),
                        Text(
                            AppLocalizations.of(context)
                                    ?.translate('no_data') ??
                                'No data available',
                            style: Theme.of(context).textTheme.headlineSmall),
                      ],
                    ),
                  )
                : SingleChildScrollView(
                    child: Column(
                      children: [
                        // Category Breakdown
                        Card(
                          elevation: 2,
                          margin: const EdgeInsets.all(16),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(Icons.pie_chart,
                                        color: Theme.of(context)
                                            .colorScheme
                                            .primary),
                                    const SizedBox(width: 8),
                                    Text(
                                        AppLocalizations.of(context)?.translate(
                                                'expense_by_category') ??
                                            'Expenses by Category',
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleLarge),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                ..._categoryTotals.entries.map((entry) {
                                  final percentage = totalAmount > 0
                                      ? (entry.value / totalAmount * 100)
                                      : 0;
                                  return Container(
                                    margin: const EdgeInsets.symmetric(vertical: 8),
                                    child: Column(
                                      children: [
                                        Row(
                                          children: [
                                            Container(
                                              width: 16,
                                              height: 16,
                                              decoration: BoxDecoration(
                                                color:
                                                    _getCategoryColor(entry.key),
                                                borderRadius:
                                                    BorderRadius.circular(4),
                                              ),
                                            ),
                                            const SizedBox(width: 12),
                                            Expanded(
                                                child: Text(entry.key,
                                                    style: const TextStyle(
                                                        fontWeight:
                                                            FontWeight.w500))),
                                            Text(
                                                '${percentage.toStringAsFixed(1)}%',
                                                style: TextStyle(
                                                    color: Colors.grey[600])),
                                            const SizedBox(width: 8),
                                            Text(
                                                '${Currencies.symbols[_selectedCurrency]}${entry.value.toStringAsFixed(2)}',
                                                style: const TextStyle(
                                                    fontWeight: FontWeight.bold)),
                                          ],
                                        ),
                                        const SizedBox(height: 4),
                                        LinearProgressIndicator(
                                          value: percentage / 100,
                                          backgroundColor: Colors.grey[200],
                                          valueColor: AlwaysStoppedAnimation(
                                              _getCategoryColor(entry.key)),
                                        ),
                                      ],
                                    ),
                                  );
                                }),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: 16),

                        // Monthly Trend
                        Card(
                          elevation: 2,
                          margin: const EdgeInsets.all(16),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(Icons.trending_up,
                                        color: Theme.of(context)
                                            .colorScheme
                                            .primary),
                                    const SizedBox(width: 8),
                                    Text(
                                        AppLocalizations.of(context)
                                                ?.translate('monthly_trend') ??
                                            'Monthly Trend',
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleLarge),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                ..._getMonthlyData().entries.map((entry) {
                                  final monthNames = [
                                    '',
                                    'Jan',
                                    'Feb',
                                    'Mar',
                                    'Apr',
                                    'May',
                                    'Jun',
                                    'Jul',
                                    'Aug',
                                    'Sep',
                                    'Oct',
                                    'Nov',
                                    'Dec'
                                  ];
                                  return Container(
                                    margin: const EdgeInsets.symmetric(vertical: 8),
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color:
                                          Theme.of(context).colorScheme.surface,
                                      borderRadius: BorderRadius.circular(8),
                                      border:
                                          Border.all(color: Colors.grey[300]!),
                                    ),
                                    child: Row(
                                      children: [
                                        SizedBox(
                                          width: 40,
                                          child: Text(monthNames[entry.key],
                                              style: const TextStyle(
                                                  fontWeight: FontWeight.w500)),
                                        ),
                                        Expanded(
                                          child: LinearProgressIndicator(
                                            value: totalAmount > 0
                                                ? entry.value / totalAmount
                                                : 0,
                                            backgroundColor: Colors.grey[200],
                                            valueColor: AlwaysStoppedAnimation(
                                                Theme.of(context)
                                                    .colorScheme
                                                    .primary),
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Text(
                                            '${Currencies.symbols[_selectedCurrency]}${entry.value.toStringAsFixed(2)}',
                                            style: const TextStyle(
                                                fontWeight: FontWeight.bold)),
                                      ],
                                    ),
                                  );
                                }),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Color _getCategoryColor(String category) {
    final colors = [
      Colors.red[400]!,
      Colors.blue[400]!,
      Colors.green[400]!,
      Colors.orange[400]!,
      Colors.purple[400]!,
      Colors.teal[400]!,
      Colors.pink[400]!,
      Colors.indigo[400]!,
    ];
    return colors[category.hashCode % colors.length];
  }

  Map<int, double> _getMonthlyData() {
    final monthlyTotals = <int, double>{};
    for (var expense in _filteredExpenses) {
      final month = expense.date.month;
      monthlyTotals[month] = (monthlyTotals[month] ?? 0) + expense.amount;
    }
    return Map.fromEntries(
        monthlyTotals.entries.toList()..sort((a, b) => a.key.compareTo(b.key)));
  }
}
