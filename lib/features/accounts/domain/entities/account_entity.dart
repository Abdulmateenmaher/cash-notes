import 'package:equatable/equatable.dart';

class AccountEntity extends Equatable {
  final int? id;
  final String name;
  final String type;
  final double balance;
  final String currency;
  final DateTime? startDate;
  final DateTime? endDate;

  const AccountEntity({
    this.id,
    required this.name,
    required this.type,
    required this.balance,
    required this.currency,
    this.startDate,
    this.endDate,
  });

  @override
  List<Object?> get props => [id, name, type, balance, currency, startDate, endDate];
}
