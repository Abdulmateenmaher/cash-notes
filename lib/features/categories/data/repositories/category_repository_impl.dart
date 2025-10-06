import 'package:cash_notes/core/error/failures.dart';
import 'package:cash_notes/core/database/categories_database_helper.dart';
import 'package:dartz/dartz.dart';

import '../../domain/entities/CategoryEntity.dart';
import '../../domain/repositories/CategoryRepository.dart';
import '../models/CategoryModel.dart';

class CategoryRepositoryImpl implements CategoryRepository {
  final CategoriesDatabaseHelper databaseHelper;

  CategoryRepositoryImpl({required this.databaseHelper});

  @override
  Future<Either<Failure, int>> addCategory(CategoryEntity category) async {
    try {
      // Convert CategoryEntity to CategoryModel if needed
      CategoryModel categoryModel;
      if (category is CategoryModel) {
        categoryModel = category;
      } else {
        categoryModel = CategoryModel(
          id: category.id,
          name: category.name,
          icon: category.icon,
        );
      }
      
      final created = await databaseHelper.createCategory(categoryModel);
      return Right(created.id!);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, CategoryEntity?>> getCategoryById(int id) async {
    try {
      final categoryModel = await databaseHelper.readCategory(id);
      return Right(categoryModel);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<CategoryEntity>>> getAllCategories() async {
    try {
      final categories = await databaseHelper.readAllCategories();
      return Right(categories as List<CategoryEntity>);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, int>> updateCategory(CategoryEntity category) async {
    try {
      // Convert CategoryEntity to CategoryModel if needed
      CategoryModel categoryModel;
      if (category is CategoryModel) {
        categoryModel = category;
      } else {
        categoryModel = CategoryModel(
          id: category.id,
          name: category.name,
          icon: category.icon,
        );
      }
      
      final updated = await databaseHelper.updateCategory(categoryModel);
      return Right(updated);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, int>> deleteCategory(int id) async {
    try {
      final deleted = await databaseHelper.deleteCategory(id);
      return Right(deleted);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }
}
