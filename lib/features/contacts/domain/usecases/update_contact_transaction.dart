import 'package:equatable/equatable.dart';
import 'package:dartz/dartz.dart';
import 'package:cash_notes/core/error/failures.dart';
import 'package:cash_notes/core/usecases/usecase.dart';
import '../repositories/ContactRepository.dart';
import '../../domain/entities/contact_transaction_entity.dart';

class UpdateContactTransactionParams extends Equatable {
  final ContactTransactionEntity transaction;

  const UpdateContactTransactionParams({required this.transaction});

  @override
  List<Object?> get props => [transaction];
}

class UpdateContactTransaction implements UseCase<int, UpdateContactTransactionParams> {
  final ContactRepository repository;

  UpdateContactTransaction(this.repository);

  @override
  Future<Either<Failure, int>> call(UpdateContactTransactionParams params) async {
    return await repository.updateContactTransaction(params.transaction);
  }
}
