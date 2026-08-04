import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/account_type_entity.dart';
import '../../domain/repositories/account_type_repository.dart';
import '../models/account_type_model.dart';
import '../datasources/account_type_local_data_source_impl.dart';

class AccountTypeRepositoryImpl implements AccountTypeRepository {
  final AccountTypeLocalDataSourceImpl localDataSource;

  AccountTypeRepositoryImpl({required this.localDataSource});

  @override
  Future<Either<Failure, List<AccountTypeEntity>>> getAllAccountTypes() async {
    try {
      final result = await localDataSource.getAllAccountTypes();
      return Right(result.map((model) => model as AccountTypeEntity).toList());
    } catch (e) {
      return const Left(DatabaseFailure());
    }
  }

  @override
  Future<Either<Failure, AccountTypeEntity>> getAccountTypeById(int id) async {
    try {
      final result = await localDataSource.getAccountTypeById(id);
      if (result != null) {
        return Right(result as AccountTypeEntity);
      } else {
        return const Left(DatabaseFailure('Account type not found'));
      }
    } catch (e) {
      return const Left(DatabaseFailure());
    }
  }

  @override
  Future<Either<Failure, int>> createAccountType(AccountTypeEntity accountType) async {
    try {
      final model = AccountTypeModel.fromEntity(accountType);
      final id = await localDataSource.createAccountType(model);
      return Right(id);
    } catch (e) {
      return const Left(DatabaseFailure());
    }
  }

  @override
  Future<Either<Failure, void>> updateAccountType(AccountTypeEntity accountType) async {
    try {
      final model = AccountTypeModel.fromEntity(accountType);
      await localDataSource.updateAccountType(model);
      return const Right(null);
    } catch (e) {
      return const Left(DatabaseFailure());
    }
  }

  @override
  Future<Either<Failure, void>> deleteAccountType(int id) async {
    try {
      await localDataSource.deleteAccountType(id);
      return const Right(null);
    } catch (e) {
      return const Left(DatabaseFailure());
    }
  }

  @override
  Future<Either<Failure, List<AccountTypeEntity>>> getDefaultAccountTypes() async {
    try {
      final result = await localDataSource.getDefaultAccountTypes();
      return Right(result.map((model) => model as AccountTypeEntity).toList());
    } catch (e) {
      return const Left(DatabaseFailure());
    }
  }
}