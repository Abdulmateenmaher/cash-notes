import 'package:equatable/equatable.dart';

class Expense extends Equatable {
  final int? id;
  final String title;
  final double amount;
  final DateTime date;
  final String category;
  final int accountId;
  final bool isDeleted;

  const Expense({
    this.id,
    required this.title,
    required this.amount,
    required this.date,
    required this.category,
    this.accountId = 1,
    this.isDeleted = false,
  });

  @override
  List<Object?> get props => [id, title, amount, date, category, accountId, isDeleted];
}
