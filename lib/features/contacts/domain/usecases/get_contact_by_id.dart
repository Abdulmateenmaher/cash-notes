import 'package:dartz/dartz.dart';
import 'package:cash_notes/core/error/failures.dart';
import 'package:cash_notes/core/usecases/usecase.dart';
import '../entities/contact_entity.dart';
import '../repositories/ContactRepository.dart';

class GetContactById implements UseCase<ContactEntity?, Params> {
  final ContactRepository repository;

  GetContactById(this.repository);

  @override
  Future<Either<Failure, ContactEntity?>> call(Params params) async {
    return await repository.getContactById(params.id);
  }
}