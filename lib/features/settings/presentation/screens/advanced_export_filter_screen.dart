import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cash_notes/core/database/database_manager.dart';
import 'package:cash_notes/core/database/expenses_database_helper.dart';
import 'package:cash_notes/core/database/income_database_helper.dart';
import 'package:cash_notes/core/localization/app_localizations.dart';
import 'package:cash_notes/core/models/export_filter_criteria.dart';
import 'package:cash_notes/core/widgets/date_picker_dialogs.dart';
import 'package:cash_notes/core/widgets/localized_date_text.dart';

class AdvancedExportFilterScreen extends StatefulWidget {
  final ExportFilterCriteria? initialCriteria;
  final Function(ExportFilterCriteria) onCriteriaChanged;

  const AdvancedExportFilterScreen({
    super.key,
    this.initialCriteria,
    required this.onCriteriaChanged,
  });

  @override
  State<AdvancedExportFilterScreen> createState() => _AdvancedExportFilterScreenState();
}

class _AdvancedExportFilterScreenState extends State<AdvancedExportFilterScreen> {
  late ExportFilterCriteria _criteria;
  
  List<Map<String, dynamic>> _accounts = [];
  List<String> _expenseCategories = [];
  List<String> _incomeCategories = [];
  
  // Controllers for amount range inputs
  final TextEditingController _minAmountController = TextEditingController();
  final TextEditingController _maxAmountController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _criteria = widget.initialCriteria ?? ExportFilterCriteria.all();
    _initializeData();
    _updateAmountControllers();
  }

  @override
  void dispose() {
    _minAmountController.dispose();
    _maxAmountController.dispose();
    super.dispose();
  }

  Future<void> _initializeData() async {
    try {
      // Load accounts
      final accounts = await DatabaseManager().accountsDatabaseHelper.readAllAccounts();
      
      // Load expense categories
      final expenseCategories = await ExpensesDatabaseHelper.getInstance().getCategories();
      
      // Load income categories
      final incomeCategories = await IncomeDatabaseHelper.getInstance().getCategories();
      
      if (mounted) {
        setState(() {
          _accounts = accounts;
          _expenseCategories = expenseCategories;
          _incomeCategories = incomeCategories;
        });
      }
    } catch (e) {
      print('Error loading filter data: $e');
    }
  }

  void _updateAmountControllers() {
    _minAmountController.text = _criteria.minAmount?.toString() ?? '';
    _maxAmountController.text = _criteria.maxAmount?.toString() ?? '';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppLocalizations.of(context)?.translate('advanced_export_filters') ?? 
          'Advanced Export Filters',
        ),
        actions: [
          TextButton(
            onPressed: _resetFilters,
            child: Text(
              AppLocalizations.of(context)?.translate('reset') ?? 'Reset',
              style: TextStyle(color: Theme.of(context).colorScheme.onPrimary),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildFilterSection(
              context,
              AppLocalizations.of(context)?.translate('transaction_type') ?? 'Transaction Type',
              [
                _buildTransactionTypeRadio(TransactionType.both),
                _buildTransactionTypeRadio(TransactionType.expense),
                _buildTransactionTypeRadio(TransactionType.income),
              ],
            ),
            
            const SizedBox(height: 24),
            
            // Account Selection
            _buildFilterSection(
              context,
              AppLocalizations.of(context)?.translate('accounts') ?? 'Accounts',
              [
                _buildCheckboxListTile<bool>(
                  value: _criteria.accountIds == null,
                  title: AppLocalizations.of(context)?.translate('all_accounts') ?? 'All Accounts',
                  subtitle: AppLocalizations.of(context)?.translate('include_all_accounts') ?? 
                      'Include all accounts',
                  onChanged: (value) {
                    setState(() {
                      _criteria = _criteria.copyWith(accountIds: null);
                    });
                  },
                ),
                const Divider(height: 1),
                ..._accounts.map((account) => _buildCheckboxListTile<int>(
                  value: _criteria.accountIds?.contains(account['id']) ?? false,
                  title: account['name'],
                  subtitle: 'ID: ${account['id']}',
                  onChanged: (value) {
                    final currentIds = _criteria.accountIds ?? <int>[];
                    if (value == true) {
                      currentIds.add(account['id']);
                    } else {
                      currentIds.remove(account['id']);
                    }
                    setState(() {
                      _criteria = _criteria.copyWith(
                        accountIds: currentIds.isEmpty ? null : currentIds,
                      );
                    });
                  },
                )),
              ],
            ),
            
            const SizedBox(height: 24),
            
            // Category Selection
            if (_expenseCategories.isNotEmpty || _incomeCategories.isNotEmpty)
              _buildFilterSection(
                context,
                AppLocalizations.of(context)?.translate('categories') ?? 'Categories',
                [
                  _buildCheckboxListTile<bool>(
                    value: _criteria.categories == null,
                    title: AppLocalizations.of(context)?.translate('all_categories') ?? 'All Categories',
                    subtitle: AppLocalizations.of(context)?.translate('include_all_categories') ?? 
                        'Include all categories',
                    onChanged: (value) {
                      setState(() {
                        _criteria = _criteria.copyWith(categories: null);
                      });
                    },
                  ),
                  if (_expenseCategories.isNotEmpty) ...[
                    const Divider(height: 1),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Text(
                        AppLocalizations.of(context)?.translate('expense_categories') ?? 'Expense Categories',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    ..._expenseCategories.map((category) => _buildCheckboxListTile<String>(
                      value: _criteria.categories?.contains(category) ?? false,
                      title: category,
                      onChanged: (value) {
                        final currentCategories = _criteria.categories ?? <String>[];
                        if (value == true) {
                          currentCategories.add(category);
                        } else {
                          currentCategories.remove(category);
                        }
                        setState(() {
                          _criteria = _criteria.copyWith(
                            categories: currentCategories.isEmpty ? null : currentCategories,
                          );
                        });
                      },
                    )),
                  ],
                  if (_incomeCategories.isNotEmpty) ...[
                    const Divider(height: 1),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Text(
                        AppLocalizations.of(context)?.translate('income_categories') ?? 'Income Categories',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    ..._incomeCategories.map((category) => _buildCheckboxListTile<String>(
                      value: _criteria.categories?.contains(category) ?? false,
                      title: category,
                      onChanged: (value) {
                        final currentCategories = _criteria.categories ?? <String>[];
                        if (value == true) {
                          currentCategories.add(category);
                        } else {
                          currentCategories.remove(category);
                        }
                        setState(() {
                          _criteria = _criteria.copyWith(
                            categories: currentCategories.isEmpty ? null : currentCategories,
                          );
                        });
                      },
                    )),
                  ],
                ],
              ),
            
            const SizedBox(height: 24),
            
            // Date Range Selection
            _buildFilterSection(
              context,
              AppLocalizations.of(context)?.translate('date_range') ?? 'Date Range',
              [
                _buildCheckboxListTile<bool>(
                  value: _criteria.dateRange == null,
                  title: AppLocalizations.of(context)?.translate('all_dates') ?? 'All Dates',
                  subtitle: AppLocalizations.of(context)?.translate('include_all_dates') ?? 
                      'Include all dates',
                  onChanged: (value) {
                    setState(() {
                      _criteria = _criteria.copyWith(dateRange: null);
                    });
                  },
                ),
                if (_criteria.dateRange != null) ...[
                  const Divider(height: 1),
                  Padding(
                    padding: const EdgeInsets.all(8),
                    child: Container(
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
                              Text(
                                AppLocalizations.of(context)?.translate('from') ?? 'From: ',
                                style: const TextStyle(fontWeight: FontWeight.w500),
                              ),
                              LocalizedDateText(
                                _criteria.dateRange!.start,
                                style: const TextStyle(color: Colors.blue),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const Icon(Icons.edit_note, size: 16, color: Colors.green),
                              const SizedBox(width: 8),
                              Text(
                                AppLocalizations.of(context)?.translate('to') ?? 'To: ',
                                style: const TextStyle(fontWeight: FontWeight.w500),
                              ),
                              LocalizedDateText(
                                _criteria.dateRange!.end,
                                style: const TextStyle(color: Colors.green),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _selectDateRange,
                    icon: const Icon(Icons.date_range),
                    label: Text(
                      _criteria.dateRange == null
                          ? (AppLocalizations.of(context)?.translate('select_date_range') ?? 
                              'Select Date Range')
                          : (AppLocalizations.of(context)?.translate('change_date_range') ?? 
                              'Change Date Range'),
                    ),
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 24),
            
            // Amount Range Selection
            _buildFilterSection(
              context,
              AppLocalizations.of(context)?.translate('amount_range') ?? 'Amount Range',
              [
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _minAmountController,
                        decoration: InputDecoration(
                          labelText: AppLocalizations.of(context)?.translate('minimum_amount') ?? 
                              'Minimum Amount',
                          hintText: '0.00',
                          prefixText: 'ৰ ',
                          border: const OutlineInputBorder(),
                        ),
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
                        ],
                        onChanged: (value) {
                          setState(() {
                            _criteria = _criteria.copyWith(
                              minAmount: value.isNotEmpty ? double.tryParse(value) : null,
                            );
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: TextFormField(
                        controller: _maxAmountController,
                        decoration: InputDecoration(
                          labelText: AppLocalizations.of(context)?.translate('maximum_amount') ?? 
                              'Maximum Amount',
                          hintText: '∞',
                          prefixText: 'ৰ ',
                          border: const OutlineInputBorder(),
                        ),
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
                        ],
                        onChanged: (value) {
                          setState(() {
                            _criteria = _criteria.copyWith(
                              maxAmount: value.isNotEmpty ? double.tryParse(value) : null,
                            );
                          });
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  AppLocalizations.of(context)?.translate('leave_empty_for_no_limit') ?? 
                      'Leave empty for no limit',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 24),
            
            // Sort Options
            _buildFilterSection(
              context,
              AppLocalizations.of(context)?.translate('sort_options') ?? 'Sort Options',
              [
                // Sort Field
                DropdownButtonFormField<SortField>(
                  value: _criteria.sortField,
                  decoration: InputDecoration(
                    labelText: AppLocalizations.of(context)?.translate('sort_by') ?? 'Sort By',
                    border: const OutlineInputBorder(),
                  ),
                  items: [
                    DropdownMenuItem(
                      value: SortField.date,
                      child: Text(AppLocalizations.of(context)?.translate('date') ?? 'Date'),
                    ),
                    DropdownMenuItem(
                      value: SortField.amount,
                      child: Text(AppLocalizations.of(context)?.translate('amount') ?? 'Amount'),
                    ),
                    DropdownMenuItem(
                      value: SortField.category,
                      child: Text(AppLocalizations.of(context)?.translate('category') ?? 'Category'),
                    ),
                    DropdownMenuItem(
                      value: SortField.account,
                      child: Text(AppLocalizations.of(context)?.translate('account') ?? 'Account'),
                    ),
                    DropdownMenuItem(
                      value: SortField.title,
                      child: Text(AppLocalizations.of(context)?.translate('title') ?? 'Title'),
                    ),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        _criteria = _criteria.copyWith(sortField: value);
                      });
                    }
                  },
                ),
                const SizedBox(height: 16),
                // Sort Order
                DropdownButtonFormField<SortOrder>(
                  value: _criteria.sortOrder,
                  decoration: InputDecoration(
                    labelText: AppLocalizations.of(context)?.translate('sort_order') ?? 'Sort Order',
                    border: const OutlineInputBorder(),
                  ),
                  items: [
                    DropdownMenuItem(
                      value: SortOrder.ascending,
                      child: Text(AppLocalizations.of(context)?.translate('ascending') ?? 'Ascending'),
                    ),
                    DropdownMenuItem(
                      value: SortOrder.descending,
                      child: Text(AppLocalizations.of(context)?.translate('descending') ?? 'Descending'),
                    ),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        _criteria = _criteria.copyWith(sortOrder: value);
                      });
                    }
                  },
                ),
              ],
            ),
            
            const SizedBox(height: 24),
            
            // Additional Options
            _buildFilterSection(
              context,
              AppLocalizations.of(context)?.translate('additional_options') ?? 'Additional Options',
              [
                SwitchListTile(
                  title: Text(AppLocalizations.of(context)?.translate('include_deleted') ?? 
                      'Include Deleted'),
                  subtitle: Text(AppLocalizations.of(context)?.translate('include_deleted_description') ?? 
                      'Include deleted transactions in export'),
                  value: _criteria.includeDeleted,
                  onChanged: (value) {
                    setState(() {
                      _criteria = _criteria.copyWith(includeDeleted: value);
                    });
                  },
                ),
              ],
            ),
            
            const SizedBox(height: 32),
            
            // Filter Summary
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppLocalizations.of(context)?.translate('filter_summary') ?? 'Filter Summary',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _criteria.getDescription('en'), // This would use actual locale
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${AppLocalizations.of(context)?.translate('active_filters') ?? 'Active Filters'}: '
                      '${_criteria.hasFilters ? AppLocalizations.of(context)?.translate('yes') ?? 'Yes' : AppLocalizations.of(context)?.translate('no') ?? 'No'}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: _criteria.hasFilters ? Colors.orange : Colors.green,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 32),
            
            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(AppLocalizations.of(context)?.translate('cancel') ?? 'Cancel'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      widget.onCriteriaChanged(_criteria);
                      Navigator.of(context).pop();
                    },
                    child: Text(AppLocalizations.of(context)?.translate('apply_filters') ?? 'Apply Filters'),
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterSection(BuildContext context, String title, List<Widget> children) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildTransactionTypeRadio(TransactionType type) {
    return RadioListTile<TransactionType>(
      value: type,
      groupValue: _criteria.transactionType ?? TransactionType.both,
      title: Text(_getTransactionTypeTitle(type)),
      subtitle: Text(_getTransactionTypeSubtitle(type)),
      onChanged: (TransactionType? newValue) {
        if (newValue != null) {
          setState(() {
            _criteria = _criteria.copyWith(transactionType: newValue);
          });
        }
      },
    );
  }

  String _getTransactionTypeTitle(TransactionType type) {
    switch (type) {
      case TransactionType.both:
        return AppLocalizations.of(context)?.translate('both') ?? 'Both';
      case TransactionType.expense:
        return AppLocalizations.of(context)?.translate('expenses_only') ?? 'Expenses Only';
      case TransactionType.income:
        return AppLocalizations.of(context)?.translate('income_only') ?? 'Income Only';
    }
  }

  String _getTransactionTypeSubtitle(TransactionType type) {
    switch (type) {
      case TransactionType.both:
        return AppLocalizations.of(context)?.translate('include_expenses_and_income') ?? 
            'Include expenses and income';
      case TransactionType.expense:
        return AppLocalizations.of(context)?.translate('include_only_expenses') ?? 
            'Include only expenses';
      case TransactionType.income:
        return AppLocalizations.of(context)?.translate('include_only_income') ?? 
            'Include only income';
    }
  }

  Widget _buildCheckboxListTile<T>({
    required bool value,
    required String title,
    String? subtitle,
    required ValueChanged<bool?> onChanged,
  }) {
    return CheckboxListTile(
      value: value,
      title: Text(title),
      subtitle: subtitle != null ? Text(subtitle) : null,
      onChanged: onChanged,
    );
  }

  Future<void> _selectDateRange() async {
    final picked = await showAdaptiveDateRangePicker(
      context,
      initialRange: _criteria.dateRange,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    
    if (picked != null) {
      setState(() {
        _criteria = _criteria.copyWith(dateRange: picked);
      });
    }
  }

  void _resetFilters() {
    setState(() {
      _criteria = ExportFilterCriteria.all();
      _updateAmountControllers();
    });
  }
}