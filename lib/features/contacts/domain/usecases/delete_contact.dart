import 'package:dartz/dartz.dart';
import 'package:cash_notes/core/error/failures.dart';
import 'package:cash_notes/core/usecases/usecase.dart';
import '../repositories/ContactRepository.dart';

class DeleteContact implements UseCase<int, Params> {
  final ContactRepository repository;

  DeleteContact(this.repository);

  @override
  Future<Either<Failure, int>> call(Params params) async {
    return await repository.deleteContact(params.id);
  }
}