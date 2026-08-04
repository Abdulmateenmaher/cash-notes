import 'package:dartz/dartz.dart';
import 'package:cash_notes/core/error/failures.dart';
import 'package:cash_notes/core/usecases/usecase.dart';
import '../repositories/ContactRepository.dart';
import 'contact_transaction_params.dart';

class CreditContact implements UseCase<int, ContactTransactionParams> {
  final ContactRepository repository;

  CreditContact(this.repository);

  @override
  Future<Either<Failure, int>> call(ContactTransactionParams params) async {
    return await repository.creditContact(params.id, params.amount, params.description, params.imagePath);
  }
}