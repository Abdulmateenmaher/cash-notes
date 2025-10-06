import 'base_database_helper.dart';
import 'accounts_database_helper.dart';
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
  late final SettingsDatabaseHelper settingsDatabaseHelper;

  Future<void> initialize() async {
    baseDatabaseHelper = BaseDatabaseHelper.instance;
    // Access the database to trigger initialization and catch any errors
    try {
      await baseDatabaseHelper.database;
    } catch (e) {
      print('Database initialization error during initialize: $e');
      // Close and delete the problematic database
      await close();
      await deleteDatabase();
      // Re-initialize the base helper to get a fresh instance
      baseDatabaseHelper = BaseDatabaseHelper.instance;
      // Try to access the database again
      await baseDatabaseHelper.database;
    }
    
    accountsDatabaseHelper = AccountsDatabaseHelper.getInstance();
    expensesDatabaseHelper = ExpensesDatabaseHelper.getInstance();
    incomeDatabaseHelper = IncomeDatabaseHelper.getInstance();
    categoriesDatabaseHelper = CategoriesDatabaseHelper.getInstance();
    settingsDatabaseHelper = SettingsDatabaseHelper.getInstance();
  }

  Future<void> close() async {
    await baseDatabaseHelper.close();
  }

  Future<void> deleteDatabase() async {
    await baseDatabaseHelper.clearDatabase();
  }
}