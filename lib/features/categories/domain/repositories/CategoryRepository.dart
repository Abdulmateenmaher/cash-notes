import 'package:cash_notes/core/error/failures.dart';
import 'package:dartz/dartz.dart';
import '../entities/CategoryEntity.dart';

abstract class CategoryRepository {
  Future<Either<Failure, int>> addCategory(CategoryEntity category);
  Future<Either<Failure, CategoryEntity?>> getCategoryById(int id);
  Future<Either<Failure, List<CategoryEntity>>> getAllCategories();
  Future<Either<Failure, int>> updateCategory(CategoryEntity category);
  Future<Either<Failure, int>> deleteCategory(int id);
}
