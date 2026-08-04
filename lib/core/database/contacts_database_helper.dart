import 'package:sqflite/sqflite.dart';
import 'base_database_helper.dart';

class ContactsDatabaseHelper {
  static ContactsDatabaseHelper? _instance;
  static Database? _database;

  static ContactsDatabaseHelper getInstance() {
    _instance ??= ContactsDatabaseHelper._init();
    return _instance!;
  }

  ContactsDatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await BaseDatabaseHelper.instance.database;
    return _database!;
  }

  Future<int> createContact(Map<String, dynamic> contact) async {
    final db = await database;
    return await db.insert('contacts', {
      ...contact,
      'is_deleted': 0,
      'created_at': DateTime.now().toIso8601String(),
      'updated_at': DateTime.now().toIso8601String(),
    });
  }

  Future<List<Map<String, dynamic>>> readAllContacts() async {
    final db = await database;
    return await db.query(
      'contacts',
      where: 'is_deleted = 0',
      orderBy: 'name ASC',
    );
  }

  Future<Map<String, dynamic>?> readContact(int id) async {
    final db = await database;
    final result = await db.query(
      'contacts',
      where: 'id = ? AND is_deleted = 0',
      whereArgs: [id],
    );
    return result.isNotEmpty ? result.first : null;
  }

  Future<int> updateContact(int id, Map<String, dynamic> contact) async {
    final db = await database;
    return await db.update(
      'contacts',
      {
        ...contact,
        'updated_at': DateTime.now().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> updateContactImage(int id, String? imagePath) async {
    final db = await database;
    return await db.update(
      'contacts',
      {
        'image_path': imagePath,
        'updated_at': DateTime.now().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteContact(int id) async {
    final db = await database;
    return await db.update(
      'contacts',
      {'is_deleted': 1, 'updated_at': DateTime.now().toIso8601String()},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> restoreContact(int id) async {
    final db = await database;
    return await db.update(
      'contacts',
      {'is_deleted': 0, 'updated_at': DateTime.now().toIso8601String()},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<Map<String, dynamic>>> readAllDeletedContacts() async {
    final db = await database;
    return await db.query(
      'contacts',
      where: 'is_deleted = 1',
      orderBy: 'name ASC',
    );
  }

  Future<double> getContactBalance(int contactId) async {
    final db = await database;
    final result = await db.query(
      'contacts',
      where: 'id = ?',
      whereArgs: [contactId],
    );
    if (result.isNotEmpty) {
      return result.first['balance'] as double? ?? 0.0;
    }
    return 0.0;
  }

  Future<int> addContactTransaction(Map<String, dynamic> transaction) async {
    final db = await database;
    return await db.insert('contact_transactions', {
      ...transaction,
      'is_deleted': 0,
      'created_at': DateTime.now().toIso8601String(),
      'updated_at': DateTime.now().toIso8601String(),
    });
  }

  Future<List<Map<String, dynamic>>> readContactTransactions(int contactId) async {
    final db = await database;
    return await db.query(
      'contact_transactions',
      where: 'contact_id = ? AND is_deleted = 0',
      whereArgs: [contactId],
      orderBy: 'date DESC',
    );
  }

  Future<double> getContactTotalCredit(int contactId) async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT SUM(amount) as total FROM contact_transactions WHERE contact_id = ? AND type = ? AND is_deleted = 0',
      [contactId, 'credit'],
    );
    return (result.first['total'] as double?) ?? 0.0;
  }

  Future<double> getContactTotalDebit(int contactId) async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT SUM(amount) as total FROM contact_transactions WHERE contact_id = ? AND type = ? AND is_deleted = 0',
      [contactId, 'debit'],
    );
    return (result.first['total'] as double?) ?? 0.0;
  }

  Future<int> deleteContactTransaction(int id) async {
    final db = await database;
    return await db.update(
      'contact_transactions',
      {'is_deleted': 1, 'updated_at': DateTime.now().toIso8601String()},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> updateContactTransaction(Map<String, dynamic> transaction) async {
    final db = await database;
    return await db.update(
      'contact_transactions',
      {
        ...transaction,
        'updated_at': DateTime.now().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [transaction['id']],
    );
  }

  Future<int> updateContactTransactionImage(int id, String? imagePath) async {
    final db = await database;
    return await db.update(
      'contact_transactions',
      {
        'image_path': imagePath,
        'updated_at': DateTime.now().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}