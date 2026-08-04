import 'base_database_helper.dart';
import 'accounts_database_helper.dart';
import 'contacts_database_helper.dart';
import 'expenses_database_helper.dart';
import 'income_database_helper.dart';
import 'categories_database_helper.dart';
import 'settings_database_helper.dart';

class DatabaseManager {
  static final DatabaseManager _instance = DatabaseManager._internal();
  factory DatabaseManager() => _instance;
  DatabaseManager._internal();

  late final BaseDatabaseHelper baseDatabaseHelper;
  late final AccountsDatabaseHelper accountsDatabaseHelper;
  late final ExpensesDatabaseHelper expensesDatabaseHelper;
  late final IncomeDatabaseHelper incomeDatabaseHelper;
  late final CategoriesDatabaseHelper categoriesDatabaseHelper;
  late final ContactsDatabaseHelper contactsDatabaseHelper;
  late final SettingsDatabaseHelper settingsDatabaseHelper;

  Future<void> initialize() async {
    baseDatabaseHelper = BaseDatabaseHelper.instance;
    try {
      await baseDatabaseHelper.database;
    } catch (e) {
      print('Database initialization error during initialize: $e');
      await close();
      await deleteDatabase();
      baseDatabaseHelper = BaseDatabaseHelper.instance;
      await baseDatabaseHelper.database;
    }

    accountsDatabaseHelper = AccountsDatabaseHelper.getInstance();
    expensesDatabaseHelper = ExpensesDatabaseHelper.getInstance();
    incomeDatabaseHelper = IncomeDatabaseHelper.getInstance();
    categoriesDatabaseHelper = CategoriesDatabaseHelper.getInstance();
    contactsDatabaseHelper = ContactsDatabaseHelper.getInstance();
    settingsDatabaseHelper = SettingsDatabaseHelper.getInstance();
  }

  Future<void> close() async {
    await baseDatabaseHelper.close();
  }

  Future<void> deleteDatabase() async {
    await baseDatabaseHelper.clearDatabase();
  }
}