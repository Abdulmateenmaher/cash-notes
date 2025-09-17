import 'package:equatable/equatable.dart';

class IncomeEntity extends Equatable {
  final int? id;
  final String title;
  final double amount;
  final DateTime date;
  final String category;
  final int accountId;

  const IncomeEntity({
    this.id,
    required this.title,
    required this.amount,
    required this.date,
    required this.category,
    required this.accountId,
  });

  @override
  List<Object?> get props => [id, title, amount, date, category, accountId];

  IncomeEntity copyWith({
    int? id,
    String? title,
    double? amount,
    DateTime? date,
    String? category,
    int? accountId,
  }) {
    return IncomeEntity(
      id: id ?? this.id,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      category: category ?? this.category,
      accountId: accountId ?? this.accountId,
    );
  }
}

