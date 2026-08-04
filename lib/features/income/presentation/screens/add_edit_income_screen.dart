import 'package:cash_notes/core/constants/currencies.dart';
import 'package:cash_notes/core/database/database_manager.dart';
import 'package:cash_notes/core/localization/app_localizations.dart';
import 'package:cash_notes/core/widgets/localized_date_widgets.dart';
import 'package:cash_notes/features/income/domain/entities/income_entity.dart';
import 'package:cash_notes/features/income/presentation/bloc/income_bloc.dart';
import 'package:cash_notes/core/services/settings_service.dart';
import 'package:cash_notes/features/income/presentation/bloc/income_event.dart';
import 'package:cash_notes/features/categories/presentation/bloc/category_bloc.dart';
import 'package:cash_notes/features/categories/presentation/bloc/category_event.dart';
import 'package:cash_notes/features/categories/presentation/bloc/category_state.dart';
import 'package:cash_notes/features/categories/domain/entities/CategoryEntity.dart';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AddEditIncomeScreen extends StatefulWidget {
  final IncomeEntity? income;

  const AddEditIncomeScreen({super.key, this.income});

  @override
  State<AddEditIncomeScreen> createState() => _AddEditIncomeScreenState();
}

class _AddEditIncomeScreenState extends State<AddEditIncomeScreen> {
  final _formKey = GlobalKey<FormState>();
  late String _title;
  late double _amount;
  late DateTime _date;
  late String _category;
  String _selectedCurrency = 'AFN';
  List<Map<String, dynamic>> _accounts = [];
  String? _selectedAccount;
  

  @override
  void initState() {
    super.initState();
    _loadCurrency();

    if (widget.income != null) {
      _title = widget.income!.title;
      _amount = widget.income!.amount;
      _date = widget.income!.date;
      _category = widget.income!.category;
      _selectedAccount = widget.income!.accountId.toString();
    } else {
      _title = '';
      _amount = 0.0;
      _date = DateTime.now();
      _category = '';
    }
  }

  void _loadCurrency() async {
    final currency = await SettingsService.getCurrency();
    final allAccounts = await DatabaseManager().accountsDatabaseHelper.readAllAccounts();
    
    // Filter accounts to only show those that allow incomes (incomes or both)
    final accounts = allAccounts.where((account) {
      final accountType = account['type'];
      return accountType == 'Incomes' || accountType == 'Both';
    }).toList();
    
    if (mounted) {
      setState(() {
        _selectedCurrency = currency;
        _accounts = accounts;
        // Set the default account to the first available account if no account is selected yet and we're adding a new income
        if (widget.income == null && _selectedAccount == null && _accounts.isNotEmpty) {
          _selectedAccount = _accounts.first['id'].toString();
        }
      });
    }
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
      final income = IncomeEntity(
        id: widget.income?.id,
        title: _title,
        amount: _amount,
        date: _date,
        category: _category,
        accountId: _selectedAccount != null && _selectedAccount != '__add_new_account__' 
            ? int.parse(_selectedAccount!) 
            : (_accounts.isNotEmpty ? _accounts.first['id'] : 1),
      );
      if (widget.income == null) {
        context.read<IncomeBloc>().add(AddIncomeEvent(income));
      } else {
        context.read<IncomeBloc>().add(UpdateIncomeEvent(income));
      }
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    
                      // Create list of account dropdown items including the "Add New" option
                      List<DropdownMenuItem<String>> accountItems = _accounts.map((account) {
                        return DropdownMenuItem<String>(
                          value: account['id'].toString(),
                          child: Text(account['name']),
                        );
                      }).toList();
                      
                      // Add the "Add New Account" option if there are accounts
                      if (_accounts.isNotEmpty) {
                        accountItems.add(
                          DropdownMenuItem<String>(
                            value: '__add_new_account__', // Special value to identify the "add new" option
                            child: Row(
                              children: [
                                const Icon(Icons.add, size: 18),
                                const SizedBox(width: 8),
                                Text(
                                  AppLocalizations.of(context)?.translate('add_new_account') ??
                                  'Add New Account',
                                  style: TextStyle(
                                    color: Theme.of(context).colorScheme.primary,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.income == null
            ? AppLocalizations.of(context)?.translate('add_income') ??
                'Add Income'
            : AppLocalizations.of(context)?.translate('edit_income') ??
                'Edit Income'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      TextFormField(
                        initialValue: _title,
                        textDirection: TextDirection.ltr,
                        decoration: InputDecoration(
                          labelText: AppLocalizations.of(context)
                                  ?.translate('title') ??
                              'Title',
                          prefixIcon: const Icon(Icons.title),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return '${AppLocalizations.of(context)?.translate('please_enter') ?? 'Please enter'} ${AppLocalizations.of(context)?.translate('title').toLowerCase() ?? 'title'}';
                          }
                          return null;
                        },
                        onSaved: (value) => _title = value!,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        initialValue: _amount == 0.0 ? '' : _amount.toString(),
                        decoration: InputDecoration(
                          labelText:
                              '${AppLocalizations.of(context)?.translate('amount') ?? 'Amount'} (${Currencies.symbols[_selectedCurrency]})',
                          prefixIcon: const Icon(Icons.add_circle),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return '${AppLocalizations.of(context)?.translate('please_enter') ?? 'Please enter'} ${AppLocalizations.of(context)?.translate('amount').toLowerCase() ?? 'amount'}';
                          }
                          if (double.tryParse(value) == null) {
                            return AppLocalizations.of(context)
                                    ?.translate('invalid_amount') ??
                                'Please enter a valid number';
                          }
                          if (double.parse(value) <= 0) {
                            return AppLocalizations.of(context)
                                    ?.translate('amount_greater_zero') ??
                                'Amount must be greater than 0';
                          }
                          return null;
                        },
                        onSaved: (value) => _amount = double.parse(value!),
                      ),
                      const SizedBox(height: 16),
                      LocalizedDateTextField(
                        initialDate: _date,
                        labelText:
                            AppLocalizations.of(context)?.translate('date') ??
                                'Date',
                        prefixIcon: const Icon(Icons.calendar_today),
                        onDateChanged: (date) {
                          setState(() {
                            _date = date;
                          });
                        },
                        validator: (date) {
                          if (date == null) {
                            return '${AppLocalizations.of(context)?.translate('please_select') ?? 'Please select'} ${AppLocalizations.of(context)?.translate('date').toLowerCase() ?? 'date'}';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<String>(
                        initialValue: _selectedAccount == '__add_new_account__' ? null : _selectedAccount,
                        decoration: InputDecoration(
                          labelText: AppLocalizations.of(context)
                                  ?.translate('account') ??
                              'Account',
                          prefixIcon: const Icon(Icons.account_balance_wallet),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        items: _accounts.isNotEmpty ? accountItems : [
                          DropdownMenuItem<String>(
                            value: '__add_new_account__', // Special value to identify the "add new" option
                            child: Row(
                              children: [
                                const Icon(Icons.add, size: 18),
                                const SizedBox(width: 8),
                                Text(
                                  AppLocalizations.of(context)?.translate('add_new_account') ??
                                  'Add New Account',
                                  style: TextStyle(
                                    color: Theme.of(context).colorScheme.primary,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        onChanged: (value) async {
                          if (value == '__add_new_account__') {
                            // Show account creation dialog
                            final nameController = TextEditingController();
                            final balanceController = TextEditingController();
                            String selectedCurrency = _selectedCurrency;
                            DateTime? startDate;
                            DateTime? endDate;

                            await showDialog(
                              context: context,
                              builder: (context) => StatefulBuilder(
                                builder: (context, setDialogState) => AlertDialog(
                                  title: Text(AppLocalizations.of(context)?.translate('add_account') ?? 'Add Account'),
                                  content: SingleChildScrollView(
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        TextField(
                                          controller: nameController,
                                          textDirection: TextDirection.ltr,
                                          decoration: InputDecoration(
                                            labelText: AppLocalizations.of(context)?.translate('name') ?? 'Name',
                                            border: const OutlineInputBorder(),
                                          ),
                                        ),
                                        const SizedBox(height: 16),
                                        TextField(
                                          controller: balanceController,
                                          keyboardType: TextInputType.number,
                                          decoration: InputDecoration(
                                            labelText: AppLocalizations.of(context)?.translate('amount') ?? 'Initial Amount',
                                            border: const OutlineInputBorder(),
                                          ),
                                        ),
                                        const SizedBox(height: 16),
                                        DropdownButtonFormField<String>(
                                          initialValue: selectedCurrency,
                                          decoration: InputDecoration(
                                            labelText: AppLocalizations.of(context)?.translate('currency') ?? 'Currency',
                                            border: const OutlineInputBorder(),
                                          ),
                                          items: Currencies.currencies.entries.map((entry) {
                                            return DropdownMenuItem(
                                              value: entry.key,
                                              child: Text('${entry.value} (${Currencies.symbols[entry.key]})'),
                                            );
                                          }).toList(),
                                          onChanged: (value) => setDialogState(() => selectedCurrency = value!),
                                        ),
                                      ],
                                    ),
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.pop(context),
                                      child: Text(AppLocalizations.of(context)?.translate('cancel') ?? 'Cancel'),
                                    ),
                                    TextButton(
                                      onPressed: () async {
                                        if (nameController.text.isNotEmpty) {
                                          await DatabaseManager().accountsDatabaseHelper.createAccount({
                                            'name': nameController.text,
                                            'type': 'Incomes',
                                            'balance': double.tryParse(balanceController.text) ?? 0.0,
                                            'currency': selectedCurrency,
                                            'start_date': startDate?.toIso8601String(),
                                            'end_date': endDate?.toIso8601String(),
                                          });
                                          Navigator.pop(context);
                                          // Reload accounts
                                          final accounts = await DatabaseManager().accountsDatabaseHelper.readAllAccounts();
                                          if (mounted) {
                                            setState(() {
                                              _accounts = accounts;
                                              // Set the newly created account as selected
                                              if (accounts.isNotEmpty) {
                                                _selectedAccount = accounts.last['id'].toString();
                                              }
                                            });
                                          }
                                        }
                                      },
                                      child: Text(AppLocalizations.of(context)?.translate('add') ?? 'Add'),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          } else {
                            setState(() => _selectedAccount = value);
                          }
                        },
                        validator: (value) {
                          // If there are no accounts, allow proceeding with the "Add New Account" flow
                          if (_accounts.isEmpty) {
                            return null; // Don't validate when there are no accounts to choose from
                          }
                          if (value == null || value.isEmpty || value == '__add_new_account__') {
                            return '${AppLocalizations.of(context)?.translate('please_select') ?? 'Please select'} ${AppLocalizations.of(context)?.translate('account').toLowerCase() ?? 'account'}';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      BlocBuilder<CategoryBloc, CategoryState>(
                        builder: (context, state) {
                          // Create list of category dropdown items including the "Add New" option
                          List<DropdownMenuItem<String>> categoryItems = [];
                          if (state is CategoryLoaded) {
                            categoryItems = state.categories.map((category) {
                              return DropdownMenuItem<String>(
                                value: category.name,
                                child: Text(category.name),
                              );
                            }).toList();
                          }
                          
                          // Add the "Add New Category" option if there are categories
                          if (state is CategoryLoaded && state.categories.isNotEmpty) {
                            categoryItems.add(
                              DropdownMenuItem<String>(
                                value: '__add_new_category__', // Special value to identify the "add new" option
                                child: Row(
                                  children: [
                                    const Icon(Icons.add, size: 18),
                                    const SizedBox(width: 8),
                                    Text(
                                      AppLocalizations.of(context)?.translate('add_new_category') ??
                                      'Add New Category',
                                      style: TextStyle(
                                        color: Theme.of(context).colorScheme.primary,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }
                          
                          if (state is CategoryLoaded) {
                            if (state.categories.isEmpty) {
                              // Show dropdown with just the "Add New Category" option when there are no categories
                              return DropdownButtonFormField<String>(
                                initialValue: state.categories.isEmpty ? '__add_new_category__' : 
                                       (state.categories.isNotEmpty ? state.categories.first.name : null),
                                decoration: InputDecoration(
                                  labelText: AppLocalizations.of(context)
                                          ?.translate('category') ??
                                      'Category',
                                  prefixIcon: const Icon(Icons.category),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                items: [
                                  DropdownMenuItem<String>(
                                    value: '__add_new_category__', // Special value to identify the "add new" option
                                    child: Row(
                                      children: [
                                        const Icon(Icons.add, size: 18),
                                        const SizedBox(width: 8),
                                        Text(
                                          AppLocalizations.of(context)?.translate('add_new_category') ??
                                          'Add New Category',
                                          style: TextStyle(
                                            color: Theme.of(context).colorScheme.primary,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                                onChanged: (value) async {
                                  if (value == '__add_new_category__') {
                                    // Show category creation dialog
                                    final nameController = TextEditingController();
                                    final iconController = TextEditingController(text: 'shopping');

                                    await showDialog(
                                      context: context,
                                      builder: (context) => StatefulBuilder(
                                        builder: (context, setDialogState) => AlertDialog(
                                          title: Text(AppLocalizations.of(context)?.translate('add_category') ?? 'Add Category'),
                                          content: SingleChildScrollView(
                                            child: Column(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                TextField(
                                                  controller: nameController,
                                                  textDirection: TextDirection.ltr,
                                                  decoration: InputDecoration(
                                                    labelText: AppLocalizations.of(context)?.translate('name') ?? 'Name',
                                                    border: const OutlineInputBorder(),
                                                  ),
                                                ),
                                                const SizedBox(height: 16),
                                                DropdownButtonFormField<String>(
                                                  initialValue: iconController.text,
                                                  decoration: InputDecoration(
                                                    labelText: AppLocalizations.of(context)?.translate('icon') ?? 'Icon',
                                                    border: const OutlineInputBorder(),
                                                  ),
                                                  items: const [
                                                    DropdownMenuItem(
                                                      value: 'shopping',
                                                      child: Text('Shopping'),
                                                    ),
                                                    DropdownMenuItem(
                                                      value: 'food',
                                                      child: Text('Food'),
                                                    ),
                                                    DropdownMenuItem(
                                                      value: 'transport',
                                                      child: Text('Transport'),
                                                    ),
                                                    DropdownMenuItem(
                                                      value: 'entertainment',
                                                      child: Text('Entertainment'),
                                                    ),
                                                    DropdownMenuItem(
                                                      value: 'health',
                                                      child: Text('Health'),
                                                    ),
                                                    DropdownMenuItem(
                                                      value: 'education',
                                                      child: Text('Education'),
                                                    ),
                                                    DropdownMenuItem(
                                                      value: 'utilities',
                                                      child: Text('Utilities'),
                                                    ),
                                                    DropdownMenuItem(
                                                      value: 'home',
                                                      child: Text('Home'),
                                                    ),
                                                  ],
                                                  onChanged: (String? value) {
                                                    if (value != null) {
                                                      setDialogState(() {
                                                        iconController.text = value;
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
                                              child: Text(AppLocalizations.of(context)?.translate('cancel') ?? 'Cancel'),
                                            ),
                                            TextButton(
                                              onPressed: () async {
                                                if (nameController.text.isNotEmpty) {
                                                  // Create new category using the category bloc
                                                  context.read<CategoryBloc>().add(
                                                    AddCategoryEvent(
                                                      CategoryEntity(
                                                        name: nameController.text,
                                                        icon: iconController.text,
                                                      ),
                                                    ),
                                                  );
                                                  Navigator.pop(context);
                                                  // The category will be available after reloading
                                                }
                                              },
                                              child: Text(AppLocalizations.of(context)?.translate('add') ?? 'Add'),
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  } else {
                                    setState(() => _category = value ?? '');
                                  }
                                },
                                validator: (value) {
                                  // Allow default category selection if no category exists
                                  if (state.categories.isEmpty) {
                                    return null; // Don't validate when there are no categories to choose from
                                  }
                                  if (value == null || value.isEmpty || value == '__add_new_category__') {
                                    return '${AppLocalizations.of(context)?.translate('please_select') ?? 'Please select'} ${AppLocalizations.of(context)?.translate('category').toLowerCase() ?? 'category'}';
                                  }
                                  return null;
                                },
                              );
                            } else {
                              // Show dropdown with categories and the "Add New Category" option
                              return DropdownButtonFormField<String>(
                                initialValue: _category.isNotEmpty && 
                                       (state.categories.any((cat) => cat.name == _category) || _category == '__add_new_category__') 
                                       ? _category 
                                       : (state.categories.isNotEmpty ? state.categories.first.name : null),
                                decoration: InputDecoration(
                                  labelText: AppLocalizations.of(context)
                                          ?.translate('category') ??
                                      'Category',
                                  prefixIcon: const Icon(Icons.category),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                items: categoryItems,
                                onChanged: (value) async {
                                  if (value == '__add_new_category__') {
                                    // Show category creation dialog
                                    final nameController = TextEditingController();
                                    final iconController = TextEditingController(text: 'shopping');

                                    await showDialog(
                                      context: context,
                                      builder: (context) => StatefulBuilder(
                                        builder: (context, setDialogState) => AlertDialog(
                                          title: Text(AppLocalizations.of(context)?.translate('add_category') ?? 'Add Category'),
                                          content: SingleChildScrollView(
                                            child: Column(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                TextField(
                                                  controller: nameController,
                                                  textDirection: TextDirection.ltr,
                                                  decoration: InputDecoration(
                                                    labelText: AppLocalizations.of(context)?.translate('name') ?? 'Name',
                                                    border: const OutlineInputBorder(),
                                                  ),
                                                ),
                                                const SizedBox(height: 16),
                                                DropdownButtonFormField<String>(
                                                  initialValue: iconController.text,
                                                  decoration: InputDecoration(
                                                    labelText: AppLocalizations.of(context)?.translate('icon') ?? 'Icon',
                                                    border: const OutlineInputBorder(),
                                                  ),
                                                  items: const [
                                                    DropdownMenuItem(
                                                      value: 'shopping',
                                                      child: Text('Shopping'),
                                                    ),
                                                    DropdownMenuItem(
                                                      value: 'food',
                                                      child: Text('Food'),
                                                    ),
                                                    DropdownMenuItem(
                                                      value: 'transport',
                                                      child: Text('Transport'),
                                                    ),
                                                    DropdownMenuItem(
                                                      value: 'entertainment',
                                                      child: Text('Entertainment'),
                                                    ),
                                                    DropdownMenuItem(
                                                      value: 'health',
                                                      child: Text('Health'),
                                                    ),
                                                    DropdownMenuItem(
                                                      value: 'education',
                                                      child: Text('Education'),
                                                    ),
                                                    DropdownMenuItem(
                                                      value: 'utilities',
                                                      child: Text('Utilities'),
                                                    ),
                                                    DropdownMenuItem(
                                                      value: 'home',
                                                      child: Text('Home'),
                                                    ),
                                                  ],
                                                  onChanged: (String? value) {
                                                    if (value != null) {
                                                      setDialogState(() {
                                                        iconController.text = value;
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
                                              child: Text(AppLocalizations.of(context)?.translate('cancel') ?? 'Cancel'),
                                            ),
                                            TextButton(
                                              onPressed: () async {
                                                if (nameController.text.isNotEmpty) {
                                                  // Create new category using the category bloc
                                                  context.read<CategoryBloc>().add(
                                                    AddCategoryEvent(
                                                      CategoryEntity(
                                                        name: nameController.text,
                                                        icon: iconController.text,
                                                      ),
                                                    ),
                                                  );
                                                  Navigator.pop(context);
                                                  // Set the newly created category as selected after reload
                                                  setState(() {
                                                    _category = nameController.text;
                                                  });
                                                }
                                              },
                                              child: Text(AppLocalizations.of(context)?.translate('add') ?? 'Add'),
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  } else {
                                    setState(() => _category = value ?? '');
                                  }
                                },
                                validator: (value) {
                                  // Allow default category selection if no category exists
                                  if (state.categories.isEmpty) {
                                    return null; // Don't validate when there are no categories to choose from
                                  }
                                  if (value == null || value.isEmpty || value == '__add_new_category__') {
                                    return '${AppLocalizations.of(context)?.translate('please_select') ?? 'Please select'} ${AppLocalizations.of(context)?.translate('category').toLowerCase() ?? 'category'}';
                                  }
                                  return null;
                                },
                              );
                            }
                          } else if (state is CategoryLoading) {
                            return const Padding(
                              padding: EdgeInsets.symmetric(vertical: 8.0),
                              child: Center(
                                child: CircularProgressIndicator(),
                              ),
                            );
                          } else if (state is CategoryError) {
                            return DropdownButtonFormField<String>(
                              initialValue: _category,
                              decoration: InputDecoration(
                                labelText: AppLocalizations.of(context)
                                        ?.translate('category') ??
                                    'Category',
                                prefixIcon: const Icon(Icons.category),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              items: [
                                DropdownMenuItem<String>(
                                  value: _category,
                                  child: Text(_category),
                                ),
                              ],
                              onChanged: (value) => setState(() => _category = value ?? ''),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return '${AppLocalizations.of(context)?.translate('please_enter') ?? 'Please enter'} ${AppLocalizations.of(context)?.translate('category').toLowerCase() ?? 'category'}';
                                }
                                return null;
                              },
                            );
                          } else {
                            // Fallback to text field
                            return TextFormField(
                              initialValue: _category,
                              textDirection: TextDirection.ltr,
                              decoration: InputDecoration(
                                labelText: AppLocalizations.of(context)
                                        ?.translate('category') ??
                                    'Category',
                                prefixIcon: const Icon(Icons.category),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return '${AppLocalizations.of(context)?.translate('please_enter') ?? 'Please enter'} ${AppLocalizations.of(context)?.translate('category').toLowerCase() ?? 'category'}';
                                }
                                return null;
                              },
                              onSaved: (value) => _category = value!,
                            );
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _submit,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  widget.income == null
                      ? AppLocalizations.of(context)?.translate('add_income') ??
                          'Add Income'
                      : AppLocalizations.of(context)?.translate('update') ??
                          'Update',
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
