import 'package:dartz/dartz.dart';
import 'package:cash_notes/core/error/failures.dart';
import 'package:cash_notes/core/usecases/usecase.dart';
import '../repositories/ContactRepository.dart';

class DeleteContactTransaction implements UseCase<int, Params> {
  final ContactRepository repository;

  DeleteContactTransaction(this.repository);

  @override
  Future<Either<Failure, int>> call(Params params) async {
    return await repository.deleteContactTransaction(params.id);
  }
}
