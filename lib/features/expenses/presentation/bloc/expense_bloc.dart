import 'package:bloc/bloc.dart';
import 'package:cash_notes/core/database/database_manager.dart';
import 'package:cash_notes/features/expenses/domain/entities/expense.dart';
import 'package:cash_notes/features/expenses/domain/usecases/add_expense.dart';
import 'package:cash_notes/features/expenses/domain/usecases/delete_expense.dart';
import 'package:cash_notes/features/expenses/domain/usecases/get_expenses.dart';
import 'package:cash_notes/features/expenses/domain/usecases/restore_expense.dart';
import 'package:cash_notes/features/expenses/domain/usecases/update_expense.dart';
import 'package:cash_notes/features/expenses/presentation/widgets/expense_filter_widget.dart';

import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

part 'expense_event.dart';
part 'expense_state.dart';

class ExpenseBloc extends Bloc<ExpenseEvent, ExpenseState> {
  final AddExpense addExpense;
  final DeleteExpense deleteExpense;
  final GetExpenses getExpenses;
  final UpdateExpense updateExpense;
  final RestoreExpense restoreExpense;
  final DatabaseManager databaseManager;

  ExpenseBloc({
    required this.addExpense,
    required this.deleteExpense,
    required this.getExpenses,
    required this.updateExpense,
    required this.restoreExpense,
  }) : databaseManager = DatabaseManager(),
       super(ExpenseInitial()) {
    on<LoadExpenses>(_onLoadExpenses);
    on<LoadExpensesByAccount>(_onLoadExpensesByAccount);
    on<LoadExpensesByDateRange>(_onLoadExpensesByDateRange);
    on<AddExpenseEvent>(_onAddExpenseEvent);
    on<UpdateExpenseEvent>(_onUpdateExpenseEvent);
    on<DeleteExpenseEvent>(_onDeleteExpenseEvent);
    on<FilterExpensesEvent>(_onFilterExpensesEvent);
    on<RestoreExpenseEvent>(_onRestoreExpenseEvent);
  }

  Future<void> _onLoadExpenses(
      LoadExpenses event, Emitter<ExpenseState> emit) async {
    emit(ExpenseLoading());
    try {
      final expenses = await getExpenses();
      expenses.sort((a, b) => b.date.compareTo(a.date)); // Sort descending
      emit(ExpenseLoaded(expenses));
    } catch (e) {
      emit(ExpenseError(e.toString()));
    }
  }

  Future<void> _onAddExpenseEvent(
      AddExpenseEvent event, Emitter<ExpenseState> emit) async {
    try {
      await addExpense(event.expense);
      final expenses = await getExpenses();
      expenses.sort((a, b) => b.date.compareTo(a.date)); // Sort descending
      emit(ExpenseLoaded(expenses));
    } catch (e) {
      emit(ExpenseError(e.toString()));
    }
  }

  Future<void> _onUpdateExpenseEvent(
      UpdateExpenseEvent event, Emitter<ExpenseState> emit) async {
    try {
      await updateExpense(event.expense);
      final expenses = await getExpenses();
      expenses.sort((a, b) => b.date.compareTo(a.date)); // Sort descending
      emit(ExpenseLoaded(expenses));
    } catch (e) {
      emit(ExpenseError(e.toString()));
    }
  }

  Future<void> _onDeleteExpenseEvent(
      DeleteExpenseEvent event, Emitter<ExpenseState> emit) async {
    try {
      final result = await deleteExpense(event.id);
      if (result > 0) {
        final expenses = await getExpenses();
        expenses.sort((a, b) => b.date.compareTo(a.date)); // Sort descending
        emit(ExpenseLoaded(expenses));
      } else {
        emit(const ExpenseError('Failed to delete expense'));
      }
    } catch (e) {
      emit(ExpenseError(e.toString()));
    }
  }

  Future<void> _onLoadExpensesByAccount(
      LoadExpensesByAccount event, Emitter<ExpenseState> emit) async {
    emit(ExpenseLoading());
    try {
      final expenses =
          await DatabaseManager().expensesDatabaseHelper.readExpensesByAccount(event.accountId);
      expenses.sort((a, b) => b.date.compareTo(a.date)); // Sort descending
      emit(ExpenseLoaded(expenses));
    } catch (e) {
      emit(ExpenseError(e.toString()));
    }
  }

  Future<void> _onLoadExpensesByDateRange(
      LoadExpensesByDateRange event, Emitter<ExpenseState> emit) async {
    emit(ExpenseLoading());
    try {
      final expenses = await DatabaseManager().expensesDatabaseHelper.readExpensesByDateRange(
          event.startDate, event.endDate,
          accountId: event.accountId);
      expenses.sort((a, b) => b.date.compareTo(a.date)); // Sort descending
      emit(ExpenseLoaded(expenses));
    } catch (e) {
      emit(ExpenseError(e.toString()));
    }
  }

  Future<void> _onFilterExpensesEvent(
      FilterExpensesEvent event, Emitter<ExpenseState> emit) async {
    try {
      List<Expense> expenses;
      if (event.accountId != null) {
        expenses = await DatabaseManager().expensesDatabaseHelper
            .readExpensesByAccount(event.accountId!);
      } else {
        expenses = await getExpenses();
      }
      final filteredExpenses =
          _filterExpensesByType(expenses, event.filterType, event.dateRange);
      filteredExpenses
          .sort((a, b) => b.date.compareTo(a.date)); // Sort descending
      emit(ExpenseLoaded(filteredExpenses));
    } catch (e) {
      emit(ExpenseError(e.toString()));
    }
  }

  Future<void> _onRestoreExpenseEvent(
      RestoreExpenseEvent event, Emitter<ExpenseState> emit) async {
    try {
      final result = await DatabaseManager().expensesDatabaseHelper.restoreExpense(event.id);
      if (result > 0) {
        final expenses = await getExpenses();
        expenses.sort((a, b) => b.date.compareTo(a.date)); // Sort descending
        emit(ExpenseLoaded(expenses));
      } else {
        emit(const ExpenseError('Failed to restore expense'));
      }
    } catch (e) {
      emit(ExpenseError(e.toString()));
    }
  }

  List<Expense> _filterExpensesByType(
      List<Expense> expenses, FilterType filterType, DateTimeRange? dateRange) {
    final now = DateTime.now();
    switch (filterType) {
      case FilterType.day:
        return expenses.where((e) => _isSameDay(e.date, now)).toList();
      case FilterType.week:
        final weekStart = now.subtract(Duration(days: now.weekday - 1));
        return expenses
            .where((e) =>
                e.date.isAfter(weekStart.subtract(const Duration(days: 1))))
            .toList();
      case FilterType.month:
        return expenses
            .where((e) => e.date.month == now.month && e.date.year == now.year)
            .toList();
      case FilterType.year:
        return expenses.where((e) => e.date.year == now.year).toList();
      case FilterType.custom:
        if (dateRange != null) {
          return expenses
              .where((e) =>
                  e.date.isAfter(
                      dateRange.start.subtract(const Duration(days: 1))) &&
                  e.date.isBefore(dateRange.end.add(const Duration(days: 1))))
              .toList();
        }
        return expenses;
      default:
        return expenses;
    }
  }

  bool _isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
        date1.month == date2.month &&
        date1.day == date2.day;
  }
}
