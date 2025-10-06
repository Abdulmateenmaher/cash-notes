import 'package:cash_notes/core/database/database_manager.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cash_notes/core/database/database_helper.dart';
import 'package:cash_notes/core/localization/app_localizations.dart';
import 'package:cash_notes/core/services/settings_service.dart';
import 'package:cash_notes/core/widgets/custom_app_bar.dart';
import 'package:cash_notes/core/constants/currencies.dart';
import 'package:cash_notes/core/widgets/localized_date_text.dart';
import 'package:cash_notes/core/widgets/date_picker_dialogs.dart';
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
  Set<int> _selectedItems = {};
  bool _isSelectionMode = false;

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

  void _showEditAccountDialog(Map<String, dynamic> account) async {
    final nameController = TextEditingController(text: account['name']);
    final balanceController =
        TextEditingController(text: account['balance'].toString());
    String selectedType = account['type'] ?? 'Cash';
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
                  value: selectedCurrency,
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
                  title: Text('Start Date'),
                  subtitle: startDate != null
                      ? LocalizedDateText(startDate!)
                      : Text('Not set'),
                  trailing: Icon(Icons.calendar_today),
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
                  title: Text('End Date'),
                  subtitle: endDate != null
                      ? LocalizedDateText(endDate!)
                      : Text('Not set'),
                  trailing: Icon(Icons.calendar_today),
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

  void _showAddAccountDialog() async {
    final nameController = TextEditingController();
    final balanceController = TextEditingController();
    String selectedType = 'Cash';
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
                  value: selectedCurrency,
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
                  title: Text('Start Date'),
                  subtitle: startDate != null
                      ? LocalizedDateText(startDate!)
                      : Text('Not set'),
                  trailing: Icon(Icons.calendar_today),
                  onTap: () async {
                    final pickedDate = await showShamsiDatePickerDialog(
                      context,
                      initialDate: DateTime.now(),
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
                  title: Text('End Date'),
                  subtitle: endDate != null
                      ? LocalizedDateText(endDate!)
                      : Text('Not set'),
                  trailing: Icon(Icons.calendar_today),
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

  Widget _buildSummaryWidget() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          Column(
            children: [
              Text(
                  AppLocalizations.of(context)?.translate('total_expenses') ??
                      'Total Expenses',
                  style: TextStyle(color: Colors.white70, fontSize: 12)),
              Text(
                  '${Currencies.symbols[_selectedCurrency]}${_accounts.fold<double>(0.0, (sum, acc) => sum + (acc['balance'] ?? 0.0)).toStringAsFixed(2)}',
                  style: TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold)),
            ],
          ),
          Column(
            children: [
              Text(
                  AppLocalizations.of(context)?.translate('total_debited') ??
                      'Total Debited',
                  style: TextStyle(color: Colors.white70, fontSize: 12)),
              Text(
                  '${Currencies.symbols[_selectedCurrency]}${_debitedAmounts.values.fold<double>(0.0, (sum, amount) => sum + amount).toStringAsFixed(2)}',
                  style: TextStyle(
                      color: Colors.red.shade200, fontWeight: FontWeight.bold)),
            ],
          ),
          Column(
            children: [
              Text(
                  AppLocalizations.of(context)?.translate('initial_balance') ??
                      'Current Balance',
                  style: TextStyle(color: Colors.white70, fontSize: 12)),
              Text(
                  '${Currencies.symbols[_selectedCurrency]}${(_accounts.fold<double>(0.0, (sum, acc) => sum + (acc['balance'] ?? 0.0)) - _debitedAmounts.values.fold<double>(0.0, (sum, amount) => sum + amount)).toStringAsFixed(2)}',
                  style: TextStyle(
                      color: Colors.green.shade200,
                      fontWeight: FontWeight.bold)),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _isSelectionMode
          ? AppBar(
              title: Text('${_selectedItems.length} selected'),
              leading: IconButton(
                icon: const Icon(Icons.close),
                onPressed: _exitSelectionMode,
              ),
              actions: [
                IconButton(
                  icon: const Icon(Icons.delete),
                  onPressed:
                      _selectedItems.isNotEmpty ? _showMultiDeleteDialog : null,
                ),
              ],
            )
          : CustomAppBar(
              title: AppLocalizations.of(context)?.translate('accounts') ??
                  'Accounts',
              summaryWidget: _buildSummaryWidget(),
            ),
      body: ListView.builder(
        controller: widget.scrollController,
        padding: const EdgeInsets.all(16),
        itemCount: _accounts.length,
        itemBuilder: (context, index) {
          final account = _accounts[index];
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
            child: Container(
              decoration: isSelected
                  ? BoxDecoration(
                      color:
                          Theme.of(context).primaryColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    )
                  : null,
              child: Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: _isSelectionMode
                      ? Checkbox(
                          value: isSelected,
                          onChanged: (_) => _toggleSelection(account['id']),
                        )
                      : CircleAvatar(
                          backgroundColor:
                              Theme.of(context).colorScheme.primaryContainer,
                          child: Icon(
                            account['type'] == 'Cash'
                                ? Icons.account_balance_wallet
                                : account['type'] == 'Bank'
                                    ? Icons.account_balance
                                    : Icons.savings,
                            color: Theme.of(context)
                                .colorScheme
                                .onPrimaryContainer,
                          ),
                        ),
                  title: Text(account['name']),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                          '${AppLocalizations.of(context)?.translate('current_balance') ?? 'Current Balance'}: ${Currencies.symbols[account['currency']]}${currentBalance.toStringAsFixed(2)}'),
                      Text(
                          '${AppLocalizations.of(context)?.translate('income') ?? 'Income'}: ${Currencies.symbols[account['currency']]}${incomeAmount.toStringAsFixed(2)}'),
                      Text(
                          '${AppLocalizations.of(context)?.translate('expenses') ?? 'Expenses'}: ${Currencies.symbols[account['currency']]}${debitedAmount.toStringAsFixed(2)}'),
                    ],
                  ),
                  trailing: _isSelectionMode
                      ? null
                      : PopupMenuButton(
                          itemBuilder: (context) => [
                            PopupMenuItem(
                              value: 'edit',
                              child: Row(
                                children: [
                                  const Icon(Icons.edit),
                                  const SizedBox(width: 8),
                                  Text(AppLocalizations.of(context)
                                          ?.translate('edit') ??
                                      'Edit'),
                                ],
                              ),
                            ),
                            PopupMenuItem(
                              value: 'delete',
                              child: Row(
                                children: [
                                  const Icon(Icons.delete, color: Colors.red),
                                  const SizedBox(width: 8),
                                  Text(AppLocalizations.of(context)
                                          ?.translate('delete') ??
                                      'Delete'),
                                ],
                              ),
                            ),
                          ],
                          onSelected: (value) async {
                            if (value == 'edit') {
                              _showEditAccountDialog(account);
                            } else if (value == 'delete') {
                              final confirm = await showDialog<bool>(
                                context: context,
                                builder: (context) => AlertDialog(
                                  title: Text(AppLocalizations.of(context)
                                          ?.translate('delete_account') ??
                                      'Delete Account'),
                                  content: Text(AppLocalizations.of(context)
                                          ?.translate(
                                              'delete_account_confirm') ??
                                      'Are you sure you want to delete this account?'),
                                  actions: [
                                    TextButton(
                                      onPressed: () =>
                                          Navigator.pop(context, false),
                                      child: Text(AppLocalizations.of(context)
                                              ?.translate('cancel') ??
                                          'Cancel'),
                                    ),
                                    TextButton(
                                      onPressed: () =>
                                          Navigator.pop(context, true),
                                      child: Text(AppLocalizations.of(context)
                                              ?.translate('delete') ??
                                          'Delete'),
                                    ),
                                  ],
                                ),
                              );
                              if (confirm == true) {
                                await DatabaseManager().accountsDatabaseHelper
                                    .deleteAccount(account['id']);
                                _loadData();
                              }
                            }
                          },
                        ),
                ),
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
