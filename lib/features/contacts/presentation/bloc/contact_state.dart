import 'package:equatable/equatable.dart';
import '../../domain/entities/contact_entity.dart';
import '../../domain/entities/contact_transaction_entity.dart';

abstract class ContactState extends Equatable {
  const ContactState();

  @override
  List<Object?> get props => [];
}

class ContactInitial extends ContactState {}

class ContactLoading extends ContactState {}

class ContactLoaded extends ContactState {
  final List<ContactEntity> contacts;

  const ContactLoaded(this.contacts);

  @override
  List<Object?> get props => [contacts];
}

class ContactError extends ContactState {
  final String message;

  const ContactError(this.message);

  @override
  List<Object?> get props => [message];
}

class ContactActionSuccess extends ContactState {
  final String message;

  const ContactActionSuccess(this.message);

  @override
  List<Object?> get props => [message];
}

class ContactTransactionsLoaded extends ContactState {
  final List<ContactTransactionEntity> transactions;

  const ContactTransactionsLoaded(this.transactions);

  @override
  List<Object?> get props => [transactions];
}

class ContactImageUpdating extends ContactState {}

class ContactImageUpdated extends ContactState {
  final int contactId;
  final String? imagePath;

  const ContactImageUpdated(this.contactId, this.imagePath);

  @override
  List<Object?> get props => [contactId, imagePath];
}

class ContactTransactionImageUpdated extends ContactState {
  final int transactionId;
  final String? imagePath;

  const ContactTransactionImageUpdated(this.transactionId, this.imagePath);

  @override
  List<Object?> get props => [transactionId, imagePath];
}