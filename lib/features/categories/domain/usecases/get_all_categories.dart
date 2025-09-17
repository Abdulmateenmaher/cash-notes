import 'package:cash_notes/core/error/failures.dart';
import 'package:cash_notes/core/usecases/usecase.dart';
import 'package:dartz/dartz.dart';

import '../entities/CategoryEntity.dart';
import '../repositories/CategoryRepository.dart';

class GetAllCategories implements UseCase<List<CategoryEntity>, NoParams> {
  final CategoryRepository repository;

  GetAllCategories(this.repository);

  @override
  Future<Either<Failure, List<CategoryEntity>>> call(NoParams params) async {
    return await repository.getAllCategories();
  }
}
