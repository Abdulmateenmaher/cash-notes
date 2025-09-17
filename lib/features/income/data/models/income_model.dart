import 'package:cash_notes/features/income/domain/entities/income_entity.dart';

class IncomeModel extends IncomeEntity {
  const IncomeModel({
    super.id,
    required super.title,
    required super.amount,
    required super.date,
    required super.category,
    required super.accountId,
  });

  factory IncomeModel.fromDb(Map<String, dynamic> map) => IncomeModel(
        id: map['id'],
        title: map['title'],
        amount: map['amount'],
        date: DateTime.parse(map['date']),
        category: map['category'],
        accountId: map['account_id'],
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
