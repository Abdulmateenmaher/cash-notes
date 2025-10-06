import 'package:dartz/dartz.dart';
import 'package:cash_notes/core/error/failures.dart';
import 'package:cash_notes/core/usecases/usecase.dart';
import 'package:cash_notes/features/income/domain/repositories/income_repository.dart';

import '../entities/income_entity.dart';

class GetIncomesParams {
  final int? accountId;
  
  GetIncomesParams({this.accountId});
}

class GetAllIncomes implements UseCase<List<IncomeEntity>, GetIncomesParams> {
  final IncomeRepository repository;

  GetAllIncomes(this.repository);

  @override
  Future<Either<Failure, List<IncomeEntity>>> call(GetIncomesParams params) async {
    if (params.accountId != null) {
      return await repository.getIncomesByAccountId(params.accountId!);
    } else {
      return await repository.getAllIncomes();
    }
  }
}
