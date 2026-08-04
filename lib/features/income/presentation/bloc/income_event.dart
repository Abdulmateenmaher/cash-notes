import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

import '../../domain/entities/income_entity.dart';
// Import FilterType enum from shared location
import 'package:cash_notes/core/constants/filter_types.dart';

abstract class IncomeEvent extends Equatable {
  const IncomeEvent();

  @override
  List<Object?> get props => [];
}

class LoadIncomesEvent extends IncomeEvent {
  final int? accountId;

  const LoadIncomesEvent({this.accountId});

  @override
  List<Object?> get props => [accountId];
}

class AddIncomeEvent extends IncomeEvent {
  final IncomeEntity income;

  const AddIncomeEvent(this.income);

  @override
  List<Object?> get props => [income];
}

class UpdateIncomeEvent extends IncomeEvent {
  final IncomeEntity income;

  const UpdateIncomeEvent(this.income);

  @override
  List<Object?> get props => [income];
}

class DeleteIncomeEvent extends IncomeEvent {
  final int incomeId;

  const DeleteIncomeEvent(this.incomeId);

  @override
  List<Object?> get props => [incomeId];
}

class DeleteMultipleIncomesEvent extends IncomeEvent {
  final List<int> incomeIds;

  const DeleteMultipleIncomesEvent(this.incomeIds);

  @override
 List<Object?> get props => [incomeIds];
}

class FilterIncomesEvent extends IncomeEvent {
  final FilterType filterType;
  final DateTimeRange? dateRange;
  final int? accountId;

  const FilterIncomesEvent(this.filterType, this.dateRange, {this.accountId});

  @override
  List<Object?> get props => [filterType, dateRange, accountId];
}
