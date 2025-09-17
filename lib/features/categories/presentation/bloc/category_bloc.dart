import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:cash_notes/core/error/failures.dart';
import 'package:cash_notes/core/usecases/usecase.dart';
import '../../domain/entities/CategoryEntity.dart';
import '../../domain/usecases/add_category.dart';
import '../../domain/usecases/delete_category.dart';
import '../../domain/usecases/get_all_categories.dart';
import '../../domain/usecases/update_category.dart';
import './category_event.dart';
import './category_state.dart';

class CategoryBloc extends Bloc<CategoryEvent, CategoryState> {
  final GetAllCategories getAllCategories;
  final AddCategory addCategory;
  final UpdateCategory updateCategory;
  final DeleteCategory deleteCategory;
  final RefreshCategoryEvent refreshCategoryEvent;

  CategoryBloc(
      {required this.getAllCategories,
      required this.addCategory,
      required this.updateCategory,
      required this.deleteCategory,
      required this.refreshCategoryEvent})
      : super(CategoryInitial()) {
    on<LoadCategoriesEvent>(_onLoadCategories);
    on<AddCategoryEvent>(_onAddCategory);
    on<UpdateCategoryEvent>(_onUpdateCategory);
    on<DeleteCategoryEvent>(_onDeleteCategory);
    on<RefreshCategoryEvent>(_onRefreshCategories);
  }

  Future<void> _onLoadCategories(
      LoadCategoriesEvent event, Emitter<CategoryState> emit) async {
    emit(CategoryLoading());
    final failureOrCategories = await getAllCategories(NoParams());
    emit(failureOrCategories.fold(
      (failure) =>
          CategoryError(failure.message ?? 'Failed to load categories'),
      (categories) => CategoryLoaded(categories),
    ));
  }

  Future<void> _onAddCategory(
      AddCategoryEvent event, Emitter<CategoryState> emit) async {
    final failureOrSuccess =
        await addCategory(ObjectParams(object: event.category));
    if (failureOrSuccess.isRight()) {
      add(LoadCategoriesEvent()); // Reload categories after adding
    } else {
      emit(failureOrSuccess.fold(
        (failure) => CategoryError(failure.message ?? 'Failed to add category'),
        (_) => CategoryInitial(), // Should not happen if it's a left
      ));
    }
  }

  Future<void> _onUpdateCategory(
      UpdateCategoryEvent event, Emitter<CategoryState> emit) async {
    final failureOrSuccess =
        await updateCategory(ObjectParams(object: event.category));
    if (failureOrSuccess.isRight()) {
      add(LoadCategoriesEvent()); // Reload categories after updating
    } else {
      emit(failureOrSuccess.fold(
        (failure) =>
            CategoryError(failure.message ?? 'Failed to update category'),
        (_) => CategoryInitial(),
      ));
    }
  }

  Future<void> _onDeleteCategory(
      DeleteCategoryEvent event, Emitter<CategoryState> emit) async {
    final failureOrSuccess = await deleteCategory(Params(id: event.categoryId));
    if (failureOrSuccess.isRight()) {
      add(LoadCategoriesEvent()); // Reload categories after deleting
    } else {
      emit(failureOrSuccess.fold(
        (failure) =>
            CategoryError(failure.message ?? 'Failed to delete category'),
        (_) => CategoryInitial(),
      ));
    }
  }

  Future<void> _onRefreshCategories(
    RefreshCategoryEvent event,
    Emitter<CategoryState> emit,
  ) async {
    emit(CategoryLoading()); // shows loading spinner
    final failureOrCategories = await getAllCategories(NoParams());
    emit(failureOrCategories.fold(
      (failure) =>
          CategoryError(failure.message ?? 'Failed to refresh categories'),
      (categories) => CategoryLoaded(categories),
    ));
  }
}
