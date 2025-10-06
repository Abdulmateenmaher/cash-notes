import 'package:cash_notes/core/error/failures.dart';
import 'package:cash_notes/features/income/domain/entities/income_entity.dart';
import 'package:dartz/dartz.dart'; // Assuming IncomeEntity exists

abstract class IncomeRepository {
  Future<Either<Failure, int>> addIncome(IncomeEntity income);
  Future<Either<Failure, IncomeEntity?>> getIncomeById(int id);
  Future<Either<Failure, List<IncomeEntity>>> getAllIncomes();
  Future<Either<Failure, List<IncomeEntity>>> getIncomesByAccountId(int accountId);
  Future<Either<Failure, int>> updateIncome(IncomeEntity income);
  Future<Either<Failure, int>> deleteIncome(int id);
  Future<Either<Failure, int>> deleteMultipleIncomes(List<int> ids);
}
