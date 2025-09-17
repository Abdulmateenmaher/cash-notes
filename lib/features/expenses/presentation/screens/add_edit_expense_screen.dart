import 'package:cash_notes/core/services/settings_service.dart';
import 'package:cash_notes/core/widgets/localized_date_widgets.dart';

import '../../../../core/constants/currencies.dart';
import '../../../../core/database/database_helper.dart';
import '../../../categories/presentation/bloc/category_bloc.dart';
import '../../../categories/presentation/bloc/category_event.dart';
import '../../../categories/presentation/bloc/category_state.dart';
import '../../domain/entities/expense.dart';
import '../bloc/expense_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/localization/app_localizations.dart';

class AddEditExpenseScreen extends StatefulWidget {
  final Expense? expense;

  const AddEditExpenseScreen({super.key, this.expense});

  @override
  State<AddEditExpenseScreen> createState() => _AddEditExpenseScreenState();
}

class _AddEditExpenseScreenState extends State<AddEditExpenseScreen> {
  final _formKey = GlobalKey<FormState>();
  late String _title;
  late double _amount;
  late DateTime _date;
  late String _category;
  late String _icon;
  String _selectedCurrency = 'AFN';
  List<Map<String, dynamic>> _accounts = [];
  String? _selectedAccount;
  String _selectedIcon = 'shopping';

  @override
  void initState() {
    super.initState();
    context.read<CategoryBloc>().add(LoadCategoriesEvent());

    if (widget.expense != null) {
      _title = widget.expense!.title;
      _amount = widget.expense!.amount;
      _date = widget.expense!.date;
      _category = widget.expense!.category;
    } else {
      _title = '';
      _amount = 0.0;
      _date = DateTime.now();
      _category = '';
    }

    _loadCurrency();
  }

  void _loadCurrency() async {
    final currency = await SettingsService.getCurrency();
    final accounts = await DatabaseHelper.instance.readAllAccounts();
    if (mounted) {
      setState(() {
        _selectedCurrency = currency;
        _accounts = accounts;
        // Set selected account AFTER accounts are loaded
        if (widget.expense != null) {
          _selectedAccount = widget.expense!.accountId.toString();
        }
      });
    }
  }

  void _showIconPicker() {
    final icons = {
      'shopping': Icons.shopping_cart,
      'food': Icons.restaurant,
      'transport': Icons.directions_car,
      'entertainment': Icons.movie,
      'health': Icons.local_hospital,
      'education': Icons.school,
      'utilities': Icons.electrical_services,
      'home': Icons.home,
      'travel': Icons.flight,
      'clothing': Icons.checkroom,
    };

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppLocalizations.of(context)?.translate('select_icon') ??
            'Select Icon'),
        content: SizedBox(
          width: 300,
          height: 200,
          child: GridView.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
            itemCount: icons.length,
            itemBuilder: (context, index) {
              final key = icons.keys.elementAt(index);
              final icon = icons[key]!;
              return GestureDetector(
                onTap: () {
                  setState(() => _selectedIcon = key);
                  Navigator.pop(context);
                },
                child: Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  IconData _getIconData(String iconName) {
    final icons = {
      'shopping': Icons.shopping_cart,
      'food': Icons.restaurant,
      'transport': Icons.directions_car,
      'entertainment': Icons.movie,
      'health': Icons.local_hospital,
      'education': Icons.school,
      'utilities': Icons.electrical_services,
      'home': Icons.home,
      'travel': Icons.flight,
      'clothing': Icons.checkroom,
    };
    return icons[iconName] ?? Icons.shopping_cart;
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
      final expense = Expense(
        id: widget.expense?.id,
        title: _title,
        amount: _amount,
        date: _date,
        category: _category,
        accountId: int.parse(_selectedAccount!),
      );
      if (widget.expense == null) {
        context.read<ExpenseBloc>().add(AddExpenseEvent(expense));
      } else {
        context.read<ExpenseBloc>().add(UpdateExpenseEvent(expense));
      }
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.expense == null
            ? AppLocalizations.of(context)?.translate('add_expense') ??
                'Add Expense'
            : AppLocalizations.of(context)?.translate('edit_expense') ??
                'Edit Expense'),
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
                            return '${AppLocalizations.of(context)?.translate('please_enter') ?? 'Please enter'} ${AppLocalizations.of(context)?.translate('title')?.toLowerCase() ?? 'title'}';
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
                          prefixIcon: const Icon(Icons.attach_money),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return '${AppLocalizations.of(context)?.translate('please_enter') ?? 'Please enter'} ${AppLocalizations.of(context)?.translate('amount')?.toLowerCase() ?? 'amount'}';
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
                            return '${AppLocalizations.of(context)?.translate('please_select') ?? 'Please select'} ${AppLocalizations.of(context)?.translate('date')?.toLowerCase() ?? 'date'}';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<String>(
                        key: ValueKey(_accounts.length),
                        value: _accounts.isNotEmpty &&
                                _selectedAccount != null &&
                                _accounts.any((acc) =>
                                    acc['id'].toString() == _selectedAccount)
                            ? _selectedAccount
                            : null,
                        decoration: InputDecoration(
                          labelText: AppLocalizations.of(context)
                                  ?.translate('account') ??
                              'Account',
                          prefixIcon: const Icon(Icons.account_balance_wallet),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        items: _accounts
                            .map((account) => DropdownMenuItem(
                                  value: account['id'].toString(),
                                  child: Text(account['name']),
                                ))
                            .toList(),
                        onChanged: (value) {
                          setState(() => _selectedAccount = value);
                        },
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return '${AppLocalizations.of(context)?.translate('please_select') ?? 'Please select'} ${AppLocalizations.of(context)?.translate('account')?.toLowerCase() ?? 'account'}';
                          }
                          return null;
                        },
                      ),
                      // const SizedBox(height: 16),
                      // GestureDetector(
                      //   onTap: () => _showIconPicker(),
                      //   child: Container(
                      //     padding: const EdgeInsets.all(16),
                      //     decoration: BoxDecoration(
                      //       border: Border.all(color: Colors.grey),
                      //       borderRadius: BorderRadius.circular(12),
                      //     ),
                      //     child: Row(
                      //       children: [
                      //         Icon(_getIconData(_selectedIcon)),
                      //         const SizedBox(width: 16),
                      //         Text(AppLocalizations.of(context)
                      //                 ?.translate('select_icon') ??
                      //             'Select Icon'),
                      //       ],
                      //     ),
                      //   ),
                      // ),
                      const SizedBox(height: 16),
                      BlocBuilder<CategoryBloc, CategoryState>(
                        builder: (context, state) {
                          if (state is CategoryLoaded) {
                            return DropdownButtonFormField<String>(
                              value: _category.isEmpty ? null : _category,
                              decoration: InputDecoration(
                                labelText: AppLocalizations.of(context)
                                        ?.translate('category') ??
                                    'Category',
                                prefixIcon: const Icon(Icons.category),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              items: state.categories.map((category) {
                                return DropdownMenuItem<String>(
                                  value: category.name,
                                  child: Text(category.name),
                                );
                              }).toList(),
                              onChanged: (value) {
                                setState(() {
                                  _category = value ?? '';
                                });
                              },
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return '${AppLocalizations.of(context)?.translate('please_select') ?? 'Please select'} ${AppLocalizations.of(context)?.translate('category')?.toLowerCase() ?? 'category'}';
                                }
                                return null;
                              },
                            );
                          }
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
                                return '${AppLocalizations.of(context)?.translate('please_enter') ?? 'Please enter'} ${AppLocalizations.of(context)?.translate('category')?.toLowerCase() ?? 'category'}';
                              }
                              return null;
                            },
                            onSaved: (value) => _category = value!,
                          );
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
                  widget.expense == null
                      ? AppLocalizations.of(context)
                              ?.translate('add_expense') ??
                          'Add Expense'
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
