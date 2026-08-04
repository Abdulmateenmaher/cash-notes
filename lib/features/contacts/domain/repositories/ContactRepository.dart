import 'package:cash_notes/core/error/failures.dart';
import 'package:dartz/dartz.dart';
import '../entities/contact_entity.dart';
import '../entities/contact_transaction_entity.dart';

abstract class ContactRepository {
  Future<Either<Failure, int>> addContact(ContactEntity contact);
  Future<Either<Failure, List<ContactEntity>>> getAllContacts();
  Future<Either<Failure, ContactEntity?>> getContactById(int id);
  Future<Either<Failure, int>> updateContact(ContactEntity contact);
  Future<Either<Failure, int>> updateContactImage(int contactId, String? imagePath);
  Future<Either<Failure, int>> deleteContact(int id);
  Future<Either<Failure, int>> restoreContact(int id);
  Future<Either<Failure, int>> creditContact(int id, double amount, String? description, String? imagePath);
  Future<Either<Failure, int>> debitContact(int id, double amount, String? description, String? imagePath);
  Future<Either<Failure, List<ContactTransactionEntity>>> getContactTransactions(int contactId);
  Future<Either<Failure, int>> deleteContactTransaction(int id);
  Future<Either<Failure, int>> updateContactTransaction(ContactTransactionEntity transaction);
  Future<Either<Failure, int>> updateContactTransactionImage(int transactionId, String? imagePath);
}