import 'package:equatable/equatable.dart';

class ContactTransactionEntity extends Equatable {
  final int? id;
  final int contactId;
  final String type;
  final double amount;
  final String? description;
  final DateTime date;
  final String? imagePath;

  const ContactTransactionEntity({
    this.id,
    required this.contactId,
    required this.type,
    required this.amount,
    this.description,
    required this.date,
    this.imagePath,
  });

  @override
  List<Object?> get props => [id, contactId, type, amount, description, date, imagePath];

  ContactTransactionEntity copyWith({
    int? id,
    int? contactId,
    String? type,
    double? amount,
    String? description,
    DateTime? date,
    String? imagePath,
  }) {
    return ContactTransactionEntity(
      id: id ?? this.id,
      contactId: contactId ?? this.contactId,
      type: type ?? this.type,
      amount: amount ?? this.amount,
      description: description ?? this.description,
      date: date ?? this.date,
      imagePath: imagePath ?? this.imagePath,
    );
  }
}
