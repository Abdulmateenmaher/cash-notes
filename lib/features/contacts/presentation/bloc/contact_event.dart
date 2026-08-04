import 'package:equatable/equatable.dart';
import '../../domain/entities/contact_entity.dart';
import '../../domain/entities/contact_transaction_entity.dart';

abstract class ContactEvent extends Equatable {
  const ContactEvent();

  @override
  List<Object?> get props => [];
}

class LoadContactsEvent extends ContactEvent {}

class AddContactEvent extends ContactEvent {
  final ContactEntity contact;

  const AddContactEvent(this.contact);

  @override
  List<Object?> get props => [contact];
}

class UpdateContactEvent extends ContactEvent {
  final ContactEntity contact;

  const UpdateContactEvent(this.contact);

  @override
  List<Object?> get props => [contact];
}

class DeleteContactEvent extends ContactEvent {
  final int contactId;

  const DeleteContactEvent(this.contactId);

  @override
  List<Object?> get props => [contactId];
}

class RestoreContactEvent extends ContactEvent {
  final int contactId;

  const RestoreContactEvent(this.contactId);

  @override
  List<Object?> get props => [contactId];
}

class CreditContactEvent extends ContactEvent {
  final int contactId;
  final double amount;
  final String? description;
  final String? imagePath;

  const CreditContactEvent(this.contactId, this.amount, this.description, {this.imagePath});

  @override
  List<Object?> get props => [contactId, amount, description ?? '', imagePath ?? ''];
}

class DebitContactEvent extends ContactEvent {
  final int contactId;
  final double amount;
  final String? description;
  final String? imagePath;

  const DebitContactEvent(this.contactId, this.amount, this.description, {this.imagePath});

  @override
  List<Object?> get props => [contactId, amount, description ?? '', imagePath ?? ''];
}

class RefreshContactsEvent extends ContactEvent {}

class LoadContactTransactionsEvent extends ContactEvent {
  final int contactId;

  const LoadContactTransactionsEvent(this.contactId);

  @override
  List<Object?> get props => [contactId];
}

class AddContactTransactionEvent extends ContactEvent {
  final int contactId;
  final String type;
  final double amount;
  final String? description;
  final String? imagePath;

  const AddContactTransactionEvent(this.contactId, this.type, this.amount, this.description, {this.imagePath});

  @override
  List<Object?> get props => [contactId, type, amount, description ?? '', imagePath ?? ''];
}

class UpdateContactImageEvent extends ContactEvent {
  final int contactId;
  final String? imagePath;

  const UpdateContactImageEvent(this.contactId, this.imagePath);

  @override
  List<Object?> get props => [contactId, imagePath ?? ''];
}

class UpdateContactTransactionImageEvent extends ContactEvent {
  final int transactionId;
  final String? imagePath;

  const UpdateContactTransactionImageEvent(this.transactionId, this.imagePath);

  @override
  List<Object?> get props => [transactionId, imagePath ?? ''];
}

class UpdateContactTransactionEvent extends ContactEvent {
  final ContactTransactionEntity transaction;

  const UpdateContactTransactionEvent(this.transaction);

  @override
  List<Object?> get props => [transaction];
}

class DeleteContactTransactionEvent extends ContactEvent {
  final int transactionId;

  const DeleteContactTransactionEvent(this.transactionId);

  @override
  List<Object?> get props => [transactionId];
}