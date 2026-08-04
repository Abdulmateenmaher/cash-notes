import 'package:sqflite/sqflite.dart';
import 'base_database_helper.dart';
import '../../features/income/data/models/income_model.dart';
import '../models/export_filter_criteria.dart';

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

  /// Read incomes by date range
  Future<List<IncomeModel>> readIncomesByDateRange(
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
      'income',
      where: where,
      whereArgs: whereArgs,
      orderBy: orderBy,
    );
    
    return result.map((json) => IncomeModel.fromDb(json)).toList();
  }

  /// Advanced filtering based on ExportFilterCriteria
  Future<List<IncomeModel>> readIncomesWithFilter(ExportFilterCriteria criteria) async {
    final db = await database;
    
    // Build WHERE clause based on criteria
    final whereConditions = <String>[];
    final whereArgs = <dynamic>[];
    
    // Always include the deleted filter condition
    whereConditions.add(criteria.includeDeleted ? 'is_deleted IN (0, 1)' : 'is_deleted = 0');
    
    // Account filter
    if (criteria.accountIds != null && criteria.accountIds!.isNotEmpty) {
      final placeholders = criteria.accountIds!.map((_) => '?').join(',');
      whereConditions.add('account_id IN ($placeholders)');
      whereArgs.addAll(criteria.accountIds!);
    }
    
    // Category filter
    if (criteria.categories != null && criteria.categories!.isNotEmpty) {
      final placeholders = criteria.categories!.map((_) => '?').join(',');
      whereConditions.add('category IN ($placeholders)');
      whereArgs.addAll(criteria.categories!);
    }
    
    // Date range filter
    if (criteria.dateRange != null) {
      whereConditions.add('date >= ? AND date <= ?');
      whereArgs.addAll([
        criteria.dateRange!.start.toIso8601String(),
        criteria.dateRange!.end.toIso8601String(),
      ]);
    }
    
    // Amount range filter
    if (criteria.minAmount != null) {
      whereConditions.add('amount >= ?');
      whereArgs.add(criteria.minAmount!);
    }
    
    if (criteria.maxAmount != null) {
      whereConditions.add('amount <= ?');
      whereArgs.add(criteria.maxAmount!);
    }
    
    // Build ORDER BY clause
    String orderBy;
    switch (criteria.sortField) {
      case SortField.date:
        orderBy = 'date ${criteria.sortOrder == SortOrder.ascending ? 'ASC' : 'DESC'}';
        break;
      case SortField.amount:
        orderBy = 'amount ${criteria.sortOrder == SortOrder.ascending ? 'ASC' : 'DESC'}';
        break;
      case SortField.category:
        orderBy = 'category ${criteria.sortOrder == SortOrder.ascending ? 'ASC' : 'DESC'}';
        break;
      case SortField.account:
        orderBy = 'account_id ${criteria.sortOrder == SortOrder.ascending ? 'ASC' : 'DESC'}';
        break;
      case SortField.title:
        orderBy = 'title ${criteria.sortOrder == SortOrder.ascending ? 'ASC' : 'DESC'}';
        break;
      default:
        orderBy = 'date DESC';
    }
    
    final whereClause = whereConditions.join(' AND ');
    print('Income filter query: WHERE $whereClause with args: $whereArgs');
    
    final result = await db.query(
      'income',
      where: whereClause,
      whereArgs: whereArgs,
      orderBy: orderBy,
    );
    
    print('Query returned ${result.length} incomes');
    return result.map((json) => IncomeModel.fromDb(json)).toList();
  }

  /// Get unique categories from income
  Future<List<String>> getCategories() async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT DISTINCT category FROM income WHERE is_deleted = 0 ORDER BY category'
    );
    return result.map((row) => row['category'] as String).toList();
  }

  /// Get income statistics based on criteria
  Future<IncomeStatistics> getIncomeStatistics(ExportFilterCriteria criteria) async {
    final incomes = await readIncomesWithFilter(criteria);
    
    final totalAmount = incomes.fold(0.0, (sum, income) => sum + income.amount);
    final categoryTotals = <String, double>{};
    final monthlyTotals = <int, double>{};
    final accountTotals = <int, double>{};
    
    for (final income in incomes) {
      // Category totals
      categoryTotals[income.category] = 
          (categoryTotals[income.category] ?? 0) + income.amount;
      
      // Monthly totals
      final month = income.date.month;
      monthlyTotals[month] = (monthlyTotals[month] ?? 0) + income.amount;
      
      // Account totals
      final accountId = income.accountId;
      accountTotals[accountId] = (accountTotals[accountId] ?? 0) + income.amount;
    }
    
    return IncomeStatistics(
      totalAmount: totalAmount,
      transactionCount: incomes.length,
      categoryTotals: categoryTotals,
      monthlyTotals: monthlyTotals,
      accountTotals: accountTotals,
      averageAmount: incomes.isNotEmpty ? totalAmount / incomes.length : 0.0,
      largestIncome: incomes.isNotEmpty ? 
          incomes.reduce((a, b) => a.amount > b.amount ? a : b) : null,
      smallestIncome: incomes.isNotEmpty ? 
          incomes.reduce((a, b) => a.amount < b.amount ? a : b) : null,
    );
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

/// Statistics class for income analysis
class IncomeStatistics {
  final double totalAmount;
  final int transactionCount;
  final Map<String, double> categoryTotals;
  final Map<int, double> monthlyTotals;
  final Map<int, double> accountTotals;
  final double averageAmount;
  final IncomeModel? largestIncome;
  final IncomeModel? smallestIncome;

  const IncomeStatistics({
    required this.totalAmount,
    required this.transactionCount,
    required this.categoryTotals,
    required this.monthlyTotals,
    required this.accountTotals,
    required this.averageAmount,
    this.largestIncome,
    this.smallestIncome,
  });

  Map<String, dynamic> toJson() {
    return {
      'totalAmount': totalAmount,
      'transactionCount': transactionCount,
      'categoryTotals': categoryTotals,
      'monthlyTotals': monthlyTotals,
      'accountTotals': accountTotals,
      'averageAmount': averageAmount,
      'largestIncome': largestIncome?.toString(),
      'smallestIncome': smallestIncome?.toString(),
    };
  }
}