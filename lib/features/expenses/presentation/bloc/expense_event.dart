part of 'expense_bloc.dart';


abstract class ExpenseEvent extends Equatable {
  const ExpenseEvent();

  @override
  List<Object?> get props => [];
}

class LoadExpenses extends ExpenseEvent {}

class LoadExpensesByAccount extends ExpenseEvent {
  final int accountId;
  const LoadExpensesByAccount(this.accountId);
  @override
  List<Object?> get props => [accountId];
}

class LoadExpensesByDateRange extends ExpenseEvent {
  final DateTime startDate;
  final DateTime endDate;
  final int? accountId;
  const LoadExpensesByDateRange(this.startDate, this.endDate, {this.accountId});
  @override
  List<Object?> get props => [startDate, endDate, accountId];
}

class AddExpenseEvent extends ExpenseEvent {
  final Expense expense;

  const AddExpenseEvent(this.expense);

  @override
  List<Object?> get props => [expense];
}

class UpdateExpenseEvent extends ExpenseEvent {
  final Expense expense;

  const UpdateExpenseEvent(this.expense);

  @override
  List<Object?> get props => [expense];
}

class DeleteExpenseEvent extends ExpenseEvent {
  final int id;

  const DeleteExpenseEvent(this.id);

  @override
  List<Object?> get props => [id];
}

class FilterExpensesEvent extends ExpenseEvent {
  final FilterType filterType;
  final DateTimeRange? dateRange;
  final int? accountId;

  const FilterExpensesEvent(this.filterType, this.dateRange, {this.accountId});

  @override
  List<Object?> get props => [filterType, dateRange, accountId];
}

class RestoreExpenseEvent extends ExpenseEvent {
  final int id;

  const RestoreExpenseEvent(this.id);

  @override
  List<Object?> get props => [id];
}
