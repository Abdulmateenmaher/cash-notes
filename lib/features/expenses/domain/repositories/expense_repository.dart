import 'package:cash_notes/features/expenses/domain/entities/expense.dart';

abstract class ExpenseRepository {
  Future<void> addExpense(Expense expense);
  Future<void> deleteExpense(int id);
  Future<void> updateExpense(Expense expense);
  Future<List<Expense>> getExpenses();
  Future<Expense?> getExpenseById(int id);
}
