import 'package:dartz/dartz.dart';
import 'package:cash_notes/core/error/failures.dart';
import 'package:cash_notes/core/usecases/usecase.dart';
import 'package:cash_notes/features/income/domain/repositories/income_repository.dart';

import '../entities/income_entity.dart';

class GetAllIncomes implements UseCase<List<IncomeEntity>, NoParams> {
  final IncomeRepository repository;

  GetAllIncomes(this.repository);

  @override
  Future<Either<Failure, List<IncomeEntity>>> call(NoParams params) async {
    return await repository.getAllIncomes();
  }
}
