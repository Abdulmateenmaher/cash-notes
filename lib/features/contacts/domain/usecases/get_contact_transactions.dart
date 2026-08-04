import 'package:dartz/dartz.dart';
import 'package:cash_notes/core/error/failures.dart';
import 'package:cash_notes/core/usecases/usecase.dart';
import '../repositories/ContactRepository.dart';
import '../../domain/entities/contact_transaction_entity.dart';

class GetContactTransactions implements UseCase<List<ContactTransactionEntity>, Params> {
  final ContactRepository repository;

  GetContactTransactions(this.repository);

  @override
  Future<Either<Failure, List<ContactTransactionEntity>>> call(Params params) async {
    return await repository.getContactTransactions(params.id);
  }
}
