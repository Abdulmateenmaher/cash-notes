import 'package:dartz/dartz.dart';
import 'package:cash_notes/core/error/failures.dart';
import 'package:cash_notes/core/usecases/usecase.dart';
import '../entities/contact_entity.dart';
import '../repositories/ContactRepository.dart';

class AddContact implements UseCase<int, ObjectParams<ContactEntity>> {
  final ContactRepository repository;

  AddContact(this.repository);

  @override
  Future<Either<Failure, int>> call(ObjectParams<ContactEntity> params) async {
    return await repository.addContact(params.object);
  }
}