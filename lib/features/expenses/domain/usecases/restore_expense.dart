import 'package:cash_notes/features/expenses/domain/repositories/expense_repository.dart';

class RestoreExpense {
  final ExpenseRepository repository;

  RestoreExpense(this.repository);

  Future<int> call(int id) async {
    return await repository.restoreExpense(id);
  }
}