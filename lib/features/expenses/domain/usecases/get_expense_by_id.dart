import 'package:cash_notes/features/expenses/domain/entities/expense.dart';
import 'package:cash_notes/features/expenses/domain/repositories/expense_repository.dart';

class GetExpenseById {
  final ExpenseRepository repository;

  GetExpenseById(this.repository);

  Future<Expense?> call(int id) async {
    return await repository.getExpenseById(id);
  }
}
