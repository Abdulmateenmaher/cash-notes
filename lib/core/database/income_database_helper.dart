import 'package:sqflite/sqflite.dart';
import 'base_database_helper.dart';
import '../../features/income/data/models/income_model.dart';

class IncomeDatabaseHelper {
  static IncomeDatabaseHelper? _instance;
  static Database? _database;

  static IncomeDatabaseHelper getInstance() {
    _instance ??= IncomeDatabaseHelper._init();
    return _instance!;
  }

  IncomeDatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await BaseDatabaseHelper.instance.database;
    return _database!;
  }

  Future<int> createIncome(IncomeModel income) async {
    final db = await database;
    final data = income.toDb();
    return await db.insert('income', {
      ...data,
      'is_deleted': 0,
      'created_at': DateTime.now().toIso8601String(),
      'updated_at': DateTime.now().toIso8601String(),
    });
  }

  Future<List<IncomeModel>> readAllIncomes() async {
    final db = await database;
    const orderBy = 'date DESC';
    final result = await db.query('income', where: 'is_deleted = 0', orderBy: orderBy);
    return result.map((json) => IncomeModel.fromDb(json)).toList();
  }

  Future<List<IncomeModel>> readIncomesByAccountId(int accountId) async {
    final db = await database;
    const orderBy = 'date DESC';
    final result = await db.query(
      'income', 
      where: 'account_id = ? AND is_deleted = 0', 
      whereArgs: [accountId], 
      orderBy: orderBy
    );
    return result.map((json) => IncomeModel.fromDb(json)).toList();
  }

  Future<IncomeModel?> readIncome(int id) async {
    final db = await database;
    final maps = await db.query(
      'income',
      where: 'id = ? AND is_deleted = 0',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      return IncomeModel.fromDb(maps.first);
    } else {
      return null;
    }
  }

  Future<int> updateIncome(IncomeModel income) async {
    final db = await database;
    final data = income.toDb();
    return await db.update(
      'income',
      {
        ...data,
        'updated_at': DateTime.now().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [data['id']],
    );
  }

  Future<int> deleteIncome(int id) async {
    final db = await database;
    return await db.update(
      'income',
      {'is_deleted': 1, 'updated_at': DateTime.now().toIso8601String()},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> restoreIncome(int id) async {
    final db = await database;
    return await db.update(
      'income',
      {'is_deleted': 0, 'updated_at': DateTime.now().toIso8601String()},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<IncomeModel>> readAllDeletedIncomes() async {
    final db = await database;
    const orderBy = 'date DESC';
    final result = await db.query('income', where: 'is_deleted = 1', orderBy: orderBy);
    return result.map((json) => IncomeModel.fromDb(json)).toList();
  }
  Future<int> deleteMultipleIncomes(List<int> ids) async {
    final db = await database;
    int deletedCount = 0;
    
    for (int id in ids) {
      final result = await db.update(
        'income',
        {'is_deleted': 1, 'updated_at': DateTime.now().toIso8601String()},
        where: 'id = ?',
        whereArgs: [id],
      );
      if (result > 0) {
        deletedCount++;
      }
    }
    return deletedCount;
  }
}