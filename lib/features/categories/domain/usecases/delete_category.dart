import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:cash_notes/core/error/failures.dart';
import 'package:cash_notes/core/usecases/usecase.dart';

import '../repositories/CategoryRepository.dart';

class DeleteCategory implements UseCase<int, Params> {
  final CategoryRepository repository;

  DeleteCategory(this.repository);

  @override
  Future<Either<Failure, int>> call(Params params) async {
    return await repository.deleteCategory(params.id);
  }
}
