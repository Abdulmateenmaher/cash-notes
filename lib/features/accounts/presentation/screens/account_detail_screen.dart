import 'package:cash_notes/core/database/database_manager.dart';
import 'package:flutter/material.dart';
import 'package:cash_notes/core/localization/app_localizations.dart';
import 'package:cash_notes/core/services/settings_service.dart';
import 'package:cash_notes/core/constants/currencies.dart';
import 'package:cash_notes/core/widgets/localized_date_text.dart';

class AccountDetailScreen extends StatefulWidget {
  final Map<String, dynamic> account;

  const AccountDetailScreen({super.key, required this.account});

  @override
  State<AccountDetailScreen> createState() => _AccountDetailScreenState();
}

class _AccountDetailScreenState extends State<AccountDetailScreen> {
  List<Map<String, dynamic>> _transactions = [];
  double _totalBalance = 0.0;
  double _creditedAmount = 0.0;
  double _debitedAmount = 0.0;
  String _selectedCurrency = 'AFN';
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() async {
    setState(() => _isLoading = true);
    
    final currency = await SettingsService.getCurrency();
    final accountId = widget.account['id'];
    
    // Get expenses
    final expenses = await DatabaseManager().expensesDatabaseHelper.readExpensesByAccount(accountId);
    final incomes = await DatabaseManager().incomeDatabaseHelper.readAllIncomes();
    final accountIncomes = incomes.where((income) => income.accountId == accountId).toList();
    
    // Calculate amounts
    final initialBalance = widget.account['balance'] ?? 0.0;
    final totalIncome = accountIncomes.fold<double>(0.0, (sum, income) => sum + income.amount);
    final totalExpenses = expenses.fold<double>(0.0, (sum, expense) => sum + expense.amount);
    
    // Combine transactions
    List<Map<String, dynamic>> allTransactions = [];
    
    // Add expenses
    for (var expense in expenses) {
      allTransactions.add({
        'type': 'expense',
        'id': expense.id,
        'title': expense.title,
        'amount': expense.amount,
        'date': expense.date,
        'category': expense.category,
      });
    }
    
    // Add incomes
    for (var income in accountIncomes) {
      allTransactions.add({
        'type': 'income',
        'id': income.id,
        'title': income.title,
        'amount': income.amount,
        'date': income.date,
        'category': income.category,
      });
    }
    
    // Sort by date (newest first)
    allTransactions.sort((a, b) => b['date'].compareTo(a['date']));
    
    if (mounted) {
      setState(() {
        _selectedCurrency = currency;
        _transactions = allTransactions;
        _totalBalance = initialBalance + totalIncome;
        _creditedAmount = totalIncome;
        _debitedAmount = totalExpenses;
        _isLoading = false;
      });
    }
  }

  Widget _buildSummaryCard() {
    DateTime? startDate = widget.account['start_date'] != null ? DateTime.parse(widget.account['start_date']) : null;
    DateTime? endDate = widget.account['end_date'] != null ? DateTime.parse(widget.account['end_date']) : null;
    
    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Text(
              widget.account['name'],
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Column(
                  children: [
                    Text(
                      AppLocalizations.of(context)?.translate('total_balance') ?? 'Total Balance',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    Text(
                      '${Currencies.symbols[widget.account['currency']]}${_totalBalance.toStringAsFixed(2)}',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: _totalBalance >= 0 ? Colors.green : Colors.red,
                      ),
                    ),
                  ],
                ),
                Column(
                  children: [
                    Text(
                      AppLocalizations.of(context)?.translate('credited') ?? 'Credited',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    Text(
                      '${Currencies.symbols[widget.account['currency']]}${_creditedAmount.toStringAsFixed(2)}',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                    ),
                  ],
                ),
                Column(
                  children: [
                    Text(
                      AppLocalizations.of(context)?.translate('debited') ?? 'Debited',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    Text(
                      '${Currencies.symbols[widget.account['currency']]}${_debitedAmount.toStringAsFixed(2)}',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.red,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Start and end date information
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (startDate != null) ...[
                  Row(
                    children: [
                      const Icon(Icons.play_arrow, size: 16, color: Colors.blue),
                      const SizedBox(width: 8),
                      Text('Start Date:', style: Theme.of(context).textTheme.bodySmall),
                      const SizedBox(width: 8),
                      LocalizedDateText(startDate),
                    ],
                  ),
                ],
                if (endDate != null) ...[
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.flag, size: 16, color: Colors.red),
                      const SizedBox(width: 8),
                      Text('End Date:', style: Theme.of(context).textTheme.bodySmall),
                      const SizedBox(width: 8),
                      LocalizedDateText(endDate),
                    ],
                  ),
                ],
                if (startDate == null && endDate == null) ...[
                  const SizedBox(height: 4),
                  Text('No dates set', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey)),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTransactionItem(Map<String, dynamic> transaction) {
    final isIncome = transaction['type'] == 'income';
    final amount = transaction['amount'] as double;
    
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: isIncome ? Colors.green.withValues(alpha: 0.1) : Colors.red.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            isIncome ? Icons.trending_up : Icons.trending_down,
            color: isIncome ? Colors.green : Colors.red,
          ),
        ),
        title: Text(transaction['title']),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(transaction['category']),
            LocalizedDateText(
              transaction['date'],
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.outline,
              ),
            ),
          ],
        ),
        trailing: Text(
          '${isIncome ? '+' : '-'}${Currencies.symbols[widget.account['currency']]}${amount.toStringAsFixed(2)}',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: isIncome ? Colors.green : Colors.red,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.account['name']),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () => _showEditAccountDialog(),
          ),
          IconButton(
            icon: const Icon(Icons.delete, color: Colors.red),
            onPressed: _showDeleteAccountDialog,
            tooltip: 'Delete Account',
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadData,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                _buildSummaryCard(),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      Text(
                        AppLocalizations.of(context)?.translate('transaction_history') ?? 'Transaction History',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '${_transactions.length} transactions',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.outline,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: _transactions.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.history,
                                size: 64,
                                color: Theme.of(context).colorScheme.outline,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                AppLocalizations.of(context)?.translate('no_transactions') ?? 'No transactions yet',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          itemCount: _transactions.length,
                          itemBuilder: (context, index) {
                            return _buildTransactionItem(_transactions[index]);
                          },
                        ),
                ),
              ],
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showEditAccountDialog(),
        child: const Icon(Icons.edit),
      ),
    );
  }

  void _showEditAccountDialog() async {
    final nameController = TextEditingController(text: widget.account['name']);
    final balanceController = TextEditingController(text: widget.account['balance'].toString());
    String selectedType = widget.account['type'] ?? 'Cash';
    String selectedCurrency = widget.account['currency'] ?? 'AFN';
    DateTime? startDate = widget.account['start_date'] != null ? DateTime.parse(widget.account['start_date']) : null;
    DateTime? endDate = widget.account['end_date'] != null ? DateTime.parse(widget.account['end_date']) : null;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Edit Account'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: 'Name',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: balanceController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Initial Balance',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: TextEditingController(text: selectedType),
                  enabled: false,
                  decoration: const InputDecoration(
                    labelText: 'Account Type',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: selectedCurrency,
                  decoration: const InputDecoration(
                    labelText: 'Currency',
                    border: OutlineInputBorder(),
                  ),
                  items: [
                    {'key': 'AFN', 'name': 'Afghani'},
                    {'key': 'USD', 'name': 'US Dollar'},
                    {'key': 'EUR', 'name': 'Euro'},
                  ].map((entry) {
                    return DropdownMenuItem(
                      value: entry['key'],
                      child: Text(entry['name'] as String),
                    );
                  }).toList(),
                  onChanged: (value) => setDialogState(() => selectedCurrency = value!),
                ),
                const SizedBox(height: 16),
                ListTile(
                  title: const Text('Start Date'),
                  subtitle: startDate != null ? Text('${startDate!.year}-${startDate!.month}-${startDate!.day}') : const Text('Not set'),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () async {
                    final pickedDate = await showDatePicker(
                      context: context,
                      initialDate: startDate ?? DateTime.now(),
                      firstDate: DateTime(2020),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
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
                  subtitle: endDate != null ? Text('${endDate!.year}-${endDate!.month}-${endDate!.day}') : const Text('Not set'),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () async {
                    final firstDate = startDate ?? DateTime(2020);
                    final pickedDate = await showDatePicker(
                      context: context,
                      initialDate: endDate ?? firstDate,
                      firstDate: firstDate,
                      lastDate: DateTime.now().add(const Duration(days: 365)),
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
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                if (nameController.text.isNotEmpty) {
                  await DatabaseManager().accountsDatabaseHelper.updateAccount(widget.account['id'], {
                    'name': nameController.text,
                    'type': selectedType,
                    'balance': double.tryParse(balanceController.text) ?? 0.0,
                    'currency': selectedCurrency,
                    'start_date': startDate?.toIso8601String(),
                    'end_date': endDate?.toIso8601String(),
                  });
                  Navigator.pop(context);
                  Navigator.pop(context); // Go back to accounts list
                  // Show a message or refresh the parent screen
                }
              },
              child: const Text('Update'),
            ),
          ],
        ),
      ),
    );
  }

  void _showDeleteAccountDialog() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Account'),
        content: Text('Are you sure you want to delete "${widget.account['name']}"? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Delete',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await DatabaseManager().accountsDatabaseHelper.deleteAccount(widget.account['id']);
      Navigator.of(context).pop(); // Go back to accounts list
      // Show a success message
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Account deleted successfully'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }
}