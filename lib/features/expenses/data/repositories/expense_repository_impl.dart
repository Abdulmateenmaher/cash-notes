import 'package:cash_notes/core/database/database_helper.dart';
import 'package:cash_notes/features/expenses/data/models/expense_model.dart';
import 'package:cash_notes/features/expenses/domain/entities/expense.dart';
import 'package:cash_notes/features/expenses/domain/repositories/expense_repository.dart';

class ExpenseRepositoryImpl implements ExpenseRepository {
  final DatabaseHelper databaseHelper;

  ExpenseRepositoryImpl({required this.databaseHelper});

  @override
  Future<void> addExpense(Expense expense) async {
    final expenseModel = ExpenseModel(
      title: expense.title,
      amount: expense.amount,
      date: expense.date,
      category: expense.category,
      accountId: expense.accountId,
    );
    await databaseHelper.createExpense(expenseModel);
  }

  @override
  Future<void> deleteExpense(int id) async {
    await databaseHelper.deleteExpense(id);
  }

  @override
  Future<Expense?> getExpenseById(int id) async {
    final expenseModel = await databaseHelper.readExpense(id);
    return expenseModel;
  }

  @override
  Future<List<Expense>> getExpenses() async {
    final expenseModels = await databaseHelper.readAllExpenses();
    return expenseModels.map((model) => model as Expense).toList();
  }

  @override
  Future<void> updateExpense(Expense expense) async {
    final expenseModel = ExpenseModel(
      id: expense.id,
      title: expense.title,
      amount: expense.amount,
      date: expense.date,
      category: expense.category,
      accountId: expense.accountId,
    );
    await databaseHelper.updateExpense(expenseModel);
  }
}
