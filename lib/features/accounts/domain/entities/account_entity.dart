import 'package:equatable/equatable.dart';

class AccountEntity extends Equatable {
  final int? id;
  final String name;
  final String type;
  final double balance;
  final String currency;

  const AccountEntity({
    this.id,
    required this.name,
    required this.type,
    required this.balance,
    required this.currency,
  });

  @override
  List<Object?> get props => [id, name, type, balance, currency];
}
