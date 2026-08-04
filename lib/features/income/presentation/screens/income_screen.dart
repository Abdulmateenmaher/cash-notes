import 'package:cash_notes/core/database/database_manager.dart';
import 'package:cash_notes/core/widgets/date_picker_dialogs.dart';
import 'package:cash_notes/core/widgets/enhanced_3d_components.dart';
import 'package:cash_notes/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cash_notes/core/localization/app_localizations.dart';
import 'package:cash_notes/core/constants/currencies.dart';
import 'package:cash_notes/core/services/settings_service.dart';
import 'package:cash_notes/core/widgets/localized_date_text.dart';
import 'package:cash_notes/features/income/presentation/bloc/income_bloc.dart';
import 'package:cash_notes/features/income/presentation/bloc/income_event.dart';
import 'package:cash_notes/features/income/presentation/bloc/income_state.dart';
import 'package:cash_notes/features/income/presentation/screens/income_detail_screen.dart';
import 'package:cash_notes/features/income/presentation/screens/add_edit_income_screen.dart';
import 'package:cash_notes/core/widgets/custom_app_bar.dart';
import 'package:cash_notes/core/widgets/summary_card.dart';

import 'package:cash_notes/core/constants/filter_types.dart';

class IncomeScreen extends StatefulWidget {
  final ScrollController? scrollController;
  const IncomeScreen({super.key, this.scrollController});

  @override
  State<IncomeScreen> createState() => _IncomeScreenState();
}

class _IncomeScreenState extends State<IncomeScreen> {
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
    _loadInitialData();
  }

  void _loadInitialData() async {
    await _loadSettings();
    _loadIncomes();
  }

  Future<void> _loadSettings() async {
    final currency = await SettingsService.getCurrency();
    final accounts = await DatabaseManager().accountsDatabaseHelper.readAllAccounts();
    if (mounted) {
      setState(() {
        _selectedCurrency = currency;
        _accounts = accounts;
      });
    }
  }

  void _loadIncomes() {
    int? accountId = _selectedAccount != null ? int.tryParse(_selectedAccount!) : null;
    context.read<IncomeBloc>().add(FilterIncomesEvent(_selectedFilter, _dateRange, accountId: accountId));
  }

  void _showDeleteDialog(BuildContext context, int incomeId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppLocalizations.of(context)?.translate('delete_income') ?? 'Delete Income'),
        content: Text(AppLocalizations.of(context)?.translate('delete_income_confirm') ?? 'Are you sure you want to delete this income?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(AppLocalizations.of(context)?.translate('cancel') ?? 'Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(AppLocalizations.of(context)?.translate('delete') ?? 'Delete'),
          ),
        ],
      ),
    );
    if (confirm == true) {
      context.read<IncomeBloc>().add(DeleteIncomeEvent(incomeId));
    }
  }

  void _showMultiDeleteDialog() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete ${_selectedItems.length} income records'),
        content: Text('Are you sure you want to delete ${_selectedItems.length} selected income records?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(AppLocalizations.of(context)?.translate('cancel') ?? 'Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(AppLocalizations.of(context)?.translate('delete') ?? 'Delete'),
          ),
        ],
      ),
    );
    if (confirm == true) {
      context.read<IncomeBloc>().add(DeleteMultipleIncomesEvent(_selectedItems.toList()));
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
    if (context.read<IncomeBloc>().state is! IncomeLoaded) return;
    
    final state = context.read<IncomeBloc>().state as IncomeLoaded;
    final allItemsSelected = _selectedItems.length == state.incomes.length;
    
    setState(() {
      if (allItemsSelected) {
        // Deselect all
        _selectedItems.clear();
      } else {
        // Select all
        _selectedItems.clear();
        for (var income in state.incomes) {
          _selectedItems.add(income.id!);
        }
      }
    });
  }

  String _getFilterDisplayName(FilterType filter) {
    switch (filter) {
      case FilterType.day:
        return AppLocalizations.of(context)?.translate('today') ?? 'Today';
      case FilterType.week:
        return AppLocalizations.of(context)?.translate('this_week') ?? 'This Week';
      case FilterType.month:
        return AppLocalizations.of(context)?.translate('this_month') ?? 'This Month';
      case FilterType.year:
        return AppLocalizations.of(context)?.translate('this_year') ?? 'This Year';
      case FilterType.custom:
        return AppLocalizations.of(context)?.translate('custom_range') ?? 'Custom Range';
      case FilterType.all:
        return AppLocalizations.of(context)?.translate('all') ?? 'All';
    }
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
      _loadIncomes();
    }
  }

  Widget _buildSummaryWidget() {
    return _buildSummaryContent();
  }

  Widget _buildSummaryContent() {
    return BlocBuilder<IncomeBloc, IncomeState>(
      builder: (context, state) {
        double total = 0.0;
        int count = 0;
        if (state is IncomeLoaded) {
          total = state.incomes.fold(0.0, (sum, income) => sum + income.amount);
          count = state.incomes.length;
        }

        return SummaryCard(
          items: [
            SummaryItem(
              label: AppLocalizations.of(context)?.translate('total_income') ?? 'Total Income',
              value: '${Currencies.symbols[_selectedCurrency]}${total.toStringAsFixed(2)}',
              valueColor: Theme.of(context).colorScheme.tertiary,
            ),
            SummaryItem(
              label: AppLocalizations.of(context)?.translate('transactions') ?? 'Transactions',
              value: '$count',
              valueColor: Theme.of(context).colorScheme.onSurface,
            ),
          ],
        );
      },
    );
  }

  Widget _buildFilterContent() {
    return Container(
      padding: const EdgeInsets.all(8),
      child: Row(
        children: [
          Expanded(
            flex: 1,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              constraints: const BoxConstraints(minWidth: 140),
              child: DropdownButtonFormField<String>(
                initialValue: _selectedAccount,
                decoration: InputDecoration(
                  labelText: AppLocalizations.of(context)?.translate('account') ?? 'Account',
                  prefixIcon: Icon(Icons.account_balance_wallet, size: 16, color: Theme.of(context).colorScheme.primary),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                  isDense: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: Theme.of(context).dividerColor.withOpacity(0.3), width: 0.5),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: Theme.of(context).dividerColor.withOpacity(0.3), width: 0.5),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: Theme.of(context).colorScheme.primary, width: 1.5),
                  ),
                  labelStyle: TextStyle(fontSize: 11, color: Theme.of(context).colorScheme.onSurfaceVariant),
                ),
                dropdownColor: Theme.of(context).scaffoldBackgroundColor,
                iconEnabledColor: Theme.of(context).colorScheme.primary,
                style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 11),
                isExpanded: true,
                items: [
                  DropdownMenuItem(
                    value: null,
                    child: Text(
                      AppLocalizations.of(context)?.translate('all_accounts') ?? 'All Accounts',
                      style: TextStyle(fontSize: 11, color: Theme.of(context).colorScheme.onSurface),
                    ),
                  ),
                  ..._accounts.map((account) => DropdownMenuItem(
                    value: account['id'].toString(),
                    child: Text(
                      account['name'],
                      style: TextStyle(fontSize: 11, color: Theme.of(context).colorScheme.onSurface),
                    ),
                  )),
                ],
                onChanged: (value) {
                  setState(() => _selectedAccount = value);
                  _loadIncomes();
                },
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 1,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              constraints: const BoxConstraints(minWidth: 140),
              child: DropdownButtonFormField<FilterType>(
                initialValue: _selectedFilter,
                decoration: InputDecoration(
                  labelText: AppLocalizations.of(context)?.translate('filter_by_time') ?? 'Time',
                  prefixIcon: Icon(Icons.access_time, size: 16, color: Theme.of(context).colorScheme.primary),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                  isDense: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: Theme.of(context).dividerColor.withOpacity(0.3), width: 0.5),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: Theme.of(context).dividerColor.withOpacity(0.3), width: 0.5),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: Theme.of(context).colorScheme.primary, width: 1.5),
                  ),
                  labelStyle: TextStyle(fontSize: 11, color: Theme.of(context).colorScheme.onSurfaceVariant),
                ),
                dropdownColor: Theme.of(context).scaffoldBackgroundColor,
                iconEnabledColor: Theme.of(context).colorScheme.primary,
                style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 11),
                isExpanded: true,
                items: FilterType.values.map((filter) {
                  return DropdownMenuItem(
                    value: filter,
                    child: Text(
                      _getFilterDisplayName(filter),
                      style: TextStyle(fontSize: 11, color: Theme.of(context).colorScheme.onSurface),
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
                      _loadIncomes();
                    }
                  }
                },
              ),
            ),
          ),
          if (_dateRange != null) ...[
            const SizedBox(width: 4),
            Enhanced3DButton(
              onPressed: () {
                setState(() {
                  _dateRange = null;
                  _selectedFilter = FilterType.month;
                });
                _loadIncomes();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.errorContainer,
                foregroundColor: Theme.of(context).colorScheme.onErrorContainer,
                padding: const EdgeInsets.all(8),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: Icon(Icons.clear, size: 14, color: Theme.of(context).colorScheme.onErrorContainer),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDropdown<T>({
    required T value,
    required String labelText,
    required IconData icon,
    required List<DropdownMenuItem<T>> items,
    required ValueChanged<T?> onChanged,
  }) {
    return DropdownButtonFormField<T>(
      initialValue: value,
      decoration: InputDecoration(
        labelText: labelText,
        prefixIcon: Icon(icon, size: 18, color: Theme.of(context).colorScheme.primary),
        contentPadding: const EdgeInsets.symmetric(horizontal: 6, vertical: 12),
        isDense: true,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Theme.of(context).colorScheme.primary, width: 1),
        ),
        labelStyle: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurfaceVariant),
      ),
      dropdownColor: Theme.of(context).scaffoldBackgroundColor,
      iconEnabledColor: Theme.of(context).colorScheme.primary,
      style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 12),
      isExpanded: true,
      items: items,
      onChanged: onChanged,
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
                    context.read<IncomeBloc>().state is IncomeLoaded &&
                            _selectedItems.length == (context.read<IncomeBloc>().state as IncomeLoaded).incomes.length &&
                            (context.read<IncomeBloc>().state as IncomeLoaded).incomes.isNotEmpty
                        ? Icons.deselect
                        : Icons.select_all,
                  ),
                  onPressed: _selectAllItems,
                  tooltip: context.read<IncomeBloc>().state is IncomeLoaded &&
                          _selectedItems.length == (context.read<IncomeBloc>().state as IncomeLoaded).incomes.length &&
                          (context.read<IncomeBloc>().state as IncomeLoaded).incomes.isNotEmpty
                      ? 'Deselect All'
                      : 'Select All',
                ),
                IconButton(
                  icon: const Icon(Icons.delete),
                  onPressed: _selectedItems.isNotEmpty ? _showMultiDeleteDialog : null,
                ),
              ],
            )
          : PreferredSize(
              preferredSize: const Size.fromHeight(customToolbarHeight + 160),
              child: Transform.translate(
                offset: const Offset(0, -10),
                child: CustomAppBar(
                  title: AppLocalizations.of(context)?.translate('income') ?? 'Income',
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
            child: BlocBuilder<IncomeBloc, IncomeState>(
              builder: (context, state) {
                if (state is IncomeLoading) {
                  return const Center(child: CircularProgressIndicator());
                } else if (state is IncomeLoaded) {
                  if (state.incomes.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.account_balance_wallet_outlined,
                            size: 64,
                            color: Theme.of(context).colorScheme.outline,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            AppLocalizations.of(context)?.translate('no_income') ?? 'No income yet',
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${AppLocalizations.of(context)?.translate('tap_add_first') ?? 'Tap the + button to add your first'} ${AppLocalizations.of(context)?.translate('income').toLowerCase() ?? 'income'}',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: Theme.of(context).colorScheme.outline,
                                ),
                          ),
                        ],
                      ),
                    );
                  }
                  return RefreshIndicator(
                    onRefresh: () async {
                      _loadIncomes();
                    },
                    child: ListView.builder(
                      controller: widget.scrollController,
                      padding: const EdgeInsets.all(8),
                      itemCount: state.incomes.length,
                      itemBuilder: (context, index) {
                        final income = state.incomes[index];
                        final isSelected = _selectedItems.contains(income.id);

                        return GestureDetector(
                          onLongPress: () {
                            if (!_isSelectionMode) {
                              _startSelectionMode(income.id!);
                            }
                          },
                          child: Enhanced3DListItem(
                            enable3DEffects: true,
                            onTap: () {
                              if (_isSelectionMode) {
                                _toggleSelection(income.id!);
                              } else {
                                Navigator.of(context)
                                    .push(
                                      MaterialPageRoute(
                                        builder: (_) => IncomeDetailScreen(income: income),
                                      ),
                                    )
                                    .then((_) => _loadIncomes());
                              }
                            },
                            leading: _isSelectionMode
                                ? Checkbox(
                                    value: isSelected,
                                    onChanged: (_) => _toggleSelection(income.id!),
                                    activeColor: Theme.of(context).colorScheme.tertiary,
                                  )
                                : Container(
                                    padding: const EdgeInsets.all(4),
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                        colors: [
                                          Theme.of(context).colorScheme.tertiary.withOpacity(0.2),
                                          Theme.of(context).colorScheme.tertiary.withOpacity(0.1),
                                        ],
                                      ),
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(
                                        color: Theme.of(context).colorScheme.tertiary.withOpacity(0.3),
                                        width: 1,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Theme.of(context).colorScheme.tertiary.withOpacity(0.15),
                                          blurRadius: 4,
                                          offset: const Offset(0, 1),
                                        ),
                                      ],
                                    ),
                                    child: Icon(
                                      Icons.trending_up,
                                      color: Theme.of(context).colorScheme.tertiary,
                                      size: 22,
                                    ),
                                  ),
                            title: Text(
                              income.title,
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: Theme.of(context).colorScheme.onSurface,
                                letterSpacing: 0.2,
                              ),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 4),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 1),
                                  decoration: BoxDecoration(
                                    color: Theme.of(context).colorScheme.tertiaryContainer.withOpacity(0.6),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: Theme.of(context).colorScheme.tertiary.withOpacity(0.2),
                                      width: 0.5,
                                    ),
                                  ),
                                  child: Text(
                                    income.category,
                                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: Theme.of(context).colorScheme.tertiary,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                LocalizedDateText(
                                  income.date,
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: Theme.of(context).colorScheme.outline,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                            trailing: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    Theme.of(context).colorScheme.tertiary.withOpacity(0.15),
                                    Theme.of(context).colorScheme.tertiary.withOpacity(0.05),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: Theme.of(context).colorScheme.tertiary.withOpacity(0.3),
                                  width: 1,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Theme.of(context).colorScheme.tertiary.withOpacity(0.1),
                                    blurRadius: 3,
                                    offset: const Offset(0, 1),
                                  ),
                                ],
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    '+${Currencies.symbols[_selectedCurrency] ?? '\$'}${income.amount.toStringAsFixed(2)}',
                                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w700,
                                      color: Theme.of(context).colorScheme.tertiary,
                                      letterSpacing: 0.3,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ));
                      },
                    ),
                  );
                }
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.error_outline,
                        size: 64,
                        color: Theme.of(context).colorScheme.error,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        AppLocalizations.of(context)?.translate('error') ?? 'Error',
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 8),
                      ElevatedButton(
                        onPressed: _loadIncomes,
                        child: Text(AppLocalizations.of(context)?.translate('retry') ?? 'Retry'),
                      ),
                    ],
                  ),
                );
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
                    builder: (_) => const AddEditIncomeScreen(),
                  ),
                )
                    .then((_) => _loadIncomes());
              },
              tooltip: 'Add Income',
              backgroundColor: Theme.of(context).colorScheme.primary,
              elevation: 16,
              child: const Icon(Icons.add),
            ),
    );
  }
}