import 'package:cash_notes/core/database/database_helper.dart';
import 'package:cash_notes/core/database/database_manager.dart';
import 'package:cash_notes/core/localization/app_localizations.dart';
import 'package:cash_notes/core/widgets/custom_app_bar.dart';
import 'package:cash_notes/features/categories/data/models/CategoryModel.dart';
import 'package:cash_notes/features/expenses/domain/entities/expense.dart';
import 'package:cash_notes/features/income/data/models/income_model.dart';
import 'package:flutter/material.dart';

class TrashScreen extends StatefulWidget {
  const TrashScreen({super.key});

  @override
  State<TrashScreen> createState() => _TrashScreenState();
}

class _TrashScreenState extends State<TrashScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;
  List<Map<String, dynamic>> _deletedAccounts = [];
  List<CategoryModel> _deletedCategories = [];
  List<Expense> _deletedExpenses = [];
  List<IncomeModel> _deletedIncome = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _loadAllDeletedItems();
  }

  void _loadAllDeletedItems() async {
    final accounts = await DatabaseManager().accountsDatabaseHelper.readAllDeletedAccounts();
    final categories = await DatabaseManager().categoriesDatabaseHelper.readAllDeletedCategories();
    final expenses = await DatabaseManager().expensesDatabaseHelper.readAllDeletedExpenses();
    final income = await DatabaseManager().incomeDatabaseHelper.readAllDeletedIncomes();

    setState(() {
      _deletedAccounts = accounts;
      _deletedCategories = categories.cast<CategoryModel>();
      _deletedExpenses = expenses.cast<Expense>();
      _deletedIncome = income.cast<IncomeModel>();
    });
  }

  Future<void> _showRestoreDialog(String type, int id, String name) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppLocalizations.of(context)?.translate('restore_item') ??
            'Restore Item'),
        content: Text(
          '${AppLocalizations.of(context)?.translate('restore_confirm') ?? 'Are you sure you want to restore'} $name?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(
                AppLocalizations.of(context)?.translate('cancel') ?? 'Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(AppLocalizations.of(context)?.translate('restore') ??
                'Restore'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      bool success = false;
      String successMessage = '';

      switch (type) {
        case 'account':
          success = await DatabaseManager().accountsDatabaseHelper.restoreAccount(id) > 0;
          successMessage = 'Account restored successfully';
          break;
        case 'category':
          success = await DatabaseManager().categoriesDatabaseHelper.restoreCategory(id) > 0;
          successMessage = 'Category restored successfully';
          break;
        case 'expense':
          success = await DatabaseManager().expensesDatabaseHelper.restoreExpense(id) > 0;
          successMessage = 'Expense restored successfully';
          break;
        case 'income':
          success = await DatabaseManager().incomeDatabaseHelper.restoreIncome(id) > 0;
          successMessage = 'Income restored successfully';
          break;
      }

      if (success) {
        _loadAllDeletedItems(); // Refresh the list
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context)
                      ?.translate('item_restored_success') ??
                  successMessage,
            ),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context)?.translate('restore_failed') ??
                  'Failed to restore item',
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _showPermanentDeleteDialog(
      String type, int id, String name) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
            AppLocalizations.of(context)?.translate('permanent_delete') ??
                'Permanent Delete'),
        content: Text(
          '${AppLocalizations.of(context)?.translate('permanent_delete_confirm') ?? 'Are you sure you want to permanently delete'} $name? ${AppLocalizations.of(context)?.translate('cannot_be_undone') ?? 'This cannot be undone.'}',
        ),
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
            style: TextButton.styleFrom(foregroundColor: Colors.red),
          ),
        ],
      ),
    );

    if (confirm == true) {
      bool success = false;
      String successMessage = '';

      switch (type) {
        case 'account':
          success = await DatabaseManager().accountsDatabaseHelper.deleteAccount(id) > 0;
          successMessage = 'Account permanently deleted';
          break;
        case 'category':
          success = await DatabaseManager().categoriesDatabaseHelper.deleteCategory(id) > 0;
          successMessage = 'Category permanently deleted';
          break;
        case 'expense':
          success = await DatabaseManager().expensesDatabaseHelper.deleteExpense(id) > 0;
          successMessage = 'Expense permanently deleted';
          break;
        case 'income':
          success = await DatabaseManager().incomeDatabaseHelper.deleteIncome(id) > 0;
          successMessage = 'Income permanently deleted';
          break;
      }

      if (success) {
        _loadAllDeletedItems(); // Refresh the list
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context)?.translate('item_deleted_success') ??
                  successMessage,
            ),
            backgroundColor: Colors.red,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context)?.translate('delete_failed') ??
                  'Failed to delete item permanently',
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Widget _buildItemsListForAccounts(List<Map<String, dynamic>> accounts) {
    if (accounts.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.delete_sweep_outlined,
              size: 64,
              color: Theme.of(context).colorScheme.outline,
            ),
            const SizedBox(height: 16),
            Text(
              AppLocalizations.of(context)?.translate('no_deleted_items') ??
                  'No deleted items',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              AppLocalizations.of(context)
                      ?.translate('items_will_appear_here') ??
                  'Deleted items will appear here',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.outline,
                  ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: accounts.length,
      itemBuilder: (context, index) {
        final account = accounts[index];
        String name = account['name'] ?? 'Account ${account['id']}';
        String subtitle =
            'Type: ${account['type'] ?? ''}, Balance: ${account['balance'] ?? 0}';

        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: Theme.of(context).colorScheme.primaryContainer,
              child: Icon(
                Icons.account_balance_wallet,
                color: Theme.of(context).colorScheme.onPrimaryContainer,
              ),
            ),
            title: Text(name),
            subtitle: Text(subtitle),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon:
                      const Icon(Icons.restore_from_trash, color: Colors.green),
                  onPressed: () =>
                      _showRestoreDialog('account', account['id'], name),
                  tooltip: AppLocalizations.of(context)?.translate('restore') ??
                      'Restore',
                ),
                IconButton(
                  icon: const Icon(Icons.delete_forever, color: Colors.red),
                  onPressed: () => _showPermanentDeleteDialog(
                      'account', account['id'], name),
                  tooltip: AppLocalizations.of(context)
                          ?.translate('permanent_delete') ??
                      'Permanent Delete',
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildItemsListForCategories(List<CategoryModel> categories) {
    if (categories.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.delete_sweep_outlined,
              size: 64,
              color: Theme.of(context).colorScheme.outline,
            ),
            const SizedBox(height: 16),
            Text(
              AppLocalizations.of(context)?.translate('no_deleted_items') ??
                  'No deleted items',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              AppLocalizations.of(context)
                      ?.translate('items_will_appear_here') ??
                  'Deleted items will appear here',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.outline,
                  ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: categories.length,
      itemBuilder: (context, index) {
        final category = categories[index];
        String name = category.name ?? 'Category ${category.id ?? 'Unknown'}';
        String subtitle = category.id != null ? 'ID: ${category.id}' : '';

        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: Theme.of(context).colorScheme.primaryContainer,
              child: Icon(
                Icons.category,
                color: Theme.of(context).colorScheme.onPrimaryContainer,
              ),
            ),
            title: Text(name),
            subtitle: subtitle.isNotEmpty ? Text(subtitle) : null,
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon:
                      const Icon(Icons.restore_from_trash, color: Colors.green),
                  onPressed: () =>
                      _showRestoreDialog('category', category.id!, name),
                  tooltip: AppLocalizations.of(context)?.translate('restore') ??
                      'Restore',
                ),
                IconButton(
                  icon: const Icon(Icons.delete_forever, color: Colors.red),
                  onPressed: () => _showPermanentDeleteDialog(
                      'category', category.id!, name),
                  tooltip: AppLocalizations.of(context)
                          ?.translate('permanent_delete') ??
                      'Permanent Delete',
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildItemsListForExpenses(List<Expense> expenses) {
    if (expenses.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.delete_sweep_outlined,
              size: 64,
              color: Theme.of(context).colorScheme.outline,
            ),
            const SizedBox(height: 16),
            Text(
              AppLocalizations.of(context)?.translate('no_deleted_items') ??
                  'No deleted items',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              AppLocalizations.of(context)
                      ?.translate('items_will_appear_here') ??
                  'Deleted items will appear here',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.outline,
                  ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: expenses.length,
      itemBuilder: (context, index) {
        final expense = expenses[index];
        String name = expense.title ?? 'Expense ${expense.id}';
        String subtitle =
            'Amount: ${expense.amount}, Date: ${expense.date.toString()}';

        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: Theme.of(context).colorScheme.primaryContainer,
              child: Icon(
                Icons.money_off,
                color: Theme.of(context).colorScheme.onPrimaryContainer,
              ),
            ),
            title: Text(name),
            subtitle: Text(subtitle),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon:
                      const Icon(Icons.restore_from_trash, color: Colors.green),
                  onPressed: () =>
                      _showRestoreDialog('expense', expense.id!, name),
                  tooltip: AppLocalizations.of(context)?.translate('restore') ??
                      'Restore',
                ),
                IconButton(
                  icon: const Icon(Icons.delete_forever, color: Colors.red),
                  onPressed: () =>
                      _showPermanentDeleteDialog('expense', expense.id!, name),
                  tooltip: AppLocalizations.of(context)
                          ?.translate('permanent_delete') ??
                      'Permanent Delete',
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildItemsListForIncome(List<IncomeModel> incomeList) {
    if (incomeList.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.delete_sweep_outlined,
              size: 64,
              color: Theme.of(context).colorScheme.outline,
            ),
            const SizedBox(height: 16),
            Text(
              AppLocalizations.of(context)?.translate('no_deleted_items') ??
                  'No deleted items',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              AppLocalizations.of(context)
                      ?.translate('items_will_appear_here') ??
                  'Deleted items will appear here',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.outline,
                  ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: incomeList.length,
      itemBuilder: (context, index) {
        final income = incomeList[index];
        String name = income.title ?? 'Income ${income.id}';
        String subtitle =
            'Amount: ${income.amount}, Date: ${income.date.toString()}';

        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: Theme.of(context).colorScheme.primaryContainer,
              child: Icon(
                Icons.attach_money_outlined,
                color: Theme.of(context).colorScheme.onPrimaryContainer,
              ),
            ),
            title: Text(name),
            subtitle: Text(subtitle),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon:
                      const Icon(Icons.restore_from_trash, color: Colors.green),
                  onPressed: () =>
                      _showRestoreDialog('income', income.id!, name),
                  tooltip: AppLocalizations.of(context)?.translate('restore') ??
                      'Restore',
                ),
                IconButton(
                  icon: const Icon(Icons.delete_forever, color: Colors.red),
                  onPressed: () =>
                      _showPermanentDeleteDialog('income', income.id!, name),
                  tooltip: AppLocalizations.of(context)
                          ?.translate('permanent_delete') ??
                      'Permanent Delete',
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: AppLocalizations.of(context)?.translate('trash') ?? 'Trash',
        actions: [],
      ),
      body: Column(
        children: [
          Container(
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              boxShadow: [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: TabBar(
              controller: _tabController,
              indicatorColor: Theme.of(context).colorScheme.primary,
              labelColor: Theme.of(context).colorScheme.primary,
              unselectedLabelColor: Colors.grey[600],
              isScrollable: true,
              tabs: [
                Tab(
                  text: AppLocalizations.of(context)?.translate('accounts') ??
                      'Accounts',
                  icon: Icon(Icons.account_balance_wallet),
                ),
                Tab(
                  text: AppLocalizations.of(context)?.translate('categories') ??
                      'Categories',
                  icon: Icon(Icons.category),
                ),
                Tab(
                  text: AppLocalizations.of(context)?.translate('expenses') ??
                      'Expenses',
                  icon: Icon(Icons.money_off),
                ),
                Tab(
                  text: AppLocalizations.of(context)?.translate('income') ??
                      'Income',
                  icon: Icon(Icons.attach_money_outlined),
                ),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildItemsListForAccounts(_deletedAccounts),
                _buildItemsListForCategories(_deletedCategories),
                _buildItemsListForExpenses(_deletedExpenses),
                _buildItemsListForIncome(_deletedIncome),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }
}
