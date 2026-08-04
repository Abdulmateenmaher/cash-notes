import 'package:cash_notes/core/widgets/date_picker_dialogs.dart';
import 'package:cash_notes/core/widgets/enhanced_3d_components.dart';
import 'package:cash_notes/core/theme/app_theme.dart';

import 'package:cash_notes/features/expenses/domain/entities/expense.dart';
import '../bloc/expense_bloc.dart';
import 'add_edit_expense_screen.dart';
import 'expense_detail_screen.dart';
import '../widgets/expense_list_item.dart';
import '../widgets/expense_filter_widget.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/services/settings_service.dart';
import '../../../../core/constants/currencies.dart';
import '../../../../core/database/database_manager.dart';
import '../../../../core/widgets/custom_app_bar.dart';
import '../../../../core/widgets/summary_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ExpensesScreen extends StatefulWidget {
  final ScrollController? scrollController;
  const ExpensesScreen({super.key, this.scrollController});

  @override
  State<ExpensesScreen> createState() => _ExpensesScreenState();
}

class _ExpensesScreenState extends State<ExpensesScreen> {
  String _selectedCurrency = 'AFN';
  List<Map<String, dynamic>> _accounts = [];
  String? _selectedAccount;
  FilterType _selectedFilter = FilterType.month;
  DateTimeRange? _dateRange;
  final Set<int> _selectedItems = {};
  bool _isSelectionMode = false;

  @override
  void initState() {
    super.initState();
    _loadData();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ExpenseBloc>().add(LoadExpenses());
    });
  }

  void _loadData() async {
    final currency = await SettingsService.getCurrency();
    final accounts = await DatabaseManager().accountsDatabaseHelper.readAllAccounts();
    setState(() {
      _selectedCurrency = currency;
      _accounts = accounts;
    });
  }

  Future<Map<String, double>> _getAllAccountsSummary() async {
    double totalBalance = 0.0;
    double totalIncome = 0.0;
    double totalExpenses = 0.0;

    for (final account in _accounts) {
      totalBalance += account['balance'] ?? 0.0;
      totalIncome +=
          await DatabaseManager().accountsDatabaseHelper.getAccountIncome(account['id']);
      totalExpenses +=
          await DatabaseManager().accountsDatabaseHelper.getAccountExpenses(account['id']);
    }

    return {
      'totalBalance': totalBalance + totalIncome,
      'totalExpenses': totalExpenses,
    };
  }

  Future<Map<String, double>> _getAccountSummary() async {
    if (_selectedAccount == null) return {'totalBalance': 0.0, 'spent': 0.0};

    final accountId = int.parse(_selectedAccount!);
    final account = _accounts.firstWhere((acc) => acc['id'] == accountId);
    final initialBalance = account['balance'] ?? 0.0;
    final income = await DatabaseManager().accountsDatabaseHelper.getAccountIncome(accountId);
    final totalBalance = initialBalance + income;

    double spent;
    if (_dateRange != null) {
      final expenses = await DatabaseManager().expensesDatabaseHelper
          .getExpensesByDateRangeAndAccount(
              _dateRange!.start, _dateRange!.end, accountId);
      spent = expenses.fold<double>(
        0.0,
        (sum, expense) => sum + ((expense['amount'] ?? 0.0) as double),
      );
    } else {
      spent = await DatabaseManager().accountsDatabaseHelper.getAccountExpenses(accountId);
    }

    return {
      'totalBalance': totalBalance,
      'spent': spent,
    };
  }

  String _getFilterDisplayName(FilterType filter) {
    switch (filter) {
      case FilterType.day:
        return AppLocalizations.of(context)?.translate('today') ?? 'Today';
      case FilterType.week:
        return AppLocalizations.of(context)?.translate('this_week') ??
            'This Week';
      case FilterType.month:
        return AppLocalizations.of(context)?.translate('this_month') ??
            'This Month';
      case FilterType.year:
        return AppLocalizations.of(context)?.translate('this_year') ??
            'This Year';
      case FilterType.custom:
        return AppLocalizations.of(context)?.translate('custom_range') ??
            'Custom Range';
      case FilterType.all:
        return AppLocalizations.of(context)?.translate('all') ?? 'All';
    }
  }

  void _showDeleteDialog(BuildContext context, Expense expense) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppLocalizations.of(context)?.translate('delete_expense') ??
            'Delete Expense'),
        content: Text(
            AppLocalizations.of(context)?.translate('delete_expense_confirm') ??
                'Are you sure you want to delete this expense?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(
                AppLocalizations.of(context)?.translate('cancel') ?? 'Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
                AppLocalizations.of(context)?.translate('delete') ?? 'Delete'),
          ),
        ],
      ),
    );
    if (confirm == true) {
      context.read<ExpenseBloc>().add(DeleteExpenseEvent(expense.id!));
    }
  }

  void _showMultiDeleteDialog() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete ${_selectedItems.length} expenses'),
        content: Text(
            'Are you sure you want to delete ${_selectedItems.length} selected expenses?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(
                AppLocalizations.of(context)?.translate('cancel') ?? 'Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
                AppLocalizations.of(context)?.translate('delete') ?? 'Delete'),
          ),
        ],
      ),
    );
    if (confirm == true) {
      for (final id in _selectedItems) {
        context.read<ExpenseBloc>().add(DeleteExpenseEvent(id));
      }
      setState(() {
        _selectedItems.clear();
        _isSelectionMode = false;
      });
    }
  }

  void _toggleSelection(int id) {
    setState(() {
      if (_selectedItems.contains(id)) {
        _selectedItems.remove(id);
        if (_selectedItems.isEmpty) {
          _isSelectionMode = false;
        }
      } else {
        _selectedItems.add(id);
      }
    });
  }

  void _startSelectionMode(int id) {
    setState(() {
      _isSelectionMode = true;
      _selectedItems.add(id);
    });
  }

  void _exitSelectionMode() {
    setState(() {
      _isSelectionMode = false;
      _selectedItems.clear();
    });
  }

  void _selectAllItems() {
    if (context.read<ExpenseBloc>().state is! ExpenseLoaded) return;
    
    final state = context.read<ExpenseBloc>().state as ExpenseLoaded;
    final allItemsSelected = _selectedItems.length == state.expenses.length;
    
    setState(() {
      if (allItemsSelected) {
        // Deselect all
        _selectedItems.clear();
      } else {
        // Select all
        _selectedItems.clear();
        for (var expense in state.expenses) {
          _selectedItems.add(expense.id!);
        }
      }
    });
  }

  Future<void> _selectDateRange() async {
    final picked = await showAdaptiveDateRangePicker(
      context,
      initialRange: _dateRange,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() => _dateRange = picked);
      final accountId =
          _selectedAccount != null ? int.parse(_selectedAccount!) : null;
      context.read<ExpenseBloc>().add(LoadExpensesByDateRange(
          picked.start, picked.end,
          accountId: accountId));
    }
  }

  Widget _buildSummaryWidget() {
    return _buildSummaryContent();
  }

  Widget _buildSummaryContent() {
    if (_selectedAccount == null || _accounts.isEmpty) {
      return FutureBuilder<Map<String, double>>(
        future: _getAllAccountsSummary(),
        builder: (context, snapshot) {
          if (snapshot.hasData) {
            final data = snapshot.data!;
            final totalBalance = data['totalBalance'] ?? 0.0;
            final totalExpenses = data['totalExpenses'] ?? 0.0;
            final remaining = totalBalance - totalExpenses;
            final currency = _accounts.isNotEmpty ? _accounts.first['currency'] : 'AFN';

            return SummaryCard(
              items: [
                SummaryItem(
                  label: AppLocalizations.of(context)?.translate('total_balance') ?? 'Total Balance',
                  value: '${Currencies.symbols[currency]}${totalBalance.toStringAsFixed(2)}',
                ),
                SummaryItem(
                  label: AppLocalizations.of(context)?.translate('spent') ?? 'Spent',
                  value: '${Currencies.symbols[currency]}${totalExpenses.toStringAsFixed(2)}',
                  valueColor: Theme.of(context).colorScheme.error,
                ),
                SummaryItem(
                  label: AppLocalizations.of(context)?.translate('remaining') ?? 'Remaining',
                  value: '${Currencies.symbols[currency]}${remaining.toStringAsFixed(2)}',
                  valueColor: remaining >= 0 
                    ? Theme.of(context).colorScheme.tertiary 
                    : Theme.of(context).colorScheme.error,
                ),
              ],
            );
          }
          return const Center(
            child: SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          );
        },
      );
    } else {
      return FutureBuilder<Map<String, double>>(
        future: _getAccountSummary(),
        builder: (context, snapshot) {
          if (snapshot.hasData) {
            final data = snapshot.data!;
            final totalBalance = data['totalBalance'] ?? 0.0;
            final spentAmount = data['spent'] ?? 0.0;
            final remaining = totalBalance - spentAmount;
            final account = _accounts.firstWhere((acc) => acc['id'].toString() == _selectedAccount);
            final currency = account['currency'];

            return SummaryCard(
              items: [
                SummaryItem(
                  label: AppLocalizations.of(context)?.translate('total_balance') ?? 'Total Balance',
                  value: '${Currencies.symbols[currency]}${totalBalance.toStringAsFixed(2)}',
                ),
                SummaryItem(
                  label: AppLocalizations.of(context)?.translate('spent') ?? 'Spent',
                  value: '${Currencies.symbols[currency]}${spentAmount.toStringAsFixed(2)}',
                  valueColor: Theme.of(context).colorScheme.error,
                ),
                SummaryItem(
                  label: AppLocalizations.of(context)?.translate('remaining') ?? 'Remaining',
                  value: '${Currencies.symbols[currency]}${remaining.toStringAsFixed(2)}',
                  valueColor: remaining >= 0 
                    ? Theme.of(context).colorScheme.tertiary 
                    : Theme.of(context).colorScheme.error,
                ),
              ],
            );
          }
          return const Center(
            child: SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          );
        },
      );
    }
  }

  Widget _buildFilterContent() {
    // Create the filter content with ultra-compact styling
    return Container(
      padding: const EdgeInsets.all(8),
      child: Row(
        children: [
          // ACCOUNT FILTER
          Expanded(
            flex: 1,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 4), // Ultra-compact (reduced from 6 to 4)
              constraints: const BoxConstraints(minWidth: 140), // Reduced from 160 to 140
              child: DropdownButtonFormField<String>(
                initialValue: _selectedAccount,
                decoration: InputDecoration(
                  labelText:
                      AppLocalizations.of(context)?.translate('account') ??
                          'Account',
                  prefixIcon: Icon(Icons.account_balance_wallet,
                      size: 16, color: Theme.of(context).colorScheme.primary), // Reduced from 18 to 16
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 12), // Ultra-compact
                  isDense: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10), // Reduced from 12 to 10
                    borderSide: BorderSide(
                        color: Theme.of(context)
                            .dividerColor
                            .withOpacity(0.3),
                        width: 0.5), // Reduced from 1 to 0.5
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10), // Reduced from 12 to 10
                    borderSide: BorderSide(
                        color: Theme.of(context)
                            .dividerColor
                            .withOpacity(0.3),
                        width: 0.5), // Reduced from 1 to 0.5
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10), // Reduced from 12 to 10
                    borderSide: BorderSide(color: Theme.of(context).colorScheme.primary, width: 1.5), // Reduced from 2 to 1.5
                  ),
                  labelStyle: TextStyle(
                      fontSize: 11, // Reduced from 12 to 11
                      color: Theme.of(context).colorScheme.onSurfaceVariant),
                ),
                dropdownColor: Theme.of(context).scaffoldBackgroundColor,
                iconEnabledColor: Theme.of(context).colorScheme.primary,
                style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontSize: 11), // Reduced from 12 to 11
                isExpanded: true,
                items: [
                  DropdownMenuItem(
                    value: null,
                    child: Text(
                      AppLocalizations.of(context)
                              ?.translate('all_accounts') ??
                          'All Accounts',
                      style: TextStyle(
                          fontSize: 11, // Reduced from 12 to 11
                          color: Theme.of(context).colorScheme.onSurface),
                    ),
                  ),
                  ..._accounts.map(
                    (account) => DropdownMenuItem(
                      value: account['id'].toString(),
                      child: Text(
                        account['name'],
                        style: TextStyle(
                            fontSize: 11, // Reduced from 12 to 11
                            color: Theme.of(context).colorScheme.onSurface),
                      ),
                    ),
                  ),
                ],
                onChanged: (value) {
                  setState(() => _selectedAccount = value);
                  if (value == null) {
                    context.read<ExpenseBloc>().add(LoadExpenses());
                  } else {
                    context
                        .read<ExpenseBloc>()
                        .add(LoadExpensesByAccount(int.parse(value)));
                  }
                },
              ),
            ),
          ),

          const SizedBox(width: 8), // Reduced from 12 to 8

          // TIME FILTER
          Expanded(
            flex: 1,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 2), // Ultra-compact (reduced from 4 to 2)
              constraints: const BoxConstraints(minWidth: 140), // Reduced from 160 to 140
              child: DropdownButtonFormField<FilterType>(
                initialValue: _selectedFilter,
                decoration: InputDecoration(
                  labelText: AppLocalizations.of(context)
                          ?.translate('filter_by_time') ??
                      'Time',
                  prefixIcon: Icon(Icons.access_time,
                      size: 16, color: Theme.of(context).colorScheme.primary), // Reduced from 18 to 16
                  contentPadding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 12), // Ultra-compact
                  isDense: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10), // Reduced from 12 to 10
                    borderSide: BorderSide(
                        color: Theme.of(context)
                            .dividerColor
                            .withOpacity(0.3),
                        width: 0.5), // Reduced from 1 to 0.5
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10), // Reduced from 12 to 10
                    borderSide: BorderSide(
                        color: Theme.of(context)
                            .dividerColor
                            .withOpacity(0.3),
                        width: 0.5), // Reduced from 1 to 0.5
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10), // Reduced from 12 to 10
                    borderSide: BorderSide(color: Theme.of(context).colorScheme.primary, width: 1.5), // Reduced from 2 to 1.5
                  ),
                  labelStyle: TextStyle(
                      fontSize: 11, // Reduced from 12 to 11
                      color: Theme.of(context).colorScheme.onSurfaceVariant),
                ),
                dropdownColor: Theme.of(context).scaffoldBackgroundColor,
                iconEnabledColor: Theme.of(context).colorScheme.primary,
                style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontSize: 11), // Reduced from 12 to 11
                isExpanded: true,
                items: FilterType.values.map((filter) {
                  return DropdownMenuItem(
                    value: filter,
                    child: Text(
                      _getFilterDisplayName(filter),
                      style: TextStyle(
                          fontSize: 11, // Reduced from 12 to 11
                          color: Theme.of(context).colorScheme.onSurface),
                    ),
                  );
                }).toList(),
                onChanged: (FilterType? value) {
                  if (value != null) {
                    setState(() => _selectedFilter = value);
                    if (value == FilterType.custom) {
                      _selectDateRange();
                    } else {
                      setState(() => _dateRange = null);
                      final accountId = _selectedAccount != null
                          ? int.parse(_selectedAccount!)
                          : null;
                      context.read<ExpenseBloc>().add(FilterExpensesEvent(
                          value, null,
                          accountId: accountId));
                    }
                  }
                },
              ),
            ),
          ),

          // CLEAR BUTTON (if date range is active)
          if (_dateRange != null) ...[
            const SizedBox(width: 4), // Ultra-compact (reduced from 6 to 4)
            Enhanced3DButton(
              onPressed: () {
                setState(() {
                  _dateRange = null;
                  _selectedFilter = FilterType.month;
                });
                final accountId = _selectedAccount != null
                    ? int.parse(_selectedAccount!)
                    : null;
                context.read<ExpenseBloc>().add(FilterExpensesEvent(
                    FilterType.month, null,
                    accountId: accountId));
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.errorContainer,
                foregroundColor: Theme.of(context).colorScheme.onErrorContainer,
                padding: const EdgeInsets.all(8), // Ultra-compact (reduced from 10 to 8)
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10), // Reduced from 12 to 10
                ),
              ),
              child: Icon(Icons.clear,
                  size: 14, // Ultra-compact (reduced from 16 to 14)
                  color: Theme.of(context).colorScheme.onErrorContainer),
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _isSelectionMode
          ? AppBar(
              title: Text('${_selectedItems.length} ${AppLocalizations.of(context)?.translate('selected') ?? 'selected'}'),
              leading: IconButton(
                icon: const Icon(Icons.close),
                onPressed: _exitSelectionMode,
              ),
              actions: [
                IconButton(
                  icon: Icon(
                    context.read<ExpenseBloc>().state is ExpenseLoaded &&
                            _selectedItems.length == (context.read<ExpenseBloc>().state as ExpenseLoaded).expenses.length &&
                            (context.read<ExpenseBloc>().state as ExpenseLoaded).expenses.isNotEmpty
                        ? Icons.deselect
                        : Icons.select_all,
                  ),
                  onPressed: _selectAllItems,
                  tooltip: context.read<ExpenseBloc>().state is ExpenseLoaded &&
                          _selectedItems.length == (context.read<ExpenseBloc>().state as ExpenseLoaded).expenses.length &&
                          (context.read<ExpenseBloc>().state as ExpenseLoaded).expenses.isNotEmpty
                      ? 'Deselect All'
                      : 'Select All',
                ),
                IconButton(
                  icon: const Icon(Icons.delete),
                  onPressed:
                      _selectedItems.isNotEmpty ? _showMultiDeleteDialog : null,
                ),
              ],
            )
          : PreferredSize(
              preferredSize: const Size.fromHeight(customToolbarHeight + 160),
              child: Transform.translate(
                offset: const Offset(0, -10),
                child: CustomAppBar(
                  title: AppLocalizations.of(context)?.translate('expenses') ?? 'Expenses',
                  summaryWidget: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxHeight: 150,
                      minHeight: 100,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: _buildSummaryContent(),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          height: 1,
                          margin: const EdgeInsets.symmetric(horizontal: 16),
                          color: Colors.grey.withOpacity(0.3),
                        ),
                        const SizedBox(height: 6),
                        Flexible(
                          child: _buildFilterContent(),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
      body: Column(
        children: [
          Expanded(
            child: BlocBuilder<ExpenseBloc, ExpenseState>(
              builder: (context, state) {
                if (state is ExpenseLoading) {
                  return const Center(child: CircularProgressIndicator());
                } else if (state is ExpenseLoaded) {
                  if (state.expenses.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.receipt_long_outlined,
                            size: 64,
                            color: Theme.of(context).colorScheme.outline,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            AppLocalizations.of(context)
                                    ?.translate('no_expenses') ??
                                'No expenses yet',
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${AppLocalizations.of(context)?.translate('tap_add_first') ?? 'Tap the + button to add your first'} ${AppLocalizations.of(context)?.translate('expenses').toLowerCase() ?? 'expense'}',
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  color: Theme.of(context).colorScheme.outline,
                                ),
                          ),
                        ],
                      ),
                    );
                  }
                  return RefreshIndicator(
                    onRefresh: () async {
                      context.read<ExpenseBloc>().add(LoadExpenses());
                    },
                    child: ListView.builder(
                      controller: widget.scrollController,
                      itemCount: state.expenses.length,
                      itemBuilder: (context, index) {
                        final expense = state.expenses[index];
                        final isSelected = _selectedItems.contains(expense.id);
                        return GestureDetector(
                          onLongPress: () {
                            if (!_isSelectionMode) {
                              _startSelectionMode(expense.id!);
                            }
                          },
                          child: ExpenseListItem(
                            expense: expense,
                            isSelected: isSelected,
                            isSelectionMode: _isSelectionMode,
                            onTap: () {
                              if (_isSelectionMode) {
                                _toggleSelection(expense.id!);
                              } else {
                                Navigator.of(context)
                                    .push(
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        ExpenseDetailScreen(
                                            expense: expense),
                                  ),
                                )
                                    .then((_) {
                                  if (_selectedAccount != null) {
                                    context.read<ExpenseBloc>().add(
                                        LoadExpensesByAccount(
                                            int.parse(_selectedAccount!)));
                                  } else {
                                    context
                                        .read<ExpenseBloc>()
                                        .add(LoadExpenses());
                                  }
                                });
                              }
                            },
                          ),
                        );
                      },
                    ),
                  );
                } else if (state is ExpenseError) {
                  return Center(
                    child: Text(
                      'Error: ${state.message}',
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ),
        ],
      ),
      floatingActionButton: _isSelectionMode
          ? null
          : Enhanced3DFloatingActionButton(
              onPressed: () {
                Navigator.of(context)
                    .push(
                  MaterialPageRoute(
                    builder: (context) => const AddEditExpenseScreen(),
                  ),
                )
                    .then((_) {
                  context.read<ExpenseBloc>().add(LoadExpenses());
                });
              },
              tooltip: 'Add Expense',
              backgroundColor: Theme.of(context).colorScheme.primary,
              elevation: 16,
              child: const Icon(Icons.add),
            ),
    );
  }
}
