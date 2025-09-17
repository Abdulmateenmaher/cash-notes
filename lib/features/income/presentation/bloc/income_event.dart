import 'package:equatable/equatable.dart';

import '../../domain/entities/income_entity.dart';

abstract class IncomeEvent extends Equatable {
  const IncomeEvent();

  @override
  List<Object> get props => [];
}

class LoadIncomesEvent extends IncomeEvent {}

class AddIncomeEvent extends IncomeEvent {
  final IncomeEntity income;

  const AddIncomeEvent(this.income);

  @override
  List<Object> get props => [income];
}

class UpdateIncomeEvent extends IncomeEvent {
  final IncomeEntity income;

  const UpdateIncomeEvent(this.income);

  @override
  List<Object> get props => [income];
}

class DeleteIncomeEvent extends IncomeEvent {
  final int incomeId;

  const DeleteIncomeEvent(this.incomeId);

  @override
  List<Object> get props => [incomeId];
}
