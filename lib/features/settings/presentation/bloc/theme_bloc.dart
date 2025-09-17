import 'package:cash_notes/features/settings/domain/usecases/get_theme_mode.dart';
import 'package:cash_notes/features/settings/domain/usecases/set_theme_mode.dart';
import 'theme_event.dart';
import 'theme_state.dart';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/material.dart';

class ThemeBloc extends Bloc<ThemeEvent, ThemeState> {
  final GetThemeMode getThemeMode;
  final SetThemeMode setThemeMode;

  ThemeBloc({
    required this.getThemeMode,
    required this.setThemeMode,
  }) : super(const ThemeInitial(ThemeMode.system)) {
    on<GetCurrentTheme>(_onGetCurrentTheme);
    on<ThemeChanged>(_onThemeChanged);
  }

  Future<void> _onGetCurrentTheme(
    GetCurrentTheme event,
    Emitter<ThemeState> emit,
  ) async {
    final themeMode = await getThemeMode();
    emit(ThemeLoaded(themeMode));
  }

  Future<void> _onThemeChanged(
    ThemeChanged event,
    Emitter<ThemeState> emit,
  ) async {
    await setThemeMode(event.themeMode);
    emit(ThemeLoaded(event.themeMode));
  }
}
