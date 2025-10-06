import 'package:dartz/dartz.dart';
import 'package:cash_notes/core/error/failures.dart';
import 'package:cash_notes/core/usecases/usecase.dart';
import 'package:cash_notes/features/income/domain/repositories/income_repository.dart';

class DeleteMultipleIncomes implements UseCase<int, List<int>> {
  final IncomeRepository repository;

  DeleteMultipleIncomes(this.repository);

  @override
  Future<Either<Failure, int>> call(List<int> incomeIds) async {
    return await repository.deleteMultipleIncomes(incomeIds);
  }
}