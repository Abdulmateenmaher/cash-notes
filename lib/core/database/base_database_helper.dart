import 'dart:async';
import 'package:flutter/material.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'database_version_manager.dart';

class BaseDatabaseHelper {
  static final BaseDatabaseHelper instance = BaseDatabaseHelper._init();
  static Database? _database;

  BaseDatabaseHelper._init();

    Future<Database> get database async {
    if (_database != null) return _database!;
    try {
      _database = await _initDB('expenses.db');
      return _database!;
    } catch (e) {
      // If database fails, try to delete and recreate
      print('Database initialization error: $e');
      await clearDatabase();
      _database = await _initDB('expenses.db');
      return _database!;
    }
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    // Open the database with version management for proper migrations
    return await openDatabase(
      path,
      version: _getDatabaseVersion(),
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
      singleInstance: false,
    );
  }

  // Auto-calculate database version using version manager
  int _getDatabaseVersion() {
    return DatabaseVersionManager.getCurrentVersion();
  }
  
  // Migration methods for better version management
  Future<void> _migrateToVersion2(Database db) async {
    await _safeAddColumn(db, 'expenses', 'account_id', 'account_id INTEGER DEFAULT 1');
  }
  
  Future<void> _migrateToVersion3(Database db) async {
    await db.execute('UPDATE expenses SET account_id = 1 WHERE account_id IS NULL');
  }
  
  Future<void> _migrateToVersion4(Database db) async {
    await _createSettingsTable(db);
  }
  
  Future<void> _migrateToVersion5(Database db) async {
    await _safeAddColumn(db, 'income', 'account_id', 'account_id INTEGER DEFAULT 1');
    // Update existing records to have default value
    await db.execute('UPDATE income SET account_id = 1 WHERE account_id IS NULL');
  }
  
  // Helper method to safely add a column
  Future<void> _safeAddColumn(Database db, String table, String columnName, String columnDef) async {
    try {
      // Check if the column already exists first
      final columns = await db.rawQuery('PRAGMA table_info($table)');
      bool columnExists = columns.any((columnInfo) => columnInfo['name'] == columnName);
      
      if (!columnExists) {
        await db.execute('ALTER TABLE $table ADD COLUMN $columnDef');
      }
    } on Exception catch (e) {
      String errorMessage = e.toString().toLowerCase();
      // If it's a duplicate column error, we can safely ignore it
      if (!errorMessage.contains('duplicate column name') &&
          !errorMessage.contains('duplicate') &&
          !errorMessage.contains('already exists') &&
          !errorMessage.contains('such column') &&
          !errorMessage.contains('no such column')) {
        rethrow; // Re-throw if it's a different error
      }
    }
  }

  Future<void> _migrateToVersion6(Database db) async {
    await _safeAddColumn(db, 'accounts', 'start_date', 'start_date TEXT');
    await _safeAddColumn(db, 'accounts', 'end_date', 'end_date TEXT');
  }
  
  Future<void> _migrateToVersion7(Database db) async {
    // Add is_deleted column to all tables for soft delete
    await _safeAddColumn(db, 'accounts', 'is_deleted', 'is_deleted INTEGER DEFAULT 0');
    await _safeAddColumn(db, 'expenses', 'is_deleted', 'is_deleted INTEGER DEFAULT 0');
    await _safeAddColumn(db, 'income', 'is_deleted', 'is_deleted INTEGER DEFAULT 0');
    await _safeAddColumn(db, 'categories', 'is_deleted', 'is_deleted INTEGER DEFAULT 0');
  }
  
  Future<void> _migrateToVersion8(Database db) async {
    // Add timestamps to all tables
    await _safeAddColumn(db, 'accounts', 'created_at', 'created_at TEXT DEFAULT CURRENT_TIMESTAMP');
    await _safeAddColumn(db, 'accounts', 'updated_at', 'updated_at TEXT DEFAULT CURRENT_TIMESTAMP');
    
    await _safeAddColumn(db, 'categories', 'created_at', 'created_at TEXT DEFAULT CURRENT_TIMESTAMP');
    await _safeAddColumn(db, 'categories', 'updated_at', 'updated_at TEXT DEFAULT CURRENT_TIMESTAMP');
    
    await _safeAddColumn(db, 'expenses', 'created_at', 'created_at TEXT DEFAULT CURRENT_TIMESTAMP');
    await _safeAddColumn(db, 'expenses', 'updated_at', 'updated_at TEXT DEFAULT CURRENT_TIMESTAMP');
    
    await _safeAddColumn(db, 'income', 'created_at', 'created_at TEXT DEFAULT CURRENT_TIMESTAMP');
    await _safeAddColumn(db, 'income', 'updated_at', 'updated_at TEXT DEFAULT CURRENT_TIMESTAMP');
    
    await _safeAddColumn(db, 'settings', 'created_at', 'created_at TEXT DEFAULT CURRENT_TIMESTAMP');
    await _safeAddColumn(db, 'settings', 'updated_at', 'updated_at TEXT DEFAULT CURRENT_TIMESTAMP');
  }

  Future<void> _migrateToVersion9(Database db) async {
    // Add account_types table
    await db.execute('''CREATE TABLE IF NOT EXISTS account_types (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL UNIQUE,
      icon INTEGER NOT NULL,
      color TEXT,
      is_default INTEGER DEFAULT 0
    )''');

    // Insert default account types
    final defaultAccountTypes = [
      {'name': 'Cash', 'icon': Icons.account_balance_wallet.codePoint, 'is_default': 1},
      {'name': 'Bank', 'icon': Icons.account_balance.codePoint, 'is_default': 1},
      {'name': 'Savings', 'icon': Icons.savings.codePoint, 'is_default': 1},
      {'name': 'Credit Card', 'icon': Icons.credit_card.codePoint, 'is_default': 0},
    ];

    for (var type in defaultAccountTypes) {
      await db.insert('account_types', type);
    }
  }

  Future<void> _migrateToVersion10(Database db) async {
    // Add transaction_type field to account_types table
    await _safeAddColumn(db, 'account_types', 'transaction_type', 'transaction_type TEXT NOT NULL DEFAULT \'both\'');
    
    // Clear existing account types and insert new static types
    await db.delete('account_types');
    
    // Insert the three static account types
    final staticAccountTypes = [
      {
        'name': 'Expenses',
        'icon': Icons.money_off.codePoint,
        'color': '#FF5722',
        'is_default': 1,
        'transaction_type': 'expenses  ⬆️'
      },
      {
        'name': 'Incomes',
        'icon': Icons.attach_money.codePoint,
        'color': '#4CAF50',
        'is_default': 1,
        'transaction_type': 'incomes  ⬇️'
      },
      {
        'name': 'Both',
        'icon': Icons.account_balance_wallet.codePoint,
        'color': '#2196F3',
        'is_default': 1,
        'transaction_type': 'both  ↕️'
      },
    ];

    for (var type in staticAccountTypes) {
      await db.insert('account_types', type);
    }
  }

  Future _createDB(Database db, int version) async {
    await _createAccountsTable(db);
    await _createCategoriesTable(db);
    await _createExpensesTable(db);
    await _createIncomeTable(db);
    await _createSettingsTable(db);
    await _createAccountTypesTable(db);
    await _createContactsTable(db);
  }

  Future<void> _createAccountsTable(Database db) async {
    await db.execute('''CREATE TABLE accounts (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL,
      type TEXT NOT NULL,
      balance REAL NOT NULL,
      currency TEXT NOT NULL,
      start_date TEXT,
      end_date TEXT,
      is_deleted INTEGER DEFAULT 0,
      created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
      updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
    )''');
  }

  Future<void> _createCategoriesTable(Database db) async {
    await db.execute('''CREATE TABLE categories (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL,
      icon TEXT,
      is_deleted INTEGER DEFAULT 0,
      created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
      updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
    )''');
  }

  Future<void> _createExpensesTable(Database db) async {
    await db.execute('''CREATE TABLE expenses (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      title TEXT NOT NULL,
      amount REAL NOT NULL,
      date TEXT NOT NULL,
      category TEXT NOT NULL,
      account_id INTEGER DEFAULT 1,
      is_deleted INTEGER DEFAULT 0,
      created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
      updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
    )''');
  }

  Future<void> _createIncomeTable(Database db) async {
    await db.execute('''CREATE TABLE income (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      title TEXT NOT NULL,
      amount REAL NOT NULL,
      date TEXT NOT NULL,
      category TEXT NOT NULL,
      account_id INTEGER,
      is_deleted INTEGER DEFAULT 0,
      created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
      updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
    )''');
  }

  Future<void> _createSettingsTable(Database db) async {
    await db.execute('''CREATE TABLE settings (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      key TEXT NOT NULL UNIQUE,
      value TEXT NOT NULL,
      created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
      updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
    )''');
  }

Future<void> _createAccountTypesTable(Database db) async {
    await db.execute('''CREATE TABLE IF NOT EXISTS account_types (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL UNIQUE,
      icon INTEGER NOT NULL,
      color TEXT,
      is_default INTEGER DEFAULT 0
    )''');

    final defaultAccountTypes = [
      {'name': 'Cash', 'icon': Icons.account_balance_wallet.codePoint, 'is_default': 1},
      {'name': 'Bank', 'icon': Icons.account_balance.codePoint, 'is_default': 1},
      {'name': 'Savings', 'icon': Icons.savings.codePoint, 'is_default': 1},
      {'name': 'Credit Card', 'icon': Icons.credit_card.codePoint, 'is_default': 0},
    ];

    for (var type in defaultAccountTypes) {
      await db.insert('account_types', type);
    }
  }

  Future<void> _createContactsTable(Database db) async {
    await db.execute('''CREATE TABLE IF NOT EXISTS contacts (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL,
      phone TEXT,
      email TEXT,
      address TEXT,
      type TEXT NOT NULL DEFAULT 'person',
      balance REAL NOT NULL DEFAULT 0.0,
      image_path TEXT,
      is_deleted INTEGER DEFAULT 0,
      created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
      updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
    )''');

    await db.execute('''CREATE TABLE IF NOT EXISTS contact_transactions (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      contact_id INTEGER NOT NULL,
      type TEXT NOT NULL,
      amount REAL NOT NULL,
      description TEXT,
      date TEXT NOT NULL,
      image_path TEXT,
      is_deleted INTEGER DEFAULT 0,
      created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
      updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
      FOREIGN KEY (contact_id) REFERENCES contacts(id) ON DELETE CASCADE
    )''');
  }

  Future<void> _migrateToVersion11(Database db) async {
    await db.execute('''CREATE TABLE IF NOT EXISTS contacts (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL,
      phone TEXT,
      email TEXT,
      address TEXT,
      type TEXT NOT NULL DEFAULT 'person',
      balance REAL NOT NULL DEFAULT 0.0,
      is_deleted INTEGER DEFAULT 0,
      created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
      updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
    )''');

    await db.execute('''CREATE TABLE IF NOT EXISTS contact_transactions (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      contact_id INTEGER NOT NULL,
      type TEXT NOT NULL,
      amount REAL NOT NULL,
      description TEXT,
      date TEXT NOT NULL,
      is_deleted INTEGER DEFAULT 0,
      created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
      updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
      FOREIGN KEY (contact_id) REFERENCES contacts(id) ON DELETE CASCADE
    )''');
  }

  Future<void> _migrateToVersion12(Database db) async {
    await _safeAddColumn(db, 'contacts', 'image_path', 'image_path TEXT');
    await _safeAddColumn(db, 'contact_transactions', 'image_path', 'image_path TEXT');
  }

  Future _upgradeDB(Database db, int oldVersion, int newVersion) async {
    print('Database upgrade triggered from version $oldVersion to $newVersion');
    
    if (oldVersion < 2) {
      await _migrateToVersion2(db);
    }
    if (oldVersion < 3) {
      await _migrateToVersion3(db);
    }
    if (oldVersion < 4) {
      await _migrateToVersion4(db);
    }
    if (oldVersion < 5) {
      await _migrateToVersion5(db);
    }
    if (oldVersion < 6) {
      await _migrateToVersion6(db);
    }
    if (oldVersion < 7) {
      await _migrateToVersion7(db);
    }
    if (oldVersion < 8) {
      await _migrateToVersion8(db);
    }
    if (oldVersion < 9) {
      await _migrateToVersion9(db);
    }
    if (oldVersion < 10) {
      await _migrateToVersion10(db);
    }
    if (oldVersion < 11) {
      await _migrateToVersion11(db);
    }
    if (oldVersion < 12) {
      await _migrateToVersion12(db);
    }
  }

  Future<void> close() async {
    final db = await instance.database;
    db.close();
  }

  Future<void> clearDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'expenses.db');
    await deleteDatabase(path);
    _database = null; // Reset the instance to force reinitialization
  }
}