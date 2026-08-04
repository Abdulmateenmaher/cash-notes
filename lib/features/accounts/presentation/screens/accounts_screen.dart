import 'package:cash_notes/core/database/database_manager.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cash_notes/core/localization/app_localizations.dart';
import 'package:cash_notes/core/services/settings_service.dart';
import 'package:cash_notes/core/widgets/custom_app_bar.dart';
import 'package:cash_notes/core/constants/currencies.dart';
import 'package:cash_notes/core/widgets/localized_date_text.dart';
import 'package:cash_notes/core/widgets/date_picker_dialogs.dart';
import 'package:cash_notes/core/widgets/summary_card.dart';
import 'package:cash_notes/core/widgets/enhanced_3d_components.dart';
import 'account_detail_screen.dart';
class AccountsScreen extends StatefulWidget {
  final ScrollController? scrollController;
  const AccountsScreen({super.key, this.scrollController});

  @override
  State<AccountsScreen> createState() => _AccountsScreenState();
}

class _AccountsScreenState extends State<AccountsScreen> {
  String _selectedCurrency = 'AFN';
  List<Map<String, dynamic>> _accounts = [];
  Map<int, double> _debitedAmounts = {};
  Map<int, double> _incomeAmounts = {};
  final Set<int> _selectedItems = {};
  bool _isSelectionMode = false;

// Filter states - reusing _selectedAccountType for account selection
  String? _selectedAccountType;
  String? _selectedCurrencyFilter;
  DateTimeRange? _dateRange;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() async {
    final currency = await SettingsService.getCurrency();
    final accounts = await DatabaseManager().accountsDatabaseHelper.readAllAccounts();
    final Map<int, double> debitedAmounts = {};
    final Map<int, double> incomeAmounts = {};

    for (var account in accounts) {
      final debited =
          await DatabaseManager().accountsDatabaseHelper.getAccountExpenses(account['id']);
      final income =
          await DatabaseManager().accountsDatabaseHelper.getAccountIncome(account['id']);
      debitedAmounts[account['id']] = debited;
      incomeAmounts[account['id']] = income;
    }

    setState(() {
      _selectedCurrency = currency;
      _accounts = accounts;
      _debitedAmounts = debitedAmounts;
      _incomeAmounts = incomeAmounts;
    });
  }

  List<Map<String, dynamic>> get _filteredAccounts {
    return _accounts.where((account) {
      // Account filter - filter by specific account selection
      if (_selectedAccountType != null && account['id'].toString() != _selectedAccountType) {
        return false;
      }
      
      // Currency filter
      if (_selectedCurrencyFilter != null && account['currency'] != _selectedCurrencyFilter) {
        return false;
      }
      
      // Date range filter
      if (_dateRange != null) {
        final startDate = account['start_date'] != null ? DateTime.parse(account['start_date']) : null;
        final endDate = account['end_date'] != null ? DateTime.parse(account['end_date']) : null;
        
        // If account has no date range, include it
        if (startDate == null && endDate == null) return true;
        
        // Check if account date range overlaps with filter date range
        final filterStart = _dateRange!.start;
        final filterEnd = _dateRange!.end;
        
        if (startDate != null && startDate.isAfter(filterEnd)) return false;
        if (endDate != null && endDate.isBefore(filterStart)) return false;
        
        return true;
      }
      
      return true;
    }).toList();
  }

  void _showMultiDeleteDialog() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete ${_selectedItems.length} accounts'),
        content: Text(
            'Are you sure you want to delete ${_selectedItems.length} selected accounts?'),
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
        await DatabaseManager().accountsDatabaseHelper.deleteAccount(id);
      }
      setState(() {
        _selectedItems.clear();
        _isSelectionMode = false;
      });
      _loadData();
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
    final allItemsSelected = _selectedItems.length == _filteredAccounts.length;
    
    setState(() {
      if (allItemsSelected) {
        // Deselect all
        _selectedItems.clear();
      } else {
        // Select all
        _selectedItems.clear();
        for (var account in _filteredAccounts) {
          _selectedItems.add(account['id']);
        }
      }
    });
  }

  void _showEditAccountDialog(Map<String, dynamic> account) async {
    final nameController = TextEditingController(text: account['name']);
    final balanceController =
        TextEditingController(text: account['balance'].toString());
    String selectedType = account['type'] ?? 'Both';
    String selectedCurrency = account['currency'] ?? 'AFN';
    DateTime? startDate = account['start_date'] != null ? DateTime.parse(account['start_date']) : null;
    DateTime? endDate = account['end_date'] != null ? DateTime.parse(account['end_date']) : null;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(AppLocalizations.of(context)?.translate('edit_account') ??
              'Edit Account'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  textDirection: TextDirection.ltr,
                  decoration: InputDecoration(
                    labelText:
                        AppLocalizations.of(context)?.translate('name') ?? 'Name',
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: balanceController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: AppLocalizations.of(context)
                            ?.translate('initial_balance') ??
                        'Initial Balance',
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: selectedType,
                  decoration: const InputDecoration(
                    labelText: 'Account Type',
                    border: OutlineInputBorder(),
                  ),
                  items: [
                    DropdownMenuItem<String>(
                      value: 'Expenses',
                      child: Row(
                        children: [
                          Icon(Icons.money_off, color: Color(0xFFFF5722)),
                          const SizedBox(width: 8),
                          Text('Expenses'),
                        ],
                      ),
                    ),
                    DropdownMenuItem<String>(
                      value: 'Incomes',
                      child: Row(
                        children: [
                          Icon(Icons.attach_money, color: Color(0xFF4CAF50)),
                          const SizedBox(width: 8),
                          Text('Incomes'),
                        ],
                      ),
                    ),
                    DropdownMenuItem<String>(
                      value: 'Both',
                      child: Row(
                        children: [
                          Icon(Icons.account_balance_wallet, color: Color(0xFF2196F3)),
                          const SizedBox(width: 8),
                          Text('Both'),
                        ],
                      ),
                    ),
                  ],
                  onChanged: (value) =>
                      setDialogState(() => selectedType = value!),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: selectedCurrency,
                  decoration: InputDecoration(
                    labelText:
                        AppLocalizations.of(context)?.translate('currency') ??
                            'Currency',
                    border: const OutlineInputBorder(),
                  ),
                  items: Currencies.currencies.entries.map((entry) {
                    return DropdownMenuItem(
                      value: entry.key,
                      child: Text(
                          '${entry.value} (${Currencies.symbols[entry.key]})'),
                    );
                  }).toList(),
                  onChanged: (value) =>
                      setDialogState(() => selectedCurrency = value!),
                ),
                const SizedBox(height: 16),
                ListTile(
                  title: const Text('Start Date'),
                  subtitle: startDate != null
                      ? LocalizedDateText(startDate!)
                      : const Text('Not set'),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () async {
                    final pickedDate = await showShamsiDatePickerDialog(
                      context,
                      initialDate: startDate ?? DateTime.now(),
                      language: Localizations.localeOf(context).languageCode,
                    );
                    if (pickedDate != null) {
                      setDialogState(() {
                        startDate = pickedDate;
                        if (endDate != null && endDate!.isBefore(startDate!)) {
                          endDate = startDate;
                        }
                      });
                    }
                  },
                ),
                ListTile(
                  title: const Text('End Date'),
                  subtitle: endDate != null
                      ? LocalizedDateText(endDate!)
                      : const Text('Not set'),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () async {
                    final firstDate = startDate ?? DateTime(2020);
                    final pickedDate = await showShamsiDatePickerDialog(
                      context,
                      initialDate: endDate ?? firstDate,
                      language: Localizations.localeOf(context).languageCode,
                    );
                    if (pickedDate != null) {
                      setDialogState(() {
                        endDate = pickedDate;
                        if (startDate != null && pickedDate.isBefore(startDate!)) {
                          startDate = pickedDate;
                        }
                      });
                    }
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(AppLocalizations.of(context)?.translate('cancel') ??
                  'Cancel'),
            ),
            TextButton(
              onPressed: () async {
                if (nameController.text.isNotEmpty) {
                  await DatabaseManager().accountsDatabaseHelper.updateAccount(account['id'], {
                    'name': nameController.text,
                    'type': selectedType,
                    'balance': double.tryParse(balanceController.text) ?? 0.0,
                    'currency': selectedCurrency,
                    'start_date': startDate?.toIso8601String(),
                    'end_date': endDate?.toIso8601String(),
                  });
                  Navigator.pop(context);
                  _loadData();
                }
              },
              child: Text(AppLocalizations.of(context)?.translate('update') ??
                  'Update'),
            ),
          ],
        ),
      ),
    );
  }

  void _showDeleteAccountDialog(Map<String, dynamic> account) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppLocalizations.of(context)?.translate('delete_account') ??
            'Delete Account'),
        content: Text(AppLocalizations.of(context)?.translate('delete_account_confirm') ??
            'Are you sure you want to delete this account?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(AppLocalizations.of(context)?.translate('cancel') ?? 'Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              AppLocalizations.of(context)?.translate('delete') ?? 'Delete',
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await DatabaseManager().accountsDatabaseHelper.deleteAccount(account['id']);
      _loadData();
    }
  }

  void _showAddAccountDialog() async {
    final nameController = TextEditingController();
    final balanceController = TextEditingController();
    String selectedType = 'Both';
    String selectedCurrency = 'AFN';
    DateTime? startDate;
    DateTime? endDate;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(AppLocalizations.of(context)?.translate('add_account') ??
              'Add Account'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  textDirection: TextDirection.ltr,
                  decoration: InputDecoration(
                    labelText:
                        AppLocalizations.of(context)?.translate('name') ?? 'Name',
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: balanceController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText:
                        AppLocalizations.of(context)?.translate('amount') ??
                            'Initial Amount',
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: selectedType,
                  decoration: InputDecoration(
                    labelText: 'Account Type',
                    border: const OutlineInputBorder(),
                  ),
                  items: [
                    DropdownMenuItem<String>(
                      value: 'Expenses',
                      child: Row(
                        children: [
                          Icon(Icons.money_off, color: Color(0xFFFF5722)),
                          const SizedBox(width: 8),
                          Text('Expenses'),
                        ],
                      ),
                    ),
                    DropdownMenuItem<String>(
                      value: 'Incomes',
                      child: Row(
                        children: [
                          Icon(Icons.attach_money, color: Color(0xFF4CAF50)),
                          const SizedBox(width: 8),
                          Text('Incomes'),
                        ],
                      ),
                    ),
                    DropdownMenuItem<String>(
                      value: 'Both',
                      child: Row(
                        children: [
                          Icon(Icons.account_balance_wallet, color: Color(0xFF2196F3)),
                          const SizedBox(width: 8),
                          Text('Both'),
                        ],
                      ),
                    ),
                  ],
                  onChanged: (value) =>
                      setDialogState(() => selectedType = value!),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: selectedCurrency,
                  decoration: InputDecoration(
                    labelText:
                        AppLocalizations.of(context)?.translate('currency') ??
                            'Currency',
                    border: const OutlineInputBorder(),
                  ),
                  items: Currencies.currencies.entries.map((entry) {
                    return DropdownMenuItem(
                      value: entry.key,
                      child: Text(
                          '${entry.value} (${Currencies.symbols[entry.key]})'),
                    );
                  }).toList(),
                  onChanged: (value) =>
                      setDialogState(() => selectedCurrency = value!),
                ),
                const SizedBox(height: 16),
                ListTile(
                  title: const Text('Start Date'),
                  subtitle: startDate != null
                      ? LocalizedDateText(startDate!)
                      : const Text('Not set'),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () async {
                    final pickedDate = await showShamsiDatePickerDialog(
                      context,
                      initialDate: startDate ?? DateTime.now(),
                      language: Localizations.localeOf(context).languageCode,
                    );
                    if (pickedDate != null) {
                      setDialogState(() {
                        startDate = pickedDate;
                        if (endDate != null && endDate!.isBefore(startDate!)) {
                          endDate = startDate;
                        }
                      });
                    }
                  },
                ),
                ListTile(
                  title: const Text('End Date'),
                  subtitle: endDate != null
                      ? LocalizedDateText(endDate!)
                      : const Text('Not set'),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () async {
                    final firstDate = startDate ?? DateTime(2020);
                    final pickedDate = await showShamsiDatePickerDialog(
                      context,
                      initialDate: endDate ?? firstDate,
                      language: Localizations.localeOf(context).languageCode,
                    );
                    if (pickedDate != null) {
                      setDialogState(() => endDate = pickedDate);
                    }
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(AppLocalizations.of(context)?.translate('cancel') ??
                  'Cancel'),
            ),
            TextButton(
              onPressed: () async {
                if (nameController.text.isNotEmpty) {
                  await DatabaseManager().accountsDatabaseHelper.createAccount({
                    'name': nameController.text,
                    'type': selectedType,
                    'balance': double.tryParse(balanceController.text) ?? 0.0,
                    'currency': selectedCurrency,
                    'start_date': startDate?.toIso8601String(),
                    'end_date': endDate?.toIso8601String(),
                  });
                  Navigator.pop(context);
                  _loadData();
                }
              },
              child:
                  Text(AppLocalizations.of(context)?.translate('add') ?? 'Add'),
            ),
          ],
        ),
      ),
    );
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
    }
  }

  Widget _buildSummaryWidget() {
    final filteredAccounts = _filteredAccounts;
    final totalBalance = filteredAccounts.fold<double>(0.0, (sum, acc) => sum + (acc['balance'] ?? 0.0));
    final totalDebited = filteredAccounts.where((acc) => _debitedAmounts.containsKey(acc['id']))
        .fold<double>(0.0, (sum, acc) => sum + (_debitedAmounts[acc['id']] ?? 0.0));
    final currentBalance = totalBalance - totalDebited;

    return SummaryCard(
      items: [
        SummaryItem(
          label: AppLocalizations.of(context)?.translate('initial_balance') ?? 'Initial Balance',
          value: '${Currencies.symbols[_selectedCurrency]}${totalBalance.toStringAsFixed(2)}',
          valueColor: Theme.of(context).colorScheme.onSurface,
        ),
        SummaryItem(
          label: AppLocalizations.of(context)?.translate('total_expenses') ?? 'Total Debited',
          value: '${Currencies.symbols[_selectedCurrency]}${totalDebited.toStringAsFixed(2)}',
          valueColor: Theme.of(context).colorScheme.error,
        ),
        SummaryItem(
          label: AppLocalizations.of(context)?.translate('current_balance') ?? 'Current Balance',
          value: '${Currencies.symbols[_selectedCurrency]}${currentBalance.toStringAsFixed(2)}',
          valueColor: Theme.of(context).colorScheme.tertiary,
        ),
      ],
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
                value: _selectedAccountType, // Reusing this variable for account selection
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
                  setState(() => _selectedAccountType = value); // Reusing the variable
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
              child: DropdownButtonFormField<String>(
                value: _selectedCurrencyFilter,
                decoration: InputDecoration(
                  labelText: AppLocalizations.of(context)?.translate('currency') ?? 'Currency',
                  prefixIcon: Icon(Icons.currency_exchange, size: 16, color: Theme.of(context).colorScheme.primary),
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
                      AppLocalizations.of(context)?.translate('all_currencies') ?? 'All Currencies',
                      style: TextStyle(fontSize: 11, color: Theme.of(context).colorScheme.onSurface),
                    ),
                  ),
                  ...Currencies.currencies.entries.map((entry) => DropdownMenuItem(
                    value: entry.key,
                    child: Text(
                      '${entry.value} (${Currencies.symbols[entry.key]})',
                      style: TextStyle(fontSize: 11, color: Theme.of(context).colorScheme.onSurface),
                    ),
                  )),
                ],
                onChanged: (value) {
                  setState(() => _selectedCurrencyFilter = value);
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
                });
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.errorContainer,
                foregroundColor: Theme.of(context).colorScheme.onErrorContainer,
                padding: const EdgeInsets.all(8),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: Icon(Icons.clear, size: 14, color: Theme.of(context).colorScheme.onErrorContainer),
            ),
          ] else ...[
            const SizedBox(width: 4),
            Enhanced3DButton(
              onPressed: _selectDateRange,
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                foregroundColor: Theme.of(context).colorScheme.onPrimaryContainer,
                padding: const EdgeInsets.all(8),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: Icon(Icons.date_range, size: 14, color: Theme.of(context).colorScheme.onPrimaryContainer),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildAccountInfoRow(String label, String value, Color valueColor) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
            fontSize: 12,
          ),
        ),
        Text(
          value,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: valueColor,
            fontWeight: FontWeight.w600,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final filteredAccounts = _filteredAccounts;
    
    return Scaffold(
      appBar: (_isSelectionMode
          ? AppBar(
              title: Text('${_selectedItems.length} ${AppLocalizations.of(context)?.translate('selected') ?? 'selected'}'),
              leading: IconButton(
                icon: const Icon(Icons.close),
                onPressed: _exitSelectionMode,
              ),
              actions: [
                IconButton(
                  icon: Icon(
                    _selectedItems.length == _filteredAccounts.length && _filteredAccounts.isNotEmpty
                        ? Icons.deselect
                        : Icons.select_all,
                  ),
                  onPressed: _selectAllItems,
                  tooltip: _selectedItems.length == _filteredAccounts.length && _filteredAccounts.isNotEmpty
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
                  title: AppLocalizations.of(context)?.translate('accounts') ??
                      'Accounts',
                  actions: [],
                  summaryWidget: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxHeight: 150,
                      minHeight: 100,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: _buildSummaryWidget(),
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
            )) as PreferredSizeWidget?,
      body: ListView.builder(
        controller: widget.scrollController,
        padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 16),
        itemCount: filteredAccounts.length,
        itemBuilder: (context, index) {
          final account = filteredAccounts[index];
          final debitedAmount = _debitedAmounts[account['id']] ?? 0.0;
          final incomeAmount = _incomeAmounts[account['id']] ?? 0.0;
          final initialBalance = account['balance'] ?? 0.0;
          final currentBalance = initialBalance + incomeAmount - debitedAmount;
          final isSelected = _selectedItems.contains(account['id']);

          return GestureDetector(
            onLongPress: () {
              if (!_isSelectionMode) {
                _startSelectionMode(account['id']);
              }
            },
            child: Enhanced3DListItem(
              enable3DEffects: true,
              onTap: () {
                if (_isSelectionMode) {
                  _toggleSelection(account['id']);
                } else {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => AccountDetailScreen(account: account),
                    ),
                  );
                }
              },
              leading: _isSelectionMode
                  ? Checkbox(
                      value: isSelected,
                      onChanged: (_) => _toggleSelection(account['id']),
                      activeColor: Theme.of(context).colorScheme.primary,
                    )
                  : Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Theme.of(context).colorScheme.primary.withOpacity(0.2),
                            Theme.of(context).colorScheme.primary.withOpacity(0.1),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
                          width: 1,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Theme.of(context).colorScheme.primary.withOpacity(0.15),
                            blurRadius: 4,
                            offset: const Offset(0, 1),
                          ),
                        ],
                      ),
                      child: Icon(
                        account['type'] == 'Cash'
                            ? Icons.account_balance_wallet
                            : account['type'] == 'Bank'
                                ? Icons.account_balance
                                : Icons.savings,
                        color: Theme.of(context).colorScheme.primary,
                        size: 22,
                      ),
                    ),
              title: Text(
                account['name'],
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
                  _buildAccountInfoRow(
                    '${AppLocalizations.of(context)?.translate('current_balance') ?? 'Current Balance'}',
                    '${Currencies.symbols[account['currency']]}${currentBalance.toStringAsFixed(2)}',
                    Theme.of(context).colorScheme.tertiary,
                  ),
                  const SizedBox(height: 2),
                  _buildAccountInfoRow(
                    '${AppLocalizations.of(context)?.translate('income') ?? 'Income'}',
                    '${Currencies.symbols[account['currency']]}${incomeAmount.toStringAsFixed(2)}',
                    Theme.of(context).colorScheme.secondary,
                  ),
                  const SizedBox(height: 2),
                  _buildAccountInfoRow(
                    '${AppLocalizations.of(context)?.translate('expenses') ?? 'Expenses'}',
                    '${Currencies.symbols[account['currency']]}${debitedAmount.toStringAsFixed(2)}',
                    Theme.of(context).colorScheme.error,
                  ),
                ],
              ),
              trailing: _isSelectionMode
                  ? null
                  : Icon(
                      Icons.arrow_forward_ios,
                      size: 16,
                      color: Theme.of(context).colorScheme.outline,
                    ),
            ),
          );
        },
      ),
      floatingActionButton: _isSelectionMode
          ? null
          : FloatingActionButton(
              onPressed: _showAddAccountDialog,
              child: const Icon(Icons.add),
            ),
    );
  }
}
