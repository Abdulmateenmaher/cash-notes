import 'package:dartz/dartz.dart';
import 'package:cash_notes/core/error/failures.dart';
import 'package:cash_notes/core/usecases/usecase.dart';
import 'package:cash_notes/features/income/domain/repositories/income_repository.dart';

import '../entities/income_entity.dart';

class UpdateIncome implements UseCase<int, ObjectParams<IncomeEntity>> {
  final IncomeRepository repository;

  UpdateIncome(this.repository);

  @override
  Future<Either<Failure, int>> call(ObjectParams<IncomeEntity> params) async {
    return await repository.updateIncome(params.object);
  }
}
