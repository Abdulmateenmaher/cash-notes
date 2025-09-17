import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:cash_notes/core/localization/app_localizations.dart';
import 'package:cash_notes/core/constants/currencies.dart';
import 'package:cash_notes/core/database/database_helper.dart';
import 'package:cash_notes/core/services/settings_service.dart';
import 'package:cash_notes/core/widgets/localized_date_text.dart';
import 'package:cash_notes/features/income/domain/entities/income_entity.dart';
import 'package:cash_notes/features/income/presentation/bloc/income_bloc.dart';
import 'package:cash_notes/features/income/presentation/bloc/income_event.dart';
import 'package:cash_notes/features/income/presentation/bloc/income_state.dart';
import 'package:cash_notes/features/income/presentation/screens/income_detail_screen.dart';
import 'package:cash_notes/features/income/presentation/screens/add_edit_income_screen.dart';
import 'package:cash_notes/core/widgets/custom_app_bar.dart';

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
  Set<int> _selectedItems = {};
  bool _isSelectionMode = false;

  @override
  void initState() {
    super.initState();
    _loadSettings();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<IncomeBloc>().add(LoadIncomesEvent());
    });
  }

  void _loadSettings() async {
    final currency = await SettingsService.getCurrency();
    final accounts = await DatabaseHelper.instance.readAllAccounts();
    if (mounted) {
      setState(() {
        _selectedCurrency = currency;
        _accounts = accounts;
      });
    }
  }

  @override
  void dispose() {
    super.dispose();
  }

  void _showDeleteDialog(BuildContext context, income) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title:
            Text(AppLocalizations.of(context)?.translate('delete') ?? 'Delete'),
        content: Text(
            AppLocalizations.of(context)?.translate('delete_income_confirm') ??
                'Are you sure you want to delete this income?'),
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
      context.read<IncomeBloc>().add(DeleteIncomeEvent(income.id!));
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
      for (final id in _selectedItems) {
        context.read<IncomeBloc>().add(DeleteIncomeEvent(id));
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

  Widget _buildSummaryWidget() {
    return BlocBuilder<IncomeBloc, IncomeState>(
      builder: (context, state) {
        if (state is IncomeLoaded) {
          final total = state.incomes.fold<double>(
            0.0,
            (sum, income) => sum + income.amount,
          );
          final count = state.incomes.length;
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
                        AppLocalizations.of(context)?.translate('total') ??
                            'Total',
                        style: TextStyle(color: Colors.white70, fontSize: 12)),
                    Text(
                        '${Currencies.symbols[_selectedCurrency]}${total.toStringAsFixed(2)}',
                        style: TextStyle(
                            color: Colors.green.shade200,
                            fontWeight: FontWeight.bold)),
                  ],
                ),
                Column(
                  children: [
                    Text('Transactions',
                        style: TextStyle(color: Colors.white70, fontSize: 12)),
                    Text('$count',
                        style: TextStyle(
                            color: Colors.white, fontWeight: FontWeight.bold)),
                  ],
                ),
              ],
            ),
          );
        }
        return const SizedBox.shrink();
      },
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
                  onPressed: _selectedItems.isNotEmpty ? _showMultiDeleteDialog : null,
                ),
              ],
            )
          : CustomAppBar(
              title: AppLocalizations.of(context)?.translate('income') ?? 'Income',
              summaryWidget: _buildSummaryWidget(),
            ),
      body: Column(
        children: [
          if (_accounts.isNotEmpty)
            Container(
              margin: const EdgeInsets.all(8),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: DropdownButtonFormField<String>(
                    value: _selectedAccount,
                    decoration: InputDecoration(
                      labelText:
                          AppLocalizations.of(context)?.translate('account') ??
                              'Account',
                      prefixIcon: const Icon(Icons.account_balance_wallet),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 8),
                    ),
                    isExpanded: true,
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
                      context.read<IncomeBloc>().add(LoadIncomesEvent());
                    },
                  ),
                ),
              ),
            ),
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
                            AppLocalizations.of(context)
                                    ?.translate('no_income') ??
                                'No income yet',
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${AppLocalizations.of(context)?.translate('tap_add_first') ?? 'Tap the + button to add your first'} ${AppLocalizations.of(context)?.translate('income')?.toLowerCase() ?? 'income'}',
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
                  return ListView.builder(
                    controller: widget.scrollController,
                    padding: const EdgeInsets.all(8),
                    itemCount: state.incomes.length,
                    itemBuilder: (context, index) {
                      final income = state.incomes[index];
                      final isSelected = _selectedItems.contains(income.id);
                      
                      final child = Card(
                          margin: const EdgeInsets.symmetric(
                              vertical: 6, horizontal: 4),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16)),
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              gradient: LinearGradient(
                                colors: [
                                  Theme.of(context).colorScheme.surface,
                                  Theme.of(context)
                                      .colorScheme
                                      .surface
                                      .withValues(alpha: 0.8),
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                            ),
                            child: ListTile(
                              contentPadding: const EdgeInsets.all(20),
                              leading: _isSelectionMode
                                  ? Checkbox(
                                      value: isSelected,
                                      onChanged: (_) => _toggleSelection(income.id!),
                                    )
                                  : Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: Colors.green.withValues(alpha: 0.1),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: const Icon(
                                        Icons.trending_up,
                                        color: Colors.green,
                                        size: 24,
                                      ),
                                    ),
                              title: Text(
                                income.title,
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const SizedBox(height: 4),
                                  Text(
                                    income.category,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall
                                        ?.copyWith(
                                          color: Colors.green,
                                          fontWeight: FontWeight.w500,
                                        ),
                                  ),
                                  const SizedBox(height: 2),
                                  LocalizedDateText(
                                    income.date,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall
                                        ?.copyWith(
                                          color: Theme.of(context)
                                              .colorScheme
                                              .outline,
                                        ),
                                  ),
                                ],
                              ),
                              trailing: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: Colors.green.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  '+${Currencies.symbols[_selectedCurrency] ?? '؋'}${income.amount.toStringAsFixed(2)}',
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleSmall
                                      ?.copyWith(
                                        fontWeight: FontWeight.bold,
                                        color: Colors.green,
                                      ),
                                ),
                              ),
                              onTap: () {
                                if (_isSelectionMode) {
                                  _toggleSelection(income.id!);
                                } else {
                                  Navigator.of(context)
                                      .push(
                                        MaterialPageRoute(
                                          builder: (_) =>
                                              IncomeDetailScreen(income: income),
                                        ),
                                      )
                                      .then((_) => context
                                          .read<IncomeBloc>()
                                          .add(LoadIncomesEvent()));
                                }
                              },
                            ),
                          ),
                        );
                      
                      return GestureDetector(
                        onLongPress: () {
                          if (!_isSelectionMode) {
                            _startSelectionMode(income.id!);
                          }
                        },
                        child: Container(
                          decoration: isSelected
                              ? BoxDecoration(
                                  color: Theme.of(context).primaryColor.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(8),
                                )
                              : null,
                          child: _isSelectionMode
                              ? child
                              : Dismissible(
                                  key: Key(income.id!.toString()),
                                  direction: DismissDirection.endToStart,
                                  onDismissed: (_) {
                                    _showDeleteDialog(context, income);
                                  },
                                  background: Container(
                                    margin: const EdgeInsets.symmetric(vertical: 4),
                                    decoration: BoxDecoration(
                                      color: Theme.of(context).colorScheme.errorContainer,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    alignment: Alignment.centerRight,
                                    padding: const EdgeInsets.symmetric(horizontal: 20.0),
                                    child: Icon(
                                      Icons.delete_outline,
                                      color:
                                          Theme.of(context).colorScheme.onErrorContainer,
                                    ),
                                  ),
                                  child: child,
                                ),
                        ),
                      );
                    },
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
                        AppLocalizations.of(context)?.translate('error') ??
                            'Error',
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 8),
                      ElevatedButton(
                        onPressed: () {
                          context.read<IncomeBloc>().add(LoadIncomesEvent());
                        },
                        child: Text(
                            AppLocalizations.of(context)?.translate('retry') ??
                                'Retry'),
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
          : FloatingActionButton(
              onPressed: () {
                Navigator.of(context)
                    .push(
                      MaterialPageRoute(
                        builder: (_) => const AddEditIncomeScreen(),
                      ),
                    )
                    .then((_) => context.read<IncomeBloc>().add(LoadIncomesEvent()));
              },
              child: const Icon(Icons.add),
            ),
    );
  }
}
