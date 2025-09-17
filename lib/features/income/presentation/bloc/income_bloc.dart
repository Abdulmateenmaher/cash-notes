import 'package:cash_notes/core/usecases/usecase.dart';
import 'package:cash_notes/features/income/domain/usecases/add_income.dart';
import 'package:cash_notes/features/income/domain/usecases/delete_income.dart';
import 'package:cash_notes/features/income/domain/usecases/get_all_incomes.dart';
import 'package:cash_notes/features/income/domain/usecases/update_income.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import './income_event.dart';
import './income_state.dart';

class IncomeBloc extends Bloc<IncomeEvent, IncomeState> {
  final GetAllIncomes getAllIncomes;
  final AddIncome addIncome;
  final UpdateIncome updateIncome;
  final DeleteIncome deleteIncome;

  IncomeBloc({
    required this.getAllIncomes,
    required this.addIncome,
    required this.updateIncome,
    required this.deleteIncome,
  }) : super(IncomeInitial()) {
    on<LoadIncomesEvent>(_onLoadIncomes);
    on<AddIncomeEvent>(_onAddIncome);
    on<UpdateIncomeEvent>(_onUpdateIncome);
    on<DeleteIncomeEvent>(_onDeleteIncome);
  }

  Future<void> _onLoadIncomes(
      LoadIncomesEvent event, Emitter<IncomeState> emit) async {
    emit(IncomeLoading());
    final failureOrIncomes = await getAllIncomes(NoParams());
    emit(failureOrIncomes.fold(
      (failure) => IncomeError('Failed to load incomes'),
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
      add(LoadIncomesEvent()); // Reload incomes after adding
    } else {
      emit(failureOrSuccess.fold(
        (failure) => IncomeError('Failed to add income'),
        (_) => IncomeInitial(), // Should not happen if it's a left
      ));
    }
  }

  Future<void> _onUpdateIncome(
      UpdateIncomeEvent event, Emitter<IncomeState> emit) async {
    final failureOrSuccess =
        await updateIncome(ObjectParams(object: event.income));
    if (failureOrSuccess.isRight()) {
      add(LoadIncomesEvent()); // Reload incomes after updating
    } else {
      emit(failureOrSuccess.fold(
        (failure) => IncomeError('Failed to update income'),
        (_) => IncomeInitial(),
      ));
    }
  }

  Future<void> _onDeleteIncome(
      DeleteIncomeEvent event, Emitter<IncomeState> emit) async {
    final failureOrSuccess = await deleteIncome(Params(id: event.incomeId));
    if (failureOrSuccess.isRight()) {
      add(LoadIncomesEvent()); // Reload incomes after deleting
    } else {
      emit(failureOrSuccess.fold(
        (failure) => IncomeError('Failed to delete income'),
        (_) => IncomeInitial(),
      ));
    }
  }
}
