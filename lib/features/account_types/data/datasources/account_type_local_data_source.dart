import '../models/account_type_model.dart';

abstract class AccountTypeLocalDataSource {
  Future<List<AccountTypeModel>> getAllAccountTypes();
  Future<AccountTypeModel?> getAccountTypeById(int id);
  Future<int> createAccountType(AccountTypeModel accountType);
  Future<void> updateAccountType(AccountTypeModel accountType);
  Future<void> deleteAccountType(int id);
  Future<List<AccountTypeModel>> getDefaultAccountTypes();
}