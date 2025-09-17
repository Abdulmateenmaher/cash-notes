import 'package:cash_notes/features/expenses/domain/entities/expense.dart';

class ExpenseModel extends Expense {
  const ExpenseModel({
    super.id,
    required super.title,
    required super.amount,
    required super.date,
    required super.category,
    required super.accountId,
  });

  factory ExpenseModel.fromMap(Map<String, dynamic> map) {
    return ExpenseModel(
        id: map['id'] as int?,
        title: map['title'].toString(),
        amount: (map['amount'] as num).toDouble(),
        date: DateTime.parse(map['date'].toString()),
        category: map['category'].toString(),
        accountId: map['account_id'] as int? ?? 1);
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'amount': amount,
        'date': date.toIso8601String(),
        'category': category,
        'account_id': accountId,
      };

  factory ExpenseModel.fromDb(Map<String, dynamic> map) => ExpenseModel(
        id: map['id'],
        title: map['title'],
        amount: map['amount'],
        date: DateTime.parse(map['date']),
        category: map['category'],
        accountId: map['account_id'] as int? ?? 1,
      );

  Map<String, dynamic> toDb() => {
        'id': id,
        'title': title,
        'amount': amount,
        'date': date.toIso8601String(),
        'category': category,
        'account_id': accountId,
      };
}
