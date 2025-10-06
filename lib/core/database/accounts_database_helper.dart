import 'package:sqflite/sqflite.dart';
import 'base_database_helper.dart';

class AccountsDatabaseHelper {
  static AccountsDatabaseHelper? _instance;
  static Database? _database;

  static AccountsDatabaseHelper getInstance() {
    _instance ??= AccountsDatabaseHelper._init();
    return _instance!;
  }

  AccountsDatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await BaseDatabaseHelper.instance.database;
    return _database!;
  }

  Future<int> createAccount(Map<String, dynamic> account) async {
    final db = await database;
    return await db.insert('accounts', {
      ...account,
      'is_deleted': 0,
      'created_at': DateTime.now().toIso8601String(),
      'updated_at': DateTime.now().toIso8601String(),
    });
  }

  Future<List<Map<String, dynamic>>> readAllAccounts() async {
    final db = await database;
    return await db.query('accounts', where: 'is_deleted = 0');
  }

  Future<Map<String, dynamic>?> readAccount(int id) async {
    final db = await database;
    final result = await db.query('accounts', where: 'id = ? AND is_deleted = 0', whereArgs: [id]);
    return result.isNotEmpty ? result.first : null;
  }

  Future<int> updateAccount(int id, Map<String, dynamic> account) async {
    final db = await database;
    return await db.update(
      'accounts',
      {
        ...account,
        'updated_at': DateTime.now().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteAccount(int id) async {
    final db = await database;
    return await db.update(
      'accounts',
      {'is_deleted': 1, 'updated_at': DateTime.now().toIso8601String()},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> restoreAccount(int id) async {
    final db = await database;
    return await db.update(
      'accounts',
      {'is_deleted': 0, 'updated_at': DateTime.now().toIso8601String()},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<Map<String, dynamic>>> readAllDeletedAccounts() async {
    final db = await database;
    return await db.query('accounts', where: 'is_deleted = 1');
  }

  Future<double> getAccountBalance(int accountId) async {
    final db = await database;
    final result = await db.query(
      'accounts',
      where: 'id = ?',
      whereArgs: [accountId],
    );
    if (result.isNotEmpty) {
      return result.first['balance'] as double? ?? 0.0;
    }
    return 0.0;
  }

  Future<void> updateAccountBalance(int accountId, double amount, bool isDebit) async {
    final db = await database;
    final accounts = await db.query('accounts', where: 'id = ?', whereArgs: [accountId]);
    if (accounts.isNotEmpty) {
      final currentBalance = accounts.first['balance'] as double;
      final newBalance = isDebit ? currentBalance - amount : currentBalance + amount;
      await db.update(
        'accounts',
        {
          'balance': newBalance,
          'updated_at': DateTime.now().toIso8601String(),
        },
        where: 'id = ?',
        whereArgs: [accountId],
      );
    }
  }

  Future<double> getAccountExpenses(int accountId) async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT SUM(amount) as total FROM expenses WHERE account_id = ? AND is_deleted = 0',
      [accountId],
    );
    return (result.first['total'] as double?) ?? 0.0;
  }

  Future<double> getAccountIncome(int accountId) async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT SUM(amount) as total FROM income WHERE account_id = ? AND is_deleted = 0',
      [accountId],
    );
    return (result.first['total'] as double?) ?? 0.0;
  }
}