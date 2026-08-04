
import 'package:cash_notes/core/database/accounts_database_helper.dart';
import 'package:cash_notes/features/accounts/domain/entities/account_entity.dart';
import 'package:cash_notes/features/accounts/data/models/account_model.dart';

class AccountRepositoryImpl {
  final AccountsDatabaseHelper databaseHelper;

  AccountRepositoryImpl({required this.databaseHelper});

  Future<List<AccountEntity>> getAllAccounts() async {
    final db = await databaseHelper.database;
    final maps = await db.query('accounts');
    return List.generate(maps.length, (i) => AccountModel.fromMap(maps[i]));
  }

  Future<void> insertAccount(AccountEntity account) async {
    final db = await databaseHelper.database;
    await db.insert(
        'accounts',
        AccountModel(
          name: account.name,
          type: account.type,
          balance: account.balance,
          currency: account.currency,
          startDate: account.startDate,
          endDate: account.endDate,
        ).toMap());
  }

  Future<void> updateAccount(AccountEntity account) async {
    final db = await databaseHelper.database;
    await db.update(
      'accounts',
      AccountModel(
        id: account.id,
        name: account.name,
        type: account.type,
        balance: account.balance,
        currency: account.currency,
        startDate: account.startDate,
        endDate: account.endDate,
      ).toMap(),
      where: 'id = ?',
      whereArgs: [account.id],
    );
  }

  Future<void> deleteAccount(int id) async {
    final db = await databaseHelper.database;
    await db.delete('accounts', where: 'id = ?', whereArgs: [id]);
  }
}
