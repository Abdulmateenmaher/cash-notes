import 'package:equatable/equatable.dart';
import 'package:dartz/dartz.dart';
import 'package:cash_notes/core/error/failures.dart';
import 'package:cash_notes/core/usecases/usecase.dart';
import '../repositories/ContactRepository.dart';

class UpdateContactImageParams extends Equatable {
  final int contactId;
  final String? imagePath;

  const UpdateContactImageParams({required this.contactId, this.imagePath});

  @override
  List<Object?> get props => [contactId, imagePath];
}

class UpdateContactImage implements UseCase<int, UpdateContactImageParams> {
  final ContactRepository repository;

  UpdateContactImage(this.repository);

  @override
  Future<Either<Failure, int>> call(UpdateContactImageParams params) async {
    return await repository.updateContactImage(params.contactId, params.imagePath);
  }
}
