import 'package:sqflite/sqflite.dart';
import '../database/base_database_helper.dart';
import '../../features/expenses/domain/entities/expense.dart';

class ExpensesDatabaseHelper {
  static ExpensesDatabaseHelper? _instance;
  static Database? _database;

  static ExpensesDatabaseHelper getInstance() {
    _instance ??= ExpensesDatabaseHelper._init();
    return _instance!;
  }

  ExpensesDatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await BaseDatabaseHelper.instance.database;
    return _database!;
  }

  Future<int> createExpense(Expense expense) async {
    final db = await database;
    return await db.insert('expenses', {
      'title': expense.title,
      'amount': expense.amount,
      'date': expense.date.toIso8601String(),
      'category': expense.category,
      'account_id': expense.accountId,
      'is_deleted': 0,
      'created_at': DateTime.now().toIso8601String(),
      'updated_at': DateTime.now().toIso8601String(),
    });
  }

  Future<List<Expense>> readAllExpenses() async {
    final db = await database;
    const orderBy = 'date DESC';
    final result = await db.query('expenses', where: 'is_deleted = 0', orderBy: orderBy);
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
    final db = await database;
    const orderBy = 'date DESC';
    final result = await db.query(
      'expenses',
      where: 'account_id = ? AND is_deleted = 0',
      whereArgs: [accountId],
      orderBy: orderBy,
    );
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
      DateTime startDate, DateTime endDate, {
      int? accountId,
    }) async {
    final db = await database;
    const orderBy = 'date DESC';
    String where = 'date >= ? AND date <= ? AND is_deleted = 0';
    List<dynamic> whereArgs = [
      startDate.toIso8601String(),
      endDate.toIso8601String(),
    ];

    if (accountId != null) {
      where += ' AND account_id = ?';
      whereArgs.add(accountId);
    }

    final result = await db.query(
      'expenses',
      where: where,
      whereArgs: whereArgs,
      orderBy: orderBy,
    );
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

  Future<Expense?> readExpense(int id) async {
    final db = await database;
    final maps = await db.query(
      'expenses',
      where: 'id = ? AND is_deleted = 0',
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

  Future<int> updateExpense(Expense expense) async {
    final db = await database;
    return await db.update(
      'expenses',
      {
        'title': expense.title,
        'amount': expense.amount,
        'date': expense.date.toIso8601String(),
        'category': expense.category,
        'account_id': expense.accountId,
        'updated_at': DateTime.now().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [expense.id],
    );
  }

  Future<int> deleteExpense(int id) async {
    final db = await database;
    return await db.update(
      'expenses',
      {'is_deleted': 1, 'updated_at': DateTime.now().toIso8601String()},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> restoreExpense(int id) async {
    final db = await database;
    return await db.update(
      'expenses',
      {'is_deleted': 0, 'updated_at': DateTime.now().toIso8601String()},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<Expense>> readAllDeletedExpenses() async {
    final db = await database;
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
            ))
        .toList();
  }

  Future<List<Map<String, dynamic>>> getExpensesByDateRangeAndAccount(
      DateTime startDate, DateTime endDate, int accountId) async {
    final db = await database;
    const orderBy = 'date DESC';
    final result = await db.query(
      'expenses',
      where: 'date >= ? AND date <= ? AND account_id = ? AND is_deleted = 0',
      whereArgs: [
        startDate.toIso8601String(),
        endDate.toIso8601String(),
        accountId
      ],
      orderBy: orderBy,
    );
    return result;
  }
}