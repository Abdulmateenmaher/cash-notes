import 'package:equatable/equatable.dart';
import 'package:dartz/dartz.dart';
import 'package:cash_notes/core/error/failures.dart';
import 'package:cash_notes/core/usecases/usecase.dart';
import '../repositories/ContactRepository.dart';

class UpdateContactTransactionImageParams extends Equatable {
  final int transactionId;
  final String? imagePath;

  const UpdateContactTransactionImageParams({required this.transactionId, this.imagePath});

  @override
  List<Object?> get props => [transactionId, imagePath];
}

class UpdateContactTransactionImage implements UseCase<int, UpdateContactTransactionImageParams> {
  final ContactRepository repository;

  UpdateContactTransactionImage(this.repository);

  @override
  Future<Either<Failure, int>> call(UpdateContactTransactionImageParams params) async {
    return await repository.updateContactTransactionImage(params.transactionId, params.imagePath);
  }
}
