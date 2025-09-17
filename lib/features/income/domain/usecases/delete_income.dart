import 'package:cash_notes/core/error/failures.dart';
import 'package:cash_notes/core/usecases/usecase.dart';
import 'package:cash_notes/features/income/domain/repositories/income_repository.dart';
import 'package:dartz/dartz.dart';

class DeleteIncome implements UseCase<int, Params> {
  final IncomeRepository repository;

  DeleteIncome(this.repository);

  @override
  Future<Either<Failure, int>> call(Params params) async {
    return await repository.deleteIncome(params.id);
  }
}
