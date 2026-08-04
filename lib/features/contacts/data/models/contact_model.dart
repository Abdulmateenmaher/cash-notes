import '../../domain/entities/contact_entity.dart';

class ContactModel extends ContactEntity {
  const ContactModel({
    super.id,
    required super.name,
    super.phone,
    super.email,
    super.address,
    super.type,
    super.balance,
    super.imagePath,
  });

  factory ContactModel.fromMap(Map<String, dynamic> map) {
    return ContactModel(
      id: map['id'] as int?,
      name: map['name'].toString(),
      phone: map['phone']?.toString(),
      email: map['email']?.toString(),
      address: map['address']?.toString(),
      type: map['type']?.toString() ?? 'person',
      balance: (map['balance'] as num?)?.toDouble() ?? 0.0,
      imagePath: map['image_path']?.toString(),
    );
  }

  factory ContactModel.fromDb(Map<String, dynamic> map) => ContactModel(
        id: map['id'],
        name: map['name'],
        phone: map['phone'],
        email: map['email'],
        address: map['address'],
        type: map['type'],
        balance: (map['balance'] as num?)?.toDouble() ?? 0.0,
        imagePath: map['image_path'],
      );

  Map<String, dynamic> toDb() => {
        'id': id,
        'name': name,
        'phone': phone,
        'email': email,
        'address': address,
        'type': type,
        'balance': balance,
        'image_path': imagePath,
      };

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'phone': phone,
        'email': email,
        'address': address,
        'type': type,
        'balance': balance,
        'image_path': imagePath,
      };
}