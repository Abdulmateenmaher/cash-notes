import 'package:cash_notes/features/expenses/domain/entities/expense.dart';
import 'package:cash_notes/features/expenses/domain/repositories/expense_repository.dart';

class GetExpenses {
  final ExpenseRepository repository;

  GetExpenses(this.repository);

  Future<List<Expense>> call() async {
    return await repository.getExpenses();
  }
}
