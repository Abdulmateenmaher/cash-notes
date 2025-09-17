import 'package:cash_notes/features/accounts/domain/entities/account_entity.dart';

class AccountModel extends AccountEntity {
  const AccountModel({
    super.id,
    required super.name,
    required super.type,
    required super.balance,
    required super.currency,
  });

  factory AccountModel.fromMap(Map<String, dynamic> map) {
    return AccountModel(
      id: map['id'],
      name: map['name'],
      type: map['type'],
      balance: map['balance']?.toDouble() ?? 0.0,
      currency: map['currency'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'type': type,
      'balance': balance,
      'currency': currency,
    };
  }
}
