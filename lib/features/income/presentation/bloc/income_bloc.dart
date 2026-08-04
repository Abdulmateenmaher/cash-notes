import 'package:cash_notes/core/constants/filter_types.dart';
import 'package:cash_notes/core/usecases/usecase.dart';
import 'package:cash_notes/features/income/domain/entities/income_entity.dart';
import 'package:cash_notes/features/income/domain/usecases/add_income.dart';
import 'package:cash_notes/features/income/domain/usecases/delete_income.dart';
import 'package:cash_notes/features/income/domain/usecases/delete_multiple_incomes.dart';
import 'package:cash_notes/features/income/domain/usecases/get_all_incomes.dart';
import 'package:cash_notes/features/income/domain/usecases/update_income.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/material.dart';

import './income_event.dart';
import './income_state.dart';

class IncomeBloc extends Bloc<IncomeEvent, IncomeState> {
  final GetAllIncomes getAllIncomes;
  final AddIncome addIncome;
  final UpdateIncome updateIncome;
  final DeleteIncome deleteIncome;
  final DeleteMultipleIncomes deleteMultipleIncomes;
  
  int? _lastAccountId;

  IncomeBloc({
    required this.getAllIncomes,
    required this.addIncome,
    required this.updateIncome,
    required this.deleteIncome,
    required this.deleteMultipleIncomes,
  }) : super(IncomeInitial()) {
    on<LoadIncomesEvent>(_onLoadIncomes);
    on<AddIncomeEvent>(_onAddIncome);
    on<UpdateIncomeEvent>(_onUpdateIncome);
    on<DeleteIncomeEvent>(_onDeleteIncome);
    on<DeleteMultipleIncomesEvent>(_onDeleteMultipleIncomes);
    on<FilterIncomesEvent>(_onFilterIncomes);
  }

  Future<void> _onLoadIncomes(
      LoadIncomesEvent event, Emitter<IncomeState> emit) async {
    _lastAccountId = event.accountId;
    emit(IncomeLoading());
    final failureOrIncomes = await getAllIncomes(GetIncomesParams(accountId: event.accountId));
    emit(failureOrIncomes.fold(
      (failure) => const IncomeError('Failed to load incomes'),
      (incomes) {
        incomes.sort((a, b) => b.date.compareTo(a.date)); // Sort descending
        return IncomeLoaded(incomes);
      },
    ));
  }

  Future<void> _onAddIncome(
      AddIncomeEvent event, Emitter<IncomeState> emit) async {
    final failureOrSuccess =
        await addIncome(ObjectParams(object: event.income));
    if (failureOrSuccess.isRight()) {
      add(LoadIncomesEvent(accountId: _lastAccountId)); // Reload incomes after adding with same filter
    } else {
      emit(failureOrSuccess.fold(
        (failure) => const IncomeError('Failed to add income'),
        (_) => IncomeInitial(), // Should not happen if it's a left
      ));
    }
  }

  Future<void> _onUpdateIncome(
      UpdateIncomeEvent event, Emitter<IncomeState> emit) async {
    final failureOrSuccess =
        await updateIncome(ObjectParams(object: event.income));
    if (failureOrSuccess.isRight()) {
      add(LoadIncomesEvent(accountId: _lastAccountId)); // Reload incomes after updating with same filter
    } else {
      emit(failureOrSuccess.fold(
        (failure) => const IncomeError('Failed to update income'),
        (_) => IncomeInitial(),
      ));
    }
  }

  Future<void> _onDeleteIncome(
      DeleteIncomeEvent event, Emitter<IncomeState> emit) async {
    final failureOrSuccess = await deleteIncome(Params(id: event.incomeId));
    if (failureOrSuccess.isRight()) {
      add(LoadIncomesEvent(accountId: _lastAccountId)); // Reload incomes after deleting with same filter
    } else {
      emit(failureOrSuccess.fold(
        (failure) => const IncomeError('Failed to delete income'),
        (_) => IncomeInitial(),
      ));
    }
  }

  Future<void> _onDeleteMultipleIncomes(
      DeleteMultipleIncomesEvent event, Emitter<IncomeState> emit) async {
    final failureOrSuccess = await deleteMultipleIncomes(event.incomeIds);
    if (failureOrSuccess.isRight()) {
      add(LoadIncomesEvent(accountId: _lastAccountId)); // Reload incomes after deleting with same filter
    } else {
      emit(failureOrSuccess.fold(
        (failure) => const IncomeError('Failed to delete multiple incomes'),
        (_) => IncomeInitial(),
      ));
    }
  }

  Future<void> _onFilterIncomes(
      FilterIncomesEvent event, Emitter<IncomeState> emit) async {
    _lastAccountId = event.accountId;
    emit(IncomeLoading());
    
    final failureOrIncomes = await getAllIncomes(GetIncomesParams(accountId: event.accountId));
    
    if (failureOrIncomes.isLeft()) {
      emit(const IncomeError('Failed to load incomes'));
    } else {
      final incomes = failureOrIncomes.getOrElse(() => []);
      final filteredIncomes = _filterIncomesByType(incomes, event.filterType, event.dateRange);
      filteredIncomes.sort((a, b) => b.date.compareTo(a.date)); // Sort descending
      emit(IncomeLoaded(filteredIncomes));
    }
  }

  List<IncomeEntity> _filterIncomesByType(
      List<IncomeEntity> incomes, FilterType filterType, DateTimeRange? dateRange) {
    final now = DateTime.now();
    switch (filterType) {
      case FilterType.day:
        return incomes.where((e) => _isSameDay(e.date, now)).toList();
      case FilterType.week:
        final weekStart = now.subtract(Duration(days: now.weekday - 1));
        final weekEnd = weekStart.add(const Duration(days: 7));
        return incomes
            .where((e) => e.date.isAfter(weekStart) && e.date.isBefore(weekEnd))
            .toList();
      case FilterType.month:
        return incomes
            .where((e) => e.date.year == now.year && e.date.month == now.month)
            .toList();
      case FilterType.year:
        return incomes.where((e) => e.date.year == now.year).toList();
      case FilterType.custom:
        if (dateRange != null) {
          return incomes
              .where((e) => e.date.isAfter(dateRange.start) && e.date.isBefore(dateRange.end))
              .toList();
        }
        return incomes;
      case FilterType.all:
        return incomes;
    }
  }

  bool _isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
        date1.month == date2.month &&
        date1.day == date2.day;
  }
}
