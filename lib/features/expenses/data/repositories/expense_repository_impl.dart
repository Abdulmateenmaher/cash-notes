import 'package:cash_notes/core/database/expenses_database_helper.dart';
import 'package:cash_notes/features/expenses/data/models/expense_model.dart';
import 'package:cash_notes/features/expenses/domain/entities/expense.dart';
import 'package:cash_notes/features/expenses/domain/repositories/expense_repository.dart';

class ExpenseRepositoryImpl implements ExpenseRepository {
  final ExpensesDatabaseHelper databaseHelper;

  ExpenseRepositoryImpl({required this.databaseHelper});

  @override
  Future<void> addExpense(Expense expense) async {
    await databaseHelper.createExpense(expense);
  }

  @override
  Future<int> deleteExpense(int id) async {
    return await databaseHelper.deleteExpense(id);
  }

  @override
  Future<Expense?> getExpenseById(int id) async {
    return await databaseHelper.readExpense(id);
  }

  @override
  Future<List<Expense>> getExpenses() async {
    return await databaseHelper.readAllExpenses();
  }

  @override
  Future<int> restoreExpense(int id) async {
    return await databaseHelper.restoreExpense(id);
  }

  @override
  Future<List<Expense>> getDeletedExpenses() async {
    return await databaseHelper.readAllDeletedExpenses();
  }

  @override
  Future<void> updateExpense(Expense expense) async {
    await databaseHelper.updateExpense(expense);
  }
}
