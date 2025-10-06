import 'dart:async';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../../features/expenses/domain/entities/expense.dart';
import '../../features/expenses/data/models/expense_model.dart';
import '../../features/categories/data/models/CategoryModel.dart';
import '../../features/categories/domain/entities/CategoryEntity.dart';
import '../../features/income/data/models/income_model.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    try {
      _database = await _initDB('expenses.db');
      return _database!;
    } catch (e) {
      // If database fails, try to delete and recreate
      print('Database initialization error: $e');
      final dbPath = await getDatabasesPath();
      final path = join(dbPath, 'expenses.db');
      print('Deleting database at path: $path');
      await deleteDatabase(path);
      _database = await _initDB('expenses.db');
      return _database!;
    }
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    // Try to open the database with error handling
    try {
      return await openDatabase(
        path,
        version: 8, // Increment version to handle column duplicate issues
        onCreate: _createDB,
        onUpgrade: _upgradeDB,
      );
    } catch (e) {
      // If it fails due to schema issues, delete the database and recreate it
      print('Database opening failed: $e');
      if (e.toString().contains('duplicate column name')) {
        print('Detected duplicate column error, deleting database and recreating...');
        await deleteDatabase(path);
        // After deleting, recreate with the new version
        return await openDatabase(
          path,
          version: 8,
          onCreate: _createDB,
          onUpgrade: _upgradeDB,
        );
      } else {
        rethrow; // Re-throw if it's a different error
      }
    }
  }

  Future _createDB(Database db, int version) async {
    const idType = 'INTEGER PRIMARY KEY AUTOINCREMENT';
    const textType = 'TEXT NOT NULL';
    const realType = 'REAL NOT NULL';

    await _createTables(db);
  }

    Future _upgradeDB(Database db, int oldVersion, int newVersion) async {
    // Handle upgrades from each previous version
    if (oldVersion < 2) {
      try {
        await db.execute(
            'ALTER TABLE expenses ADD COLUMN account_id INTEGER DEFAULT 1');
      } catch (e) {
        // Ignore duplicate column error if it already exists
        if (e.toString().contains('duplicate column name') && 
            e.toString().contains('account_id')) {
          // Column already exists, continue with upgrade
        } else {
          rethrow; // Re-throw if it's a different error
        }
      }
    }
    if (oldVersion < 3) {
      await db.execute(
          'UPDATE expenses SET account_id = 1 WHERE account_id IS NULL');
    }
    if (oldVersion < 4) {
      await db.execute('''CREATE TABLE settings (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  key TEXT NOT NULL UNIQUE,
  value TEXT NOT NULL
)''');
    }
    if (oldVersion < 5) {
      // Add account_id column to income table if it doesn't exist
      try {
        final incomeColumns = await db.rawQuery(
            'PRAGMA table_info(income)');
        final incomeColumnNames = incomeColumns
            .map((column) => column['name'] as String)
            .toList();
        
        if (!incomeColumnNames.contains('account_id')) {
          await db.execute(
              'ALTER TABLE income ADD COLUMN account_id INTEGER DEFAULT 1');
          await db.execute(
              'UPDATE income SET account_id = 1 WHERE account_id IS NULL');
        }
      } catch (e) {
        // Ignore duplicate column errors if they already exist
        if (e.toString().contains('duplicate column name') && 
            e.toString().contains('account_id')) {
          // Column already exists, continue with upgrade
        } else {
          rethrow; // Re-throw if it's a different error
        }
      }
    }
    if (oldVersion < 6) {
      // Add start_date and end_date columns to accounts table if they don't exist
      try {
        final accountsColumns = await db.rawQuery(
            'PRAGMA table_info(accounts)');
        final accountsColumnNames = accountsColumns
            .map((column) => column['name'] as String)
            .toList();
        
        if (!accountsColumnNames.contains('start_date')) {
          await db.execute('ALTER TABLE accounts ADD COLUMN start_date TEXT');
        }
        
        if (!accountsColumnNames.contains('end_date')) {
          await db.execute('ALTER TABLE accounts ADD COLUMN end_date TEXT');
        }
      } catch (e) {
        // Ignore duplicate column errors if they already exist
        if (e.toString().contains('duplicate column name') && 
            (e.toString().contains('start_date') || e.toString().contains('end_date'))) {
          // Column already exists, continue with upgrade
        } else {
          rethrow; // Re-throw if it's a different error
        }
      }
    }
    if (oldVersion < 7) {
      // Add is_deleted column to all tables for soft delete if they don't exist
      try {
        // Check accounts table
        final accountsColumns = await db.rawQuery(
            'PRAGMA table_info(accounts)');
        final accountsColumnNames = accountsColumns
            .map((column) => column['name'] as String)
            .toList();
        
        if (!accountsColumnNames.contains('is_deleted')) {
          await db.execute('ALTER TABLE accounts ADD COLUMN is_deleted INTEGER DEFAULT 0');
        }
        
        // Check expenses table
        final expensesColumns = await db.rawQuery(
            'PRAGMA table_info(expenses)');
        final expensesColumnNames = expensesColumns
            .map((column) => column['name'] as String)
            .toList();
        
        if (!expensesColumnNames.contains('is_deleted')) {
          await db.execute('ALTER TABLE expenses ADD COLUMN is_deleted INTEGER DEFAULT 0');
        }
        
        // Check income table
        final incomeColumns = await db.rawQuery(
            'PRAGMA table_info(income)');
        final incomeColumnNames = incomeColumns
            .map((column) => column['name'] as String)
            .toList();
        
        if (!incomeColumnNames.contains('is_deleted')) {
          await db.execute('ALTER TABLE income ADD COLUMN is_deleted INTEGER DEFAULT 0');
        }
        
        // Check categories table
        final categoriesColumns = await db.rawQuery(
            'PRAGMA table_info(categories)');
        final categoriesColumnNames = categoriesColumns
            .map((column) => column['name'] as String)
            .toList();
        
        if (!categoriesColumnNames.contains('is_deleted')) {
          await db.execute('ALTER TABLE categories ADD COLUMN is_deleted INTEGER DEFAULT 0');
        }
      } catch (e) {
        // Ignore duplicate column errors if they already exist
        if (e.toString().contains('duplicate column name') && 
            e.toString().contains('is_deleted')) {
          // Column already exists, continue with upgrade
        } else {
          rethrow; // Re-throw if it's a different error
        }
      }
    }
    
    if (oldVersion < 8) {
      // Version 8: No schema changes, just incrementing version to fix existing database issues
      // This ensures any databases with inconsistent states get updated to the latest version
    }
  }

  Future _createTables(Database db) async {
    const idType = 'INTEGER PRIMARY KEY AUTOINCREMENT';
    const textType = 'TEXT NOT NULL';
    const realType = 'REAL NOT NULL';

    await db.execute('''CREATE TABLE IF NOT EXISTS accounts (
  id $idType,
  name $textType,
  type $textType,
  balance $realType,
  currency $textType,
  start_date TEXT,
  end_date TEXT,
  is_deleted INTEGER DEFAULT 0
)''');

    await db.execute('''
CREATE TABLE categories (
  id $idType,
  name $textType,
  icon $textType
)
''');

    await db.execute('''
CREATE TABLE expenses (
  id $idType,
  title $textType,
  amount $realType,
  date $textType,
  category $textType,
  account_id INTEGER DEFAULT 1
)
''');

    await db.execute('''
CREATE TABLE income (
  id $idType,
  title $textType,
  amount $realType,
  date $textType,
  category $textType,
  account_id INTEGER
)
''');

    await db.execute('''
CREATE TABLE settings (
  id $idType,
  key $textType UNIQUE,
  value $textType
)
''');

    await db.insert('accounts',
        {'name': 'Cash', 'type': 'cash', 'balance': 0.0, 'currency': 'AFN'});

    // Insert default categories
    final defaultCategories = [
      {'name': 'Food', 'icon': 'food'},
      {'name': 'Transport', 'icon': 'transport'},
      {'name': 'Shopping', 'icon': 'shopping'},
      {'name': 'Entertainment', 'icon': 'entertainment'},
      {'name': 'Health', 'icon': 'health'},
      {'name': 'Education', 'icon': 'education'},
      {'name': 'Utilities', 'icon': 'utilities'},
      {'name': 'Home', 'icon': 'home'},
    ];

    for (var category in defaultCategories) {
      await db.insert('categories', category);
    }
  }

  Future<List<Map<String, dynamic>>> readAllAccounts() async {
    final db = await instance.database;
    return await db.query('accounts', where: 'is_deleted = 0');
  }

  Future<double> getAccountExpenses(int accountId) async {
    final db = await instance.database;
    final result = await db.rawQuery(
      'SELECT SUM(amount) as total FROM expenses WHERE account_id = ?',
      [accountId],
    );
    return (result.first['total'] as double?) ?? 0.0;
  }

  Future<IncomeModel> createIncome(IncomeModel income) async {
    final db = await instance.database;
    final data = income.toDb();
    final id = await db.insert('income', data);
    return IncomeModel(
      id: id,
      title: data['title'],
      amount: data['amount'],
      date: DateTime.parse(data['date']),
      category: data['category'],
      accountId: data['account_id'],
    );
  }

  Future<List<IncomeModel>> readAllIncomes() async {
    final db = await instance.database;
    const orderBy = 'date DESC';
    final result = await db.query('income', orderBy: orderBy);
    return result.map((json) => IncomeModel.fromDb(json)).toList();
  }

  Future<int> updateIncome(IncomeModel income) async {
    final db = await instance.database;
    final data = income.toDb();
    return db.update(
      'income',
      data,
      where: 'id = ?',
      whereArgs: [data['id']],
    );
  }

  Future<int> deleteIncome(int id) async {
    final db = await instance.database;
    return await db.delete(
      'income',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<IncomeModel> readIncome(int id) async {
    final db = await instance.database;
    final maps = await db.query(
      'income',
      columns: ['id', 'title', 'amount', 'date', 'category', 'account_id'],
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      return IncomeModel.fromDb(maps.first);
    } else {
      throw Exception('Income ID $id not found');
    }
  }

  Future<CategoryEntity> createCategory(CategoryModel category) async {
    final db = await instance.database;
    final id = await db.insert('categories', category.toDb());
    return category.copyWith(id: id);
  }

  Future<List<CategoryEntity>> readAllCategories() async {
    final db = await instance.database;
    const orderBy = 'name ASC';
    final result = await db.query('categories', orderBy: orderBy);
    return result.map((json) => CategoryModel.fromDb(json)).toList();
  }

  Future<int> updateCategory(CategoryModel category) async {
    final db = await instance.database;
    return db.update(
      'categories',
      category.toDb(),
      where: 'id = ?',
      whereArgs: [category.id],
    );
  }

  Future<int> deleteCategory(int id) async {
    final db = await instance.database;
    return await db.delete(
      'categories',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<Expense> createExpense(Expense expense) async {
    final db = await instance.database;
    final id = await db.insert('expenses', {
      'title': expense.title,
      'amount': expense.amount,
      'date': expense.date.toIso8601String(),
      'category': expense.category,
      'account_id': expense.accountId,
    });
    return Expense(
      id: id,
      title: expense.title,
      amount: expense.amount,
      date: expense.date,
      category: expense.category,
      accountId: expense.accountId,
    );
  }

  Future<List<Expense>> readAllExpenses() async {
    final db = await instance.database;
    const orderBy = 'date DESC';
    final result = await db.query('expenses', orderBy: orderBy);
    return result
        .map((json) => Expense(
              id: json['id'] as int,
              title: json['title'] as String,
              amount: json['amount'] as double,
              date: DateTime.parse(json['date'] as String),
              category: json['category'] as String,
              accountId: json['account_id'] as int? ?? 1,
            ))
        .toList();
  }

  Future<List<Expense>> readExpensesByAccount(int accountId) async {
    final db = await instance.database;
    const orderBy = 'date DESC';
    final result = await db.query('expenses',
        where: 'account_id = ?', whereArgs: [accountId], orderBy: orderBy);
    return result
        .map((json) => Expense(
            id: json['id'] as int,
            title: json['title'] as String,
            amount: json['amount'] as double,
            date: DateTime.parse(json['date'] as String),
            category: json['category'] as String,
            accountId: json['account_id'] as int? ?? 1))
        .toList();
  }

  Future<List<Expense>> readExpensesByDateRange(
      DateTime startDate, DateTime endDate,
      {int? accountId}) async {
    final db = await instance.database;
    const orderBy = 'date DESC';
    String where = 'date >= ? AND date <= ?';
    List<dynamic> whereArgs = [
      startDate.toIso8601String(),
      endDate.toIso8601String()
    ];

    if (accountId != null) {
      where += ' AND account_id = ?';
      whereArgs.add(accountId);
    }

    final result = await db.query('expenses',
        where: where, whereArgs: whereArgs, orderBy: orderBy);
    return result
        .map((json) => Expense(
            id: json['id'] as int,
            title: json['title'] as String,
            amount: json['amount'] as double,
            date: DateTime.parse(json['date'] as String),
            category: json['category'] as String,
            accountId: json['account_id'] as int? ?? 1))
        .toList();
  }

  Future<int> updateExpense(Expense expense) async {
    final db = await instance.database;
    return db.update(
      'expenses',
      {
        'title': expense.title,
        'amount': expense.amount,
        'date': expense.date.toIso8601String(),
        'category': expense.category,
        'account_id': expense.accountId,
      },
      where: 'id = ?',
      whereArgs: [expense.id],
    );
  }

  Future<int> deleteExpense(int id) async {
    final db = await instance.database;
    return await db.delete(
      'expenses',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> createAccount(Map<String, dynamic> account) async {
    final db = await instance.database;
    return await db.insert('accounts', {
      ...account,
      'is_deleted': 0,
    });
  }

  Future<int> updateAccount(int id, Map<String, dynamic> account) async {
    final db = await instance.database;
    return await db
        .update('accounts', account, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> deleteAccount(int id) async {
    final db = await instance.database;
    return await db.update(
      'accounts',
      {'is_deleted': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> restoreAccount(int id) async {
    final db = await instance.database;
    return await db.update(
      'accounts',
      {'is_deleted': 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<Map<String, dynamic>>> readAllDeletedAccounts() async {
    final db = await instance.database;
    return await db.query('accounts', where: 'is_deleted = 1');
  }

  Future<int> restoreExpense(int id) async {
    final db = await instance.database;
    return await db.update(
      'expenses',
      {'is_deleted': 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<Expense>> readAllDeletedExpenses() async {
    final db = await instance.database;
    const orderBy = 'date DESC';
    final result = await db.query('expenses', where: 'is_deleted = 1', orderBy: orderBy);
    return result
        .map((json) => Expense(
              id: json['id'] as int,
              title: json['title'] as String,
              amount: json['amount'] as double,
              date: DateTime.parse(json['date'] as String),
              category: json['category'] as String,
              accountId: json['account_id'] as int? ?? 1,
              isDeleted: (json['is_deleted'] as int? ?? 0) == 1,
            ))
        .toList();
  }

  Future<List<CategoryModel>> readAllDeletedCategories() async {
    final db = await instance.database;
    const orderBy = 'name ASC';
    final result = await db.query('categories', where: 'is_deleted = 1', orderBy: orderBy);
    return result.map((json) => CategoryModel.fromDb(json)).toList();
  }

  Future<List<IncomeModel>> readAllDeletedIncomes() async {
    final db = await instance.database;
    const orderBy = 'date DESC';
    final result = await db.query('income', where: 'is_deleted = 1', orderBy: orderBy);
    return result.map((json) => IncomeModel.fromDb(json)).toList();
  }

  Future<int> restoreCategory(int id) async {
    final db = await instance.database;
    return await db.update(
      'categories',
      {'is_deleted': 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> restoreIncome(int id) async {
    final db = await instance.database;
    return await db.update(
      'income',
      {'is_deleted': 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<IncomeModel>> readIncomesByAccountId(int accountId) async {
    final db = await instance.database;
    const orderBy = 'date DESC';
    final result = await db.query(
      'income', 
      where: 'account_id = ? AND is_deleted = 0', 
      whereArgs: [accountId], 
      orderBy: orderBy
    );
    return result.map((json) => IncomeModel.fromDb(json)).toList();
  }

  Future<CategoryEntity?> readCategory(int id) async {
    final db = await instance.database;
    final maps = await db.query(
      'categories',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) {
      return CategoryModel.fromDb(maps.first);
    }
    return null;
  }

  Future<Expense?> readExpense(int id) async {
    final db = await instance.database;
    final maps = await db.query(
      'expenses',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) {
      final json = maps.first;
      return Expense(
          id: json['id'] as int,
          title: json['title'] as String,
          amount: json['amount'] as double,
          date: DateTime.parse(json['date'] as String),
          category: json['category'] as String,
          accountId: json['account_id'] as int? ?? 1);
    }
    return null;
  }

  Future<void> updateAccountBalance(
      int accountId, double amount, bool isDebit) async {
    final db = await instance.database;
    final accounts =
        await db.query('accounts', where: 'id = ?', whereArgs: [accountId]);
    if (accounts.isNotEmpty) {
      final currentBalance = accounts.first['balance'] as double;
      final newBalance =
          isDebit ? currentBalance - amount : currentBalance + amount;
      await db.update('accounts', {'balance': newBalance},
          where: 'id = ?', whereArgs: [accountId]);
    }
  }

  Future<double> getAccountBalance(int accountId) async {
    final db = await instance.database;
    final result =
        await db.query('accounts', where: 'id = ?', whereArgs: [accountId]);
    if (result.isNotEmpty) {
      return result.first['balance'] as double? ?? 0.0;
    }
    return 0.0;
  }

  Future<double> getAccountIncome(int accountId) async {
    final db = await instance.database;
    final result = await db.rawQuery(
      'SELECT SUM(amount) as total FROM income WHERE account_id = ?',
      [accountId],
    );
    return (result.first['total'] as double?) ?? 0.0;
  }

  Future<List<Map<String, dynamic>>> getExpensesByDateRangeAndAccount(
      DateTime startDate, DateTime endDate, int accountId) async {
    final db = await instance.database;
    const orderBy = 'date DESC';
    final result = await db.query(
      'expenses',
      where: 'date >= ? AND date <= ? AND account_id = ?',
      whereArgs: [
        startDate.toIso8601String(),
        endDate.toIso8601String(),
        accountId
      ],
      orderBy: orderBy,
    );
    return result;
  }

// Add these methods to your DatabaseHelper class
  Future<void> setSetting(String key, String value) async {
    final db = await instance.database;
    await db.insert(
      'settings',
      {'key': key, 'value': value},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<String?> getSetting(String key) async {
    final db = await instance.database;
    final result = await db.query(
      'settings',
      where: 'key = ?',
      whereArgs: [key],
    );
    return result.isNotEmpty ? result.first['value'] as String : null;
  }

// Add these new methods for backup settings
  Future<void> setAutoBackup(bool enabled) async {
    await setSetting('auto_backup', enabled.toString());
  }

  Future<bool> getAutoBackup() async {
    final value = await getSetting('auto_backup');
    return value == 'true';
  }

  Future<void> setBackupFrequency(String frequency) async {
    await setSetting('backup_frequency', frequency);
  }

  Future<String> getBackupFrequency() async {
    return await getSetting('backup_frequency') ?? 'weekly';
  }

  Future<void> setDataSync(bool enabled) async {
    await setSetting('data_sync', enabled.toString());
  }

  Future<bool> getDataSync() async {
    final value = await getSetting('data_sync');
    return value == 'true';
  }

// Security settings
  Future<void> setSecuritySetting(String option, bool enabled) async {
    await setSetting('security_$option', enabled.toString());
  }

  Future<bool> getSecuritySetting(String option) async {
    final value = await getSetting('security_$option');
    return value == 'true';
  }

  Future<void> close() async {
    final db = await instance.database;
    db.close();
  }
}
