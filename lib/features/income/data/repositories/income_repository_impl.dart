import 'package:dartz/dartz.dart';
import 'package:cash_notes/core/error/failures.dart';
import 'package:cash_notes/features/income/data/models/income_model.dart';
import 'package:cash_notes/features/income/domain/entities/income_entity.dart';
import 'package:cash_notes/features/income/domain/repositories/income_repository.dart';
import 'package:cash_notes/core/database/income_database_helper.dart';

class IncomeRepositoryImpl implements IncomeRepository {
  final IncomeDatabaseHelper databaseHelper;

  IncomeRepositoryImpl({required this.databaseHelper});

  @override
  Future<Either<Failure, int>> addIncome(IncomeEntity income) async {
    try {
      // Convert IncomeEntity to IncomeModel if needed
      final incomeModel = income is IncomeModel 
          ? income 
          : IncomeModel(
              id: income.id,
              title: income.title,
              amount: income.amount,
              date: income.date,
              category: income.category,
              accountId: income.accountId!,
            );
      final createdId = await databaseHelper.createIncome(incomeModel);
      return Right(createdId);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<IncomeEntity>>> getAllIncomes() async {
    try {
      final incomes = await databaseHelper.readAllIncomes();
      return Right(incomes);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<IncomeEntity>>> getIncomesByAccountId(
      int accountId) async {
    try {
      final incomes = await databaseHelper.readIncomesByAccountId(accountId);
      return Right(incomes);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, int>> updateIncome(IncomeEntity income) async {
    try {
      // Convert IncomeEntity to IncomeModel if needed
      final incomeModel = income is IncomeModel 
          ? income 
          : IncomeModel(
              id: income.id,
              title: income.title,
              amount: income.amount,
              date: income.date,
              category: income.category,
              accountId: income.accountId!,
            );
      final updated = await databaseHelper.updateIncome(incomeModel);
      return Right(updated);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, int>> deleteIncome(int id) async {
    try {
      final deleted = await databaseHelper.deleteIncome(id);
      return Right(deleted);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, IncomeEntity?>> getIncomeById(int id) async {
    try {
      final income = await databaseHelper.readIncome(id);
      return Right(income);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, int>> deleteMultipleIncomes(List<int> ids) async {
    try {
      final deletedCount = await databaseHelper.deleteMultipleIncomes(ids);
      return Right(deletedCount);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }
}
