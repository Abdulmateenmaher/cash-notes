import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'core/localization/app_localizations.dart';
import 'features/home/presentation/screens/home_screen.dart';
import 'features/expenses/presentation/bloc/expense_bloc.dart';
import 'features/expenses/domain/usecases/get_expenses.dart';
import 'features/expenses/domain/usecases/add_expense.dart';
import 'features/expenses/domain/usecases/update_expense.dart';
import 'features/expenses/domain/usecases/delete_expense.dart';
import 'features/expenses/data/repositories/expense_repository_impl.dart';
import 'core/database/database_helper.dart';
void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<ExpenseBloc>(
          create: (context) {
            final repository = ExpenseRepositoryImpl(databaseHelper: DatabaseHelper.instance);
            return ExpenseBloc(
              addExpense: AddExpense(repository),
              deleteExpense: DeleteExpense(repository),
              getExpenses: GetExpenses(repository),
              updateExpense: UpdateExpense(repository),
            );
          },
        ),
      ],
      child: MaterialApp(
        title: 'Cache Note',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          brightness: Brightness.light,
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.teal,
            brightness: Brightness.light,
          ),
          useMaterial3: true,
        ),
        locale: const Locale('en'),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: const HomeScreen(),
      ),
    );
  }
}