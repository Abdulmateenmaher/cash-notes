import 'package:sqflite/sqflite.dart';
import 'base_database_helper.dart';
import '../../features/categories/data/models/CategoryModel.dart';
import '../../features/categories/domain/entities/CategoryEntity.dart';

class CategoriesDatabaseHelper {
  static CategoriesDatabaseHelper? _instance;
  static Database? _database;

  static CategoriesDatabaseHelper getInstance() {
    _instance ??= CategoriesDatabaseHelper._init();
    return _instance!;
  }

  CategoriesDatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await BaseDatabaseHelper.instance.database;
    return _database!;
  }

  Future<CategoryEntity> createCategory(CategoryModel category) async {
    final db = await database;
    final id = await db.insert('categories', {
      ...category.toDb(),
      'is_deleted': 0,
      'created_at': DateTime.now().toIso8601String(),
      'updated_at': DateTime.now().toIso8601String(),
    });
    return category.copyWith(id: id);
  }

  Future<List<CategoryEntity>> readAllCategories() async {
    final db = await database;
    const orderBy = 'name ASC';
    final result = await db.query('categories', where: 'is_deleted = 0', orderBy: orderBy);
    return result.map((json) => CategoryModel.fromDb(json)).toList();
  }

  Future<CategoryEntity?> readCategory(int id) async {
    final db = await database;
    final maps = await db.query(
      'categories',
      where: 'id = ? AND is_deleted = 0',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) {
      return CategoryModel.fromDb(maps.first);
    }
    return null;
  }

  Future<int> updateCategory(CategoryModel category) async {
    final db = await database;
    return await db.update(
      'categories',
      {
        ...category.toDb(),
        'updated_at': DateTime.now().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [category.id],
    );
  }

  Future<int> deleteCategory(int id) async {
    final db = await database;
    return await db.update(
      'categories',
      {'is_deleted': 1, 'updated_at': DateTime.now().toIso8601String()},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> restoreCategory(int id) async {
    final db = await database;
    return await db.update(
      'categories',
      {'is_deleted': 0, 'updated_at': DateTime.now().toIso8601String()},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<CategoryModel>> readAllDeletedCategories() async {
    final db = await database;
    const orderBy = 'name ASC';
    final result = await db.query('categories', where: 'is_deleted = 1', orderBy: orderBy);
    return result.map((json) => CategoryModel.fromDb(json)).toList();
  }
}