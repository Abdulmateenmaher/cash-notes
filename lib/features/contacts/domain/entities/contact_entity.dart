import 'package:equatable/equatable.dart';

class ContactEntity extends Equatable {
  final int? id;
  final String name;
  final String? phone;
  final String? email;
  final String? address;
  final String type;
  final double balance;
  final String? imagePath;

  const ContactEntity({
    this.id,
    required this.name,
    this.phone,
    this.email,
    this.address,
    this.type = 'person',
    this.balance = 0.0,
    this.imagePath,
  });

  @override
  List<Object?> get props => [id, name, phone, email, address, type, balance, imagePath];

  ContactEntity copyWith({
    int? id,
    String? name,
    String? phone,
    String? email,
    String? address,
    String? type,
    double? balance,
    String? imagePath,
  }) {
    return ContactEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      address: address ?? this.address,
      type: type ?? this.type,
      balance: balance ?? this.balance,
      imagePath: imagePath ?? this.imagePath,
    );
  }
}