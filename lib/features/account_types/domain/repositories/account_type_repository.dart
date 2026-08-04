import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/account_type_entity.dart';

abstract class AccountTypeRepository {
  Future<Either<Failure, List<AccountTypeEntity>>> getAllAccountTypes();
  Future<Either<Failure, AccountTypeEntity>> getAccountTypeById(int id);
  Future<Either<Failure, int>> createAccountType(AccountTypeEntity accountType);
  Future<Either<Failure, void>> updateAccountType(AccountTypeEntity accountType);
  Future<Either<Failure, void>> deleteAccountType(int id);
  Future<Either<Failure, List<AccountTypeEntity>>> getDefaultAccountTypes();
}