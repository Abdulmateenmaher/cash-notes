import 'package:cash_notes/features/expenses/domain/repositories/expense_repository.dart';

class DeleteExpense {
  final ExpenseRepository repository;

  DeleteExpense(this.repository);

  Future<int> call(int id) async {
    return await repository.deleteExpense(id);
  }
}
