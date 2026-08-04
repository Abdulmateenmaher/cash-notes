import 'package:sqflite/sqflite.dart';
import '../database/base_database_helper.dart';
import '../../features/expenses/domain/entities/expense.dart';
import '../models/export_filter_criteria.dart';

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

  /// Advanced filtering based on ExportFilterCriteria
  Future<List<Expense>> readExpensesWithFilter(ExportFilterCriteria criteria) async {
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
    print('Expense filter query: WHERE $whereClause with args: $whereArgs');
    
    final result = await db.query(
      'expenses',
      where: whereClause,
      whereArgs: whereArgs,
      orderBy: orderBy,
    );
    
    print('Query returned ${result.length} expenses');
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

  /// Get unique categories from expenses
  Future<List<String>> getCategories() async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT DISTINCT category FROM expenses WHERE is_deleted = 0 ORDER BY category'
    );
    return result.map((row) => row['category'] as String).toList();
  }

  /// Get expense statistics based on criteria
  Future<ExpenseStatistics> getExpenseStatistics(ExportFilterCriteria criteria) async {
    final expenses = await readExpensesWithFilter(criteria);
    
    final totalAmount = expenses.fold(0.0, (sum, expense) => sum + expense.amount);
    final categoryTotals = <String, double>{};
    final monthlyTotals = <int, double>{};
    final accountTotals = <int, double>{};
    
    for (final expense in expenses) {
      // Category totals
      categoryTotals[expense.category] = 
          (categoryTotals[expense.category] ?? 0) + expense.amount;
      
      // Monthly totals
      final month = expense.date.month;
      monthlyTotals[month] = (monthlyTotals[month] ?? 0) + expense.amount;
      
      // Account totals
      final accountId = expense.accountId ?? 1;
      accountTotals[accountId] = (accountTotals[accountId] ?? 0) + expense.amount;
    }
    
    return ExpenseStatistics(
      totalAmount: totalAmount,
      transactionCount: expenses.length,
      categoryTotals: categoryTotals,
      monthlyTotals: monthlyTotals,
      accountTotals: accountTotals,
      averageAmount: expenses.isNotEmpty ? totalAmount / expenses.length : 0.0,
      largestExpense: expenses.isNotEmpty ? 
          expenses.reduce((a, b) => a.amount > b.amount ? a : b) : null,
      smallestExpense: expenses.isNotEmpty ? 
          expenses.reduce((a, b) => a.amount < b.amount ? a : b) : null,
    );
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

/// Statistics class for expense analysis
class ExpenseStatistics {
  final double totalAmount;
  final int transactionCount;
  final Map<String, double> categoryTotals;
  final Map<int, double> monthlyTotals;
  final Map<int, double> accountTotals;
  final double averageAmount;
  final Expense? largestExpense;
  final Expense? smallestExpense;

  const ExpenseStatistics({
    required this.totalAmount,
    required this.transactionCount,
    required this.categoryTotals,
    required this.monthlyTotals,
    required this.accountTotals,
    required this.averageAmount,
    this.largestExpense,
    this.smallestExpense,
  });

  Map<String, dynamic> toJson() {
    return {
      'totalAmount': totalAmount,
      'transactionCount': transactionCount,
      'categoryTotals': categoryTotals,
      'monthlyTotals': monthlyTotals,
      'accountTotals': accountTotals,
      'averageAmount': averageAmount,
      'largestExpense': largestExpense?.toString(),
      'smallestExpense': smallestExpense?.toString(),
    };
  }
}