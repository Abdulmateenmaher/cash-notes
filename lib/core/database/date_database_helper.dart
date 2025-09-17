import 'package:sqflite/sqflite.dart';
import '../constants/calendars.dart';
import '../enums/calendar_type.dart';
import '../utils/date_converter.dart';

/// Example helper class showing how to handle dates in database operations
class DateDatabaseHelper {
  
  /// Insert expense with proper date handling
  static Future<int> insertExpense({
    required Database db,
    required String title,
    required double amount,
    required String category,
    required int accountId,
    required DateTime userSelectedDate, // Already UTC from date picker
  }) async {
    try {
      return await db.insert('expenses', {
        'title': title,
        'amount': amount,
        'category': category,
        'account_id': accountId,
        'date': userSelectedDate.toIso8601String(), // Store as ISO8601 UTC string
        'created_at': DateTime.now().toUtc().toIso8601String(),
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      });
    } catch (e) {
      throw Exception('Failed to insert expense: $e');
    }
  }

  /// Read expenses with date conversion
  static Future<List<Map<String, dynamic>>> getExpenses({
    required Database db,
    CalendarType? displayCalendarType,
  }) async {
    try {
      final List<Map<String, dynamic>> results = await db.query('expenses');
      
      // Convert stored UTC dates for display if needed
      return results.map((row) {
        final Map<String, dynamic> expense = Map.from(row);
        
        // Parse stored ISO8601 date string back to DateTime
        if (expense['date'] is String) {
          expense['date'] = DateTime.parse(expense['date'] as String);
        }
        
        // Add formatted date for display if calendar type provided
        if (displayCalendarType != null && expense['date'] is DateTime) {
          expense['formatted_date'] = DateConverter.formatDate(
            expense['date'] as DateTime,
            displayCalendarType,
          );
        }
        
        return expense;
      }).toList();
    } catch (e) {
      throw Exception('Failed to read expenses: $e');
    }
  }

  /// Get expenses within date range
  static Future<List<Map<String, dynamic>>> getExpensesByDateRange({
    required Database db,
    required DateTime startDate,
    required DateTime endDate,
    CalendarType? displayCalendarType,
  }) async {
    try {
      // Convert date range to UTC for database query
      final utcStartDate = startDate.toUtc().toIso8601String();
      final utcEndDate = endDate.toUtc().toIso8601String();
      
      final List<Map<String, dynamic>> results = await db.query(
        'expenses',
        where: 'date >= ? AND date <= ?',
        whereArgs: [utcStartDate, utcEndDate],
        orderBy: 'date DESC',
      );
      
      // Convert stored UTC dates for display
      return results.map((row) {
        final Map<String, dynamic> expense = Map.from(row);
        
        // Parse stored ISO8601 date string back to DateTime
        if (expense['date'] is String) {
          expense['date'] = DateTime.parse(expense['date'] as String);
        }
        
        // Add formatted date for display if calendar type provided
        if (displayCalendarType != null && expense['date'] is DateTime) {
          expense['formatted_date'] = DateConverter.formatDate(
            expense['date'] as DateTime,
            displayCalendarType,
          );
        }
        
        return expense;
      }).toList();
    } catch (e) {
      throw Exception('Failed to read expenses by date range: $e');
    }
  }

  /// Update expense with date handling
  static Future<int> updateExpense({
    required Database db,
    required int id,
    required String title,
    required double amount,
    required String category,
    required int accountId,
    required DateTime userSelectedDate,
  }) async {
    try {
      // Convert user-selected date to UTC DateTime for storage
      final utcDate = userSelectedDate.toUtc();
      
      return await db.update(
        'expenses',
        {
          'title': title,
          'amount': amount,
          'category': category,
          'account_id': accountId,
          'date': utcDate.toIso8601String(),
          'updated_at': DateTime.now().toUtc().toIso8601String(),
        },
        where: 'id = ?',
        whereArgs: [id],
      );
    } catch (e) {
      throw Exception('Failed to update expense: $e');
    }
  }

  /// Example of parsing user input date and storing it
  static Future<int> insertExpenseFromUserInput({
    required Database db,
    required String title,
    required double amount,
    required String category,
    required int accountId,
    required String userDateInput, // e.g., "1402/12/15" for Shamsi
    required CalendarType userCalendarType,
  }) async {
    try {
      // Parse user input date to UTC DateTime for storage
      final systemDate = DateConverter.parseToSystemDate(userDateInput, userCalendarType);
      
      return await insertExpense(
        db: db,
        title: title,
        amount: amount,
        category: category,
        accountId: accountId,
        userSelectedDate: systemDate,
      );
    } catch (e) {
      throw Exception('Failed to insert expense from user input: $e');
    }
  }
}