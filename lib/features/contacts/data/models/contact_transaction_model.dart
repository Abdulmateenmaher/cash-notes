import '../../domain/entities/contact_transaction_entity.dart';

class ContactTransactionModel extends ContactTransactionEntity {
  const ContactTransactionModel({
    super.id,
    required super.contactId,
    required super.type,
    required super.amount,
    super.description,
    required super.date,
    super.imagePath,
  });

  factory ContactTransactionModel.fromMap(Map<String, dynamic> map) {
    return ContactTransactionModel(
      id: map['id'] as int?,
      contactId: map['contact_id'] as int,
      type: map['type']?.toString() ?? '',
      amount: (map['amount'] as num?)?.toDouble() ?? 0.0,
      description: map['description']?.toString(),
      date: DateTime.parse(map['date'] as String),
      imagePath: map['image_path']?.toString(),
    );
  }

  factory ContactTransactionModel.fromDb(Map<String, dynamic> map) => ContactTransactionModel(
        id: map['id'],
        contactId: map['contact_id'],
        type: map['type'],
        amount: (map['amount'] as num?)?.toDouble() ?? 0.0,
        description: map['description'],
        date: DateTime.parse(map['date']),
        imagePath: map['image_path'],
      );

  Map<String, dynamic> toDb() => {
        'id': id,
        'contact_id': contactId,
        'type': type,
        'amount': amount,
        'description': description,
        'date': date.toIso8601String(),
        'image_path': imagePath,
      };

  Map<String, dynamic> toJson() => {
        'id': id,
        'contact_id': contactId,
        'type': type,
        'amount': amount,
        'description': description,
        'date': date.toIso8601String(),
        'image_path': imagePath,
      };
}
