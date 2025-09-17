import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:cash_notes/core/error/failures.dart';
import 'package:cash_notes/core/usecases/usecase.dart';

import '../entities/CategoryEntity.dart';
import '../repositories/CategoryRepository.dart';

class UpdateCategory implements UseCase<int, ObjectParams<CategoryEntity>> {
  final CategoryRepository repository;

  UpdateCategory(this.repository);

  @override
  Future<Either<Failure, int>> call(ObjectParams<CategoryEntity> params) async {
    return await repository.updateCategory(params.object);
  }
}
