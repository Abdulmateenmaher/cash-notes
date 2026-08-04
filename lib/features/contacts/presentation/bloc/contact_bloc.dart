import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cash_notes/core/usecases/usecase.dart';
import 'package:cash_notes/features/contacts/domain/usecases/add_contact.dart';
import 'package:cash_notes/features/contacts/domain/usecases/delete_contact.dart';
import 'package:cash_notes/features/contacts/domain/usecases/get_all_contacts.dart';
import 'package:cash_notes/features/contacts/domain/usecases/update_contact.dart';
import 'package:cash_notes/features/contacts/domain/usecases/update_contact_image.dart';
import 'package:cash_notes/features/contacts/domain/usecases/update_contact_transaction_image.dart';
import 'package:cash_notes/features/contacts/domain/usecases/restore_contact.dart';
import 'package:cash_notes/features/contacts/domain/usecases/credit_contact.dart';
import 'package:cash_notes/features/contacts/domain/usecases/debit_contact.dart';
import 'package:cash_notes/features/contacts/domain/usecases/contact_transaction_params.dart';
import 'package:cash_notes/features/contacts/domain/usecases/get_contact_transactions.dart';
import 'package:cash_notes/features/contacts/domain/usecases/delete_contact_transaction.dart';
import 'package:cash_notes/features/contacts/domain/usecases/update_contact_transaction.dart';
import 'package:cash_notes/features/contacts/presentation/bloc/contact_event.dart';
import 'package:cash_notes/features/contacts/presentation/bloc/contact_state.dart';

class ContactBloc extends Bloc<ContactEvent, ContactState> {
  final GetAllContacts getAllContacts;
  final AddContact addContact;
  final UpdateContact updateContact;
  final DeleteContact deleteContact;
  final RestoreContact restoreContact;
  final CreditContact creditContact;
  final DebitContact debitContact;
  final GetContactTransactions getContactTransactions;
  final DeleteContactTransaction deleteContactTransaction;
  final UpdateContactTransaction updateContactTransaction;
  final UpdateContactImage updateContactImage;
  final UpdateContactTransactionImage updateContactTransactionImage;

  ContactBloc({
    required this.getAllContacts,
    required this.addContact,
    required this.updateContact,
    required this.deleteContact,
    required this.restoreContact,
    required this.creditContact,
    required this.debitContact,
    required this.getContactTransactions,
    required this.deleteContactTransaction,
    required this.updateContactTransaction,
    required this.updateContactImage,
    required this.updateContactTransactionImage,
  }) : super(ContactInitial()) {
    on<LoadContactsEvent>(_onLoadContacts);
    on<AddContactEvent>(_onAddContact);
    on<UpdateContactEvent>(_onUpdateContact);
    on<DeleteContactEvent>(_onDeleteContact);
    on<RestoreContactEvent>(_onRestoreContact);
    on<CreditContactEvent>(_onCreditContact);
    on<DebitContactEvent>(_onDebitContact);
    on<RefreshContactsEvent>(_onRefreshContacts);
    on<LoadContactTransactionsEvent>(_onLoadContactTransactions);
    on<AddContactTransactionEvent>(_onAddContactTransaction);
    on<UpdateContactTransactionEvent>(_onUpdateContactTransaction);
    on<DeleteContactTransactionEvent>(_onDeleteContactTransaction);
    on<UpdateContactImageEvent>(_onUpdateContactImage);
    on<UpdateContactTransactionImageEvent>(_onUpdateContactTransactionImage);
  }

  Future<void> _onLoadContacts(
      LoadContactsEvent event, Emitter<ContactState> emit) async {
    emit(ContactLoading());
    final failureOrContacts = await getAllContacts(NoParams());
    emit(failureOrContacts.fold(
      (failure) => ContactError(failure.message ?? 'Failed to load contacts'),
      (contacts) => ContactLoaded(contacts),
    ));
  }

  Future<void> _onAddContact(
      AddContactEvent event, Emitter<ContactState> emit) async {
    final failureOrSuccess =
        await addContact(ObjectParams(object: event.contact));
    emit(failureOrSuccess.fold(
      (failure) => ContactError(failure.message ?? 'Failed to add contact'),
      (_) => ContactActionSuccess('Contact added successfully'),
    ));
    if (failureOrSuccess.isRight()) {
      add(LoadContactsEvent());
    }
  }

  Future<void> _onUpdateContact(
      UpdateContactEvent event, Emitter<ContactState> emit) async {
    final failureOrSuccess =
        await updateContact(ObjectParams(object: event.contact));
    emit(failureOrSuccess.fold(
      (failure) => ContactError(failure.message ?? 'Failed to update contact'),
      (_) => ContactActionSuccess('Contact updated successfully'),
    ));
    if (failureOrSuccess.isRight()) {
      add(LoadContactsEvent());
    }
  }

  Future<void> _onDeleteContact(
      DeleteContactEvent event, Emitter<ContactState> emit) async {
    final failureOrSuccess = await deleteContact(Params(id: event.contactId));
    emit(failureOrSuccess.fold(
      (failure) => ContactError(failure.message ?? 'Failed to delete contact'),
      (_) => ContactActionSuccess('Contact deleted successfully'),
    ));
    if (failureOrSuccess.isRight()) {
      add(LoadContactsEvent());
    }
  }

  Future<void> _onRestoreContact(
      RestoreContactEvent event, Emitter<ContactState> emit) async {
    final failureOrSuccess =
        await restoreContact(Params(id: event.contactId));
    emit(failureOrSuccess.fold(
      (failure) => ContactError(failure.message ?? 'Failed to restore contact'),
      (_) => ContactActionSuccess('Contact restored successfully'),
    ));
    if (failureOrSuccess.isRight()) {
      add(LoadContactsEvent());
    }
  }

  Future<void> _onCreditContact(
      CreditContactEvent event, Emitter<ContactState> emit) async {
    final failureOrSuccess = await creditContact(ContactTransactionParams(
      id: event.contactId,
      amount: event.amount,
      description: event.description,
      imagePath: event.imagePath,
    ));
    emit(failureOrSuccess.fold(
      (failure) => ContactError(failure.message ?? 'Failed to credit contact'),
      (_) => ContactActionSuccess('Contact credited successfully'),
    ));
    if (failureOrSuccess.isRight()) {
      add(LoadContactsEvent());
    }
  }

  Future<void> _onDebitContact(
      DebitContactEvent event, Emitter<ContactState> emit) async {
    final failureOrSuccess = await debitContact(ContactTransactionParams(
      id: event.contactId,
      amount: event.amount,
      description: event.description,
      imagePath: event.imagePath,
    ));
    emit(failureOrSuccess.fold(
      (failure) => ContactError(failure.message ?? 'Failed to debit contact'),
      (_) => ContactActionSuccess('Contact debited successfully'),
    ));
    if (failureOrSuccess.isRight()) {
      add(LoadContactsEvent());
    }
  }

  Future<void> _onRefreshContacts(
      RefreshContactsEvent event, Emitter<ContactState> emit) async {
    emit(ContactLoading());
    final failureOrContacts = await getAllContacts(NoParams());
    emit(failureOrContacts.fold(
      (failure) =>
          ContactError(failure.message ?? 'Failed to refresh contacts'),
      (contacts) => ContactLoaded(contacts),
    ));
  }

  Future<void> _onLoadContactTransactions(
      LoadContactTransactionsEvent event, Emitter<ContactState> emit) async {
    emit(ContactLoading());
    final failureOrTransactions = await getContactTransactions(Params(id: event.contactId));
    emit(failureOrTransactions.fold(
      (failure) => ContactError(failure.message ?? 'Failed to load transactions'),
      (transactions) => ContactTransactionsLoaded(transactions),
    ));
  }

  Future<void> _onAddContactTransaction(
      AddContactTransactionEvent event, Emitter<ContactState> emit) async {
    final failureOrSuccess = await creditContact(ContactTransactionParams(
      id: event.contactId,
      amount: event.amount,
      description: event.description,
      imagePath: event.imagePath,
    ));
    emit(failureOrSuccess.fold(
      (failure) => ContactError(failure.message ?? 'Failed to add transaction'),
      (_) => ContactActionSuccess('Transaction added successfully'),
    ));
    if (failureOrSuccess.isRight()) {
      add(LoadContactTransactionsEvent(event.contactId));
    }
  }

  Future<void> _onUpdateContactTransaction(
      UpdateContactTransactionEvent event, Emitter<ContactState> emit) async {
    final failureOrSuccess = await updateContactTransaction(
      UpdateContactTransactionParams(transaction: event.transaction),
    );
    emit(failureOrSuccess.fold(
      (failure) => ContactError(failure.message ?? 'Failed to update transaction'),
      (_) => ContactActionSuccess('Transaction updated successfully'),
    ));
    if (failureOrSuccess.isRight()) {
      add(LoadContactTransactionsEvent(event.transaction.contactId));
    }
  }

  Future<void> _onDeleteContactTransaction(
      DeleteContactTransactionEvent event, Emitter<ContactState> emit) async {
    final failureOrSuccess = await deleteContactTransaction(Params(id: event.transactionId));
    emit(failureOrSuccess.fold(
      (failure) => ContactError(failure.message ?? 'Failed to delete transaction'),
      (_) => ContactActionSuccess('Transaction deleted successfully'),
    ));
  }

  Future<void> _onUpdateContactImage(
      UpdateContactImageEvent event, Emitter<ContactState> emit) async {
    emit(ContactImageUpdating());
    final failureOrSuccess = await updateContactImage(
      UpdateContactImageParams(contactId: event.contactId, imagePath: event.imagePath),
    );
    emit(failureOrSuccess.fold(
      (failure) => ContactError(failure.message ?? 'Failed to update image'),
      (_) => ContactImageUpdated(event.contactId, event.imagePath),
    ));
  }

  Future<void> _onUpdateContactTransactionImage(
      UpdateContactTransactionImageEvent event, Emitter<ContactState> emit) async {
    emit(ContactImageUpdating());
    final failureOrSuccess = await updateContactTransactionImage(
      UpdateContactTransactionImageParams(transactionId: event.transactionId, imagePath: event.imagePath),
    );
    emit(failureOrSuccess.fold(
      (failure) => ContactError(failure.message ?? 'Failed to update transaction image'),
      (_) => ContactTransactionImageUpdated(event.transactionId, event.imagePath),
    ));
  }
}