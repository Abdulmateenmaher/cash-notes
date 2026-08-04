import 'package:cash_notes/core/error/failures.dart';
import 'package:cash_notes/core/database/contacts_database_helper.dart';
import 'package:dartz/dartz.dart';

import '../../domain/entities/contact_entity.dart';
import '../../domain/entities/contact_transaction_entity.dart';
import '../../domain/repositories/ContactRepository.dart';
import '../models/contact_model.dart';
import '../models/contact_transaction_model.dart';

class ContactRepositoryImpl implements ContactRepository {
  final ContactsDatabaseHelper databaseHelper;

  ContactRepositoryImpl({required this.databaseHelper});

  @override
  Future<Either<Failure, int>> addContact(ContactEntity contact) async {
    try {
      final contactModel = ContactModel(
        id: contact.id,
        name: contact.name,
        phone: contact.phone,
        email: contact.email,
        address: contact.address,
        type: contact.type,
        balance: contact.balance,
        imagePath: contact.imagePath,
      );
      final created = await databaseHelper.createContact(contactModel.toDb());
      return Right(created);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<ContactEntity>>> getAllContacts() async {
    try {
      final contacts = await databaseHelper.readAllContacts();
      return Right(contacts.map((json) => ContactModel.fromDb(json)).toList());
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, ContactEntity?>> getContactById(int id) async {
    try {
      final contact = await databaseHelper.readContact(id);
      if (contact != null) {
        return Right(ContactModel.fromDb(contact));
      }
      return Right(null);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, int>> updateContact(ContactEntity contact) async {
    try {
      final contactModel = ContactModel(
        id: contact.id,
        name: contact.name,
        phone: contact.phone,
        email: contact.email,
        address: contact.address,
        type: contact.type,
        balance: contact.balance,
        imagePath: contact.imagePath,
      );
      final updated = await databaseHelper.updateContact(contact.id!, contactModel.toDb());
      return Right(updated);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, int>> updateContactImage(int contactId, String? imagePath) async {
    try {
      final updated = await databaseHelper.updateContactImage(contactId, imagePath);
      return Right(updated);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, int>> deleteContact(int id) async {
    try {
      final deleted = await databaseHelper.deleteContact(id);
      return Right(deleted);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, int>> restoreContact(int id) async {
    try {
      final restored = await databaseHelper.restoreContact(id);
      return Right(restored);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, int>> creditContact(int id, double amount, String? description, String? imagePath) async {
    try {
      final db = await databaseHelper.database;
      final contact = await databaseHelper.readContact(id);
      if (contact == null) {
        return Left(DatabaseFailure('Contact not found'));
      }
      await db.transaction((txn) async {
        final currentBalance = (contact['balance'] as num?)?.toDouble() ?? 0.0;
        final newBalance = currentBalance + amount;
        await txn.update('contacts', {'balance': newBalance, 'updated_at': DateTime.now().toIso8601String()},
            where: 'id = ?', whereArgs: [id]);
        await txn.insert('contact_transactions', {
          'contact_id': id,
          'type': 'credit',
          'amount': amount,
          'description': description ?? '',
          'date': DateTime.now().toIso8601String(),
          'image_path': imagePath,
          'is_deleted': 0,
          'created_at': DateTime.now().toIso8601String(),
          'updated_at': DateTime.now().toIso8601String(),
        });
      });
      return Right(1);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, int>> debitContact(int id, double amount, String? description, String? imagePath) async {
    try {
      final db = await databaseHelper.database;
      final contact = await databaseHelper.readContact(id);
      if (contact == null) {
        return Left(DatabaseFailure('Contact not found'));
      }
      await db.transaction((txn) async {
        final currentBalance = (contact['balance'] as num?)?.toDouble() ?? 0.0;
        final newBalance = currentBalance - amount;
        await txn.update('contacts', {'balance': newBalance, 'updated_at': DateTime.now().toIso8601String()},
            where: 'id = ?', whereArgs: [id]);
        await txn.insert('contact_transactions', {
          'contact_id': id,
          'type': 'debit',
          'amount': amount,
          'description': description ?? '',
          'date': DateTime.now().toIso8601String(),
          'image_path': imagePath,
          'is_deleted': 0,
          'created_at': DateTime.now().toIso8601String(),
          'updated_at': DateTime.now().toIso8601String(),
        });
      });
      return Right(1);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<ContactTransactionEntity>>> getContactTransactions(int contactId) async {
    try {
      final transactions = await databaseHelper.readContactTransactions(contactId);
      return Right(transactions.map((json) => ContactTransactionModel.fromDb(json)).toList());
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, int>> deleteContactTransaction(int id) async {
    try {
      final db = await databaseHelper.database;
      await db.transaction((txn) async {
        final transaction = await txn.query(
          'contact_transactions',
          where: 'id = ?',
          whereArgs: [id],
        );

        if (transaction.isNotEmpty) {
          final type = transaction.first['type']?.toString() ?? '';
          final amount = (transaction.first['amount'] as num?)?.toDouble() ?? 0.0;
          final contactId = transaction.first['contact_id'] as int;

          final contact = await txn.query(
            'contacts',
            where: 'id = ?',
            whereArgs: [contactId],
          );

          if (contact.isNotEmpty) {
            final currentBalance = (contact.first['balance'] as num?)?.toDouble() ?? 0.0;
            double newBalance;
            if (type == 'credit') {
              newBalance = currentBalance - amount;
            } else if (type == 'debit') {
              newBalance = currentBalance + amount;
            } else {
              newBalance = currentBalance;
            }

            await txn.update(
              'contacts',
              {'balance': newBalance, 'updated_at': DateTime.now().toIso8601String()},
              where: 'id = ?',
              whereArgs: [contactId],
            );
          }
        }

        await txn.update(
          'contact_transactions',
          {'is_deleted': 1, 'updated_at': DateTime.now().toIso8601String()},
          where: 'id = ?',
          whereArgs: [id],
        );
      });
      return Right(1);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, int>> updateContactTransaction(ContactTransactionEntity transaction) async {
    try {
      final db = await databaseHelper.database;
      final model = ContactTransactionModel(
        id: transaction.id,
        contactId: transaction.contactId,
        type: transaction.type,
        amount: transaction.amount,
        description: transaction.description,
        date: transaction.date,
        imagePath: transaction.imagePath,
      );
      final updated = await db.update(
        'contact_transactions',
        {
          ...model.toDb(),
          'updated_at': DateTime.now().toIso8601String(),
        },
        where: 'id = ?',
        whereArgs: [transaction.id],
      );
      return Right(updated);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, int>> updateContactTransactionImage(int transactionId, String? imagePath) async {
    try {
      final updated = await databaseHelper.updateContactTransactionImage(transactionId, imagePath);
      return Right(updated);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }
}