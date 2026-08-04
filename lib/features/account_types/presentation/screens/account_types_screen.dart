import 'package:flutter/material.dart';
import 'package:cash_notes/core/database/database_manager.dart';
import '../../domain/entities/account_type_entity.dart';
import '../../domain/repositories/account_type_repository.dart';
import '../../data/repositories/account_type_repository_impl.dart';
import '../../data/datasources/account_type_local_data_source_impl.dart';

class AccountTypesScreen extends StatefulWidget {
  const AccountTypesScreen({super.key});

  @override
  State<AccountTypesScreen> createState() => _AccountTypesScreenState();
}

class _AccountTypesScreenState extends State<AccountTypesScreen> {
  AccountTypeRepository? _repository;
  List<AccountTypeEntity> _accountTypes = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _initializeRepository();
  }

  void _initializeRepository() async {
    await DatabaseManager().initialize();
    _repository = AccountTypeRepositoryImpl(
      localDataSource: AccountTypeLocalDataSourceImpl(
        databaseManager: DatabaseManager(),
      ),
    );
    _loadAccountTypes();
  }

  Future<void> _loadAccountTypes() async {
    setState(() => _isLoading = true);
    
    final result = await _repository!.getAllAccountTypes();
    result.fold(
      (failure) => _showError('Failed to load account types'),
      (types) => setState(() {
        _accountTypes = types;
        _isLoading = false;
      }),
    );
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
    setState(() => _isLoading = false);
  }

  void _showInfoDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Account Types'),
        content: const Text('Account types are predefined and cannot be modified. Each type determines what transactions can be performed:\n\n• Expenses: Only expense transactions\n• Incomes: Only income transactions\n• Both: Both expense and income transactions'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showEditTypeDialog(AccountTypeEntity accountType) {
    if (_repository == null) {
      _showError('Repository not initialized');
      return;
    }

    final nameController = TextEditingController(text: accountType.name);
    String selectedIcon = accountType.icon.codePoint.toString();
    final colorController = TextEditingController(text: accountType.color ?? '');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Account Type'),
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
              DropdownButtonFormField<String>(
                initialValue: selectedIcon,
                decoration: const InputDecoration(
                  labelText: 'Icon',
                  border: OutlineInputBorder(),
                ),
                items: _getIconItems(),
                onChanged: (value) => selectedIcon = value!,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: colorController,
                decoration: const InputDecoration(
                  labelText: 'Color (optional)',
                  border: OutlineInputBorder(),
                ),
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
                await _updateAccountType(
                  accountType.id!,
                  nameController.text,
                  int.parse(selectedIcon),
                  colorController.text.isNotEmpty ? colorController.text : null,
                );
                Navigator.pop(context);
              }
            },
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }

  List<DropdownMenuItem<String>> _getIconItems() {
    final icons = [
      {'icon': Icons.account_balance_wallet, 'name': 'Wallet'},
      {'icon': Icons.account_balance, 'name': 'Bank'},
      {'icon': Icons.savings, 'name': 'Savings'},
      {'icon': Icons.credit_card, 'name': 'Credit Card'},
      {'icon': Icons.monetization_on, 'name': 'Money'},
      {'icon': Icons.business, 'name': 'Business'},
    ];

    return icons.map((icon) {
      return DropdownMenuItem<String>(
        value: (icon['icon'] as IconData).codePoint.toString(),
        child: Row(
          children: [
            Icon(icon['icon'] as IconData),
            const SizedBox(width: 8),
            Text(icon['name'] as String),
          ],
        ),
      );
    }).toList();
  }

  Future<void> _createAccountType(String name, int iconCodePoint, String? color) async {
    if (_repository == null) {
      _showError('Repository not initialized');
      return;
    }

    final result = await _repository!.createAccountType(
      AccountTypeEntity(
        name: name,
        icon: IconData(iconCodePoint, fontFamily: 'MaterialIcons'),
        color: color,
      ),
    );

    result.fold(
      (failure) => _showError('Failed to create account type'),
      (_) => _loadAccountTypes(),
    );
  }

  Future<void> _updateAccountType(int id, String name, int iconCodePoint, String? color) async {
    if (_repository == null) {
      _showError('Repository not initialized');
      return;
    }

    final result = await _repository!.updateAccountType(
      AccountTypeEntity(
        id: id,
        name: name,
        icon: IconData(iconCodePoint, fontFamily: 'MaterialIcons'),
        color: color,
      ),
    );

    result.fold(
      (failure) => _showError('Failed to update account type'),
      (_) => _loadAccountTypes(),
    );
  }

  Future<void> _deleteAccountType(AccountTypeEntity accountType) async {
    if (_repository == null) {
      _showError('Repository not initialized');
      return;
    }

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Account Type'),
        content: Text('Are you sure you want to delete "${accountType.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final result = await _repository!.deleteAccountType(accountType.id!);
      result.fold(
        (failure) => _showError('Failed to delete account type'),
        (_) => _loadAccountTypes(),
      );
    }
  }

  Widget _buildAccountTypeCard(AccountTypeEntity accountType) {
    String getTransactionTypeDescription() {
      switch (accountType.transactionType) {
        case 'expenses':
          return 'Only expense transactions';
        case 'incomes':
          return 'Only income transactions';
        case 'both':
          return 'Both expense and income transactions';
        default:
          return 'Unknown transaction type';
      }
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: accountType.color != null
              ? Color(int.parse(accountType.color!.replaceAll('#', '0x')))
              : Theme.of(context).colorScheme.primaryContainer,
          child: Icon(
            accountType.icon,
            color: accountType.color != null ? Colors.white : null,
          ),
        ),
        title: Text(accountType.name),
        subtitle: Text(getTransactionTypeDescription()),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Account Types'),
        actions: [
          IconButton(
            icon: const Icon(Icons.info),
            onPressed: _showInfoDialog,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _accountTypes.length,
              itemBuilder: (context, index) => _buildAccountTypeCard(_accountTypes[index]),
            ),
    );
  }
}