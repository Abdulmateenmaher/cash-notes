import 'package:cash_notes/core/constants/currencies.dart';
import 'package:cash_notes/core/database/database_helper.dart';
import 'package:cash_notes/core/localization/app_localizations.dart';
import 'package:cash_notes/core/widgets/localized_date_widgets.dart';
import 'package:cash_notes/features/income/domain/entities/income_entity.dart';
import 'package:cash_notes/features/income/presentation/bloc/income_bloc.dart';
import 'package:cash_notes/core/services/settings_service.dart';
import 'package:cash_notes/features/income/presentation/bloc/income_event.dart';
import 'package:cash_notes/features/categories/presentation/bloc/category_bloc.dart';
import 'package:cash_notes/features/categories/presentation/bloc/category_event.dart';
import 'package:cash_notes/features/categories/presentation/bloc/category_state.dart';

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
    context.read<CategoryBloc>().add(LoadCategoriesEvent());

    if (widget.income != null) {
      _title = widget.income!.title;
      _amount = widget.income!.amount;
      _date = widget.income!.date;
      _category = widget.income!.category;
      _selectedAccount = widget.income!.accountId?.toString();
    } else {
      _title = '';
      _amount = 0.0;
      _date = DateTime.now();
      _category = '';
    }
  }

  void _loadCurrency() async {
    final currency = await SettingsService.getCurrency();
    final accounts = await DatabaseHelper.instance.readAllAccounts();
    if (mounted) {
      setState(() {
        _selectedCurrency = currency;
        _accounts = accounts;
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
        accountId: _selectedAccount != null ? int.parse(_selectedAccount!) : 1,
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
                          prefixIcon: const Icon(Icons.add_circle),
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
                        value: _selectedAccount,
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
