import 'package:cash_notes/core/database/database_manager.dart';
import '../models/account_type_model.dart';
import 'account_type_local_data_source.dart';

class AccountTypeLocalDataSourceImpl implements AccountTypeLocalDataSource {
  final DatabaseManager databaseManager;

  AccountTypeLocalDataSourceImpl({required this.databaseManager});

  @override
  Future<List<AccountTypeModel>> getAllAccountTypes() async {
    final db = await databaseManager.baseDatabaseHelper.database;
    final maps = await db.query('account_types', orderBy: 'name ASC');
    return List.generate(maps.length, (i) => AccountTypeModel.fromMap(maps[i]));
  }

  @override
  Future<AccountTypeModel?> getAccountTypeById(int id) async {
    final db = await databaseManager.baseDatabaseHelper.database;
    final maps = await db.query(
      'account_types',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) {
      return AccountTypeModel.fromMap(maps.first);
    }
    return null;
  }

  @override
  Future<int> createAccountType(AccountTypeModel accountType) async {
    final db = await databaseManager.baseDatabaseHelper.database;
    return await db.insert('account_types', accountType.toMap());
  }

  @override
  Future<void> updateAccountType(AccountTypeModel accountType) async {
    final db = await databaseManager.baseDatabaseHelper.database;
    await db.update(
      'account_types',
      accountType.toMap(),
      where: 'id = ?',
      whereArgs: [accountType.id],
    );
  }

  @override
  Future<void> deleteAccountType(int id) async {
    final db = await databaseManager.baseDatabaseHelper.database;
    await db.delete(
      'account_types',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  @override
  Future<List<AccountTypeModel>> getDefaultAccountTypes() async {
    final db = await databaseManager.baseDatabaseHelper.database;
    final maps = await db.query(
      'account_types',
      where: 'is_default = ?',
      whereArgs: [1],
      orderBy: 'name ASC',
    );
    return List.generate(maps.length, (i) => AccountTypeModel.fromMap(maps[i]));
  }
}