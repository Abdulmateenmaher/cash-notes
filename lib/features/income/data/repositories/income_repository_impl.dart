import 'package:dartz/dartz.dart';
import 'package:cash_notes/core/error/failures.dart';
import 'package:cash_notes/features/income/data/models/income_model.dart';
import 'package:cash_notes/features/income/domain/entities/income_entity.dart';
import 'package:cash_notes/features/income/domain/repositories/income_repository.dart';
import 'package:cash_notes/core/database/database_helper.dart';

class IncomeRepositoryImpl implements IncomeRepository {
  final DatabaseHelper databaseHelper;

  IncomeRepositoryImpl({required this.databaseHelper});

  @override
  Future<Either<Failure, int>> addIncome(IncomeEntity income) async {
    try {
      final incomeModel = IncomeModel(
        title: income.title,
        amount: income.amount,
        date: income.date,
        category: income.category,
        accountId: income.accountId,
      );
      final created = await databaseHelper.createIncome(incomeModel);
      return Right(created.id!);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<IncomeEntity>>> getAllIncomes() async {
    try {
      final incomes = await databaseHelper.readAllIncomes();
      return Right(incomes.map((model) => model as IncomeEntity).toList());
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, int>> updateIncome(IncomeEntity income) async {
    try {
      final incomeModel = IncomeModel(
        id: income.id,
        title: income.title,
        amount: income.amount,
        date: income.date,
        category: income.category,
        accountId: income.accountId,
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
}
