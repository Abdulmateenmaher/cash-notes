import 'package:cash_notes/features/expenses/domain/entities/expense.dart';

abstract class ExpenseRepository {
  Future<int> deleteExpense(int id);
  Future<void> addExpense(Expense expense);
  Future<List<Expense>> getExpenses();
  Future<void> updateExpense(Expense expense);
  Future<int> restoreExpense(int id);
  Future<List<Expense>> getDeletedExpenses();
  Future<Expense?> getExpenseById(int id);
}
