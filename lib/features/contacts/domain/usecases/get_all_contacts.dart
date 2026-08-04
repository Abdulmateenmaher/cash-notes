import 'package:dartz/dartz.dart';
import 'package:cash_notes/core/error/failures.dart';
import 'package:cash_notes/core/usecases/usecase.dart';
import '../entities/contact_entity.dart';
import '../repositories/ContactRepository.dart';

class GetAllContacts implements UseCase<List<ContactEntity>, NoParams> {
  final ContactRepository repository;

  GetAllContacts(this.repository);

  @override
  Future<Either<Failure, List<ContactEntity>>> call(NoParams params) async {
    return await repository.getAllContacts();
  }
}