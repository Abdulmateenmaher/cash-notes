import 'package:sqflite/sqflite.dart';
import 'base_database_helper.dart';

class SettingsDatabaseHelper {
  static SettingsDatabaseHelper? _instance;
  static Database? _database;

  static SettingsDatabaseHelper getInstance() {
    _instance ??= SettingsDatabaseHelper._init();
    return _instance!;
  }

  SettingsDatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await BaseDatabaseHelper.instance.database;
    return _database!;
  }

  Future<void> setSetting(String key, String value) async {
    final db = await database;
    await db.insert(
      'settings',
      {
        'key': key,
        'value': value,
        'updated_at': DateTime.now().toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<String?> getSetting(String key) async {
    final db = await database;
    final result = await db.query(
      'settings',
      where: 'key = ?',
      whereArgs: [key],
    );
    return result.isNotEmpty ? result.first['value'] as String : null;
  }

  // Add these methods for backup settings
  Future<void> setAutoBackup(bool enabled) async {
    await setSetting('auto_backup', enabled.toString());
  }

  Future<bool> getAutoBackup() async {
    final value = await getSetting('auto_backup');
    return value == 'true';
  }

  Future<void> setBackupFrequency(String frequency) async {
    await setSetting('backup_frequency', frequency);
  }

  Future<String> getBackupFrequency() async {
    return await getSetting('backup_frequency') ?? 'weekly';
  }

  Future<void> setDataSync(bool enabled) async {
    await setSetting('data_sync', enabled.toString());
  }

  Future<bool> getDataSync() async {
    final value = await getSetting('data_sync');
    return value == 'true';
  }

  // Security settings
  Future<void> setSecuritySetting(String option, bool enabled) async {
    await setSetting('security_$option', enabled.toString());
  }

  Future<bool> getSecuritySetting(String option) async {
    final value = await getSetting('security_$option');
    return value == 'true';
  }
}

