import 'package:cash_notes/core/database/database_helper.dart';
import 'package:cash_notes/core/localization/app_localizations.dart';
import 'package:cash_notes/core/services/settings_service.dart';
import 'package:cash_notes/core/theme/theme_cubit.dart';
import 'package:cash_notes/core/bloc/settings/settings_bloc.dart';
import 'package:cash_notes/core/bloc/settings/settings_event.dart';
import 'package:cash_notes/features/categories/data/repositories/category_repository_impl.dart';
import 'package:cash_notes/features/categories/domain/usecases/add_category.dart';
import 'package:cash_notes/features/categories/domain/usecases/delete_category.dart';
import 'package:cash_notes/features/categories/domain/usecases/get_all_categories.dart';
import 'package:cash_notes/features/categories/domain/usecases/update_category.dart';
import 'package:cash_notes/features/categories/presentation/bloc/category_bloc.dart';
import 'package:cash_notes/features/categories/presentation/bloc/category_event.dart';
import 'package:cash_notes/features/expenses/data/repositories/expense_repository_impl.dart';
import 'package:cash_notes/features/expenses/domain/usecases/add_expense.dart';
import 'package:cash_notes/features/expenses/domain/usecases/delete_expense.dart';
import 'package:cash_notes/features/expenses/domain/usecases/get_expenses.dart';
import 'package:cash_notes/features/expenses/domain/usecases/update_expense.dart';
import 'package:cash_notes/features/expenses/presentation/bloc/expense_bloc.dart';
import 'package:cash_notes/features/income/data/repositories/income_repository_impl.dart';
import 'package:cash_notes/features/income/domain/usecases/add_income.dart';
import 'package:cash_notes/features/income/domain/usecases/delete_income.dart';
import 'package:cash_notes/features/income/domain/usecases/get_all_incomes.dart';
import 'package:cash_notes/features/income/domain/usecases/update_income.dart';
import 'package:cash_notes/features/income/presentation/bloc/income_bloc.dart';
import 'package:cash_notes/features/welcome/presentation/screens/welcome_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await DatabaseHelper.instance.database;
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final expenseRepository =
        ExpenseRepositoryImpl(databaseHelper: DatabaseHelper.instance);
    final categoryRepository =
        CategoryRepositoryImpl(databaseHelper: DatabaseHelper.instance);
    final incomeRepository =
        IncomeRepositoryImpl(databaseHelper: DatabaseHelper.instance);

    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => ExpenseBloc(
            addExpense: AddExpense(expenseRepository),
            deleteExpense: DeleteExpense(expenseRepository),
            getExpenses: GetExpenses(expenseRepository),
            updateExpense: UpdateExpense(expenseRepository),
          )..add(LoadExpenses()),
        ),
        BlocProvider(
          create: (context) => CategoryBloc(
            addCategory: AddCategory(categoryRepository),
            deleteCategory: DeleteCategory(categoryRepository),
            getAllCategories: GetAllCategories(categoryRepository),
            updateCategory: UpdateCategory(categoryRepository),
            refreshCategoryEvent: RefreshCategoryEvent(),
          ),
        ),
        BlocProvider(
          create: (context) => IncomeBloc(
            addIncome: AddIncome(incomeRepository),
            deleteIncome: DeleteIncome(incomeRepository),
            getAllIncomes: GetAllIncomes(incomeRepository),
            updateIncome: UpdateIncome(incomeRepository),
          ),
        ),
        BlocProvider(
          create: (context) => ThemeCubit(),
        ),
        BlocProvider(
          create: (context) => SettingsBloc()..add(LoadSettings()),
        ),
      ],
      child: BlocBuilder<ThemeCubit, ThemeMode>(
        builder: (context, themeMode) {
          return FutureBuilder<String>(
            future: SettingsService.getLanguage(),
            builder: (context, snapshot) {
              final languageCode = snapshot.data ?? 'en';
              return MaterialApp(
                title: 'Cash Notes',
                debugShowCheckedModeBanner: false,
                theme: ThemeData(
                  brightness: Brightness.light,
                  colorScheme: ColorScheme.fromSeed(
                    seedColor: Colors.teal,
                    brightness: Brightness.light,
                    primary: Colors.teal,
                    secondary: Colors.blue,
                    tertiary: Colors.green,
                    error: Colors.red,
                    surface: Colors.grey.shade50,
                    onSurface: Colors.grey.shade900,
                  ),
                  useMaterial3: true,
                  cardTheme: CardThemeData(
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                    color: Colors.white,
                    shadowColor: Colors.black.withValues(alpha: 0.1),
                  ),
                  appBarTheme: const AppBarTheme(
                    centerTitle: true,
                    elevation: 0,
                    scrolledUnderElevation: 0,
                    backgroundColor: Colors.transparent,
                  ),
                  inputDecorationTheme: InputDecorationTheme(
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                    filled: true,
                    fillColor: Colors.grey.shade50,
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 16),
                  ),
                  elevatedButtonTheme: ElevatedButtonThemeData(
                    style: ElevatedButton.styleFrom(
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 24, vertical: 16),
                    ),
                  ),
                  floatingActionButtonTheme:
                      const FloatingActionButtonThemeData(
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.all(Radius.circular(16))),
                  ),
                ),
                darkTheme: ThemeData(
                  brightness: Brightness.dark,
                  colorScheme: ColorScheme.fromSeed(
                    seedColor: Colors.teal,
                    brightness: Brightness.dark,
                    primary: Colors.teal.shade300,
                    secondary: Colors.blue.shade300,
                    tertiary: Colors.green.shade300,
                    error: Colors.red.shade300,
                    surface: Colors.grey.shade900,
                    onSurface: Colors.grey.shade100,
                  ),
                  useMaterial3: true,
                  cardTheme: CardThemeData(
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                    color: Colors.grey.shade900,
                    shadowColor: Colors.black.withValues(alpha: 0.3),
                  ),
                  appBarTheme: const AppBarTheme(
                    centerTitle: true,
                    elevation: 0,
                    scrolledUnderElevation: 0,
                    backgroundColor: Colors.transparent,
                  ),
                  inputDecorationTheme: InputDecorationTheme(
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                    filled: true,
                    fillColor: Colors.grey.shade800,
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 16),
                  ),
                  elevatedButtonTheme: ElevatedButtonThemeData(
                    style: ElevatedButton.styleFrom(
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 24, vertical: 16),
                    ),
                  ),
                  floatingActionButtonTheme:
                      const FloatingActionButtonThemeData(
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.all(Radius.circular(16))),
                  ),
                ),
                themeMode: themeMode,
                locale: Locale(languageCode),
                localizationsDelegates: const [
                  AppLocalizations.delegate,
                  GlobalMaterialLocalizations.delegate,
                  GlobalWidgetsLocalizations.delegate,
                  GlobalCupertinoLocalizations.delegate,
                ],
                supportedLocales: AppLocalizations.supportedLocales,
                home: const WelcomeScreen(),
              );
            },
          );
        },
      ),
    );
  }
}
