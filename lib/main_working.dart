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
import 'features/expenses/domain/usecases/restore_expense.dart';
import 'features/expenses/data/repositories/expense_repository_impl.dart';
import 'core/database/database_manager.dart';
import 'core/services/settings_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final databaseManager = DatabaseManager();
  await databaseManager.initialize();
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  MainAppState createState() => MainAppState();
}

class MainAppState extends State<MyApp> {
  Locale _locale = const Locale('en');

  @override
  void initState() {
    super.initState();
    _loadLocale();
  }

  Future<void> _loadLocale() async {
    final languageCode = await SettingsService.getLanguage();
    setState(() {
      _locale = Locale(languageCode);
    });
  }

  void setLocale(Locale locale) {
    setState(() {
      _locale = locale;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<ExpenseBloc>(
          create: (context) {
            final repository = ExpenseRepositoryImpl(
                databaseHelper: DatabaseManager().expensesDatabaseHelper);
            return ExpenseBloc(
              addExpense: AddExpense(repository),
              deleteExpense: DeleteExpense(repository),
              getExpenses: GetExpenses(repository),
              updateExpense: UpdateExpense(repository),
              restoreExpense: RestoreExpense(repository),
            );
          },
        ),
      ],
      child: MaterialApp(
        title: 'Cash Notes',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          brightness: Brightness.light,
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.teal,
            brightness: Brightness.light,
          ),
          useMaterial3: true,
        ),
        darkTheme: ThemeData(
          brightness: Brightness.dark,
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.teal,
            brightness: Brightness.dark,
          ),
          useMaterial3: true,
        ),
        locale: _locale,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) {
          // Set text direction based on locale
          final localization = AppLocalizations.of(context);
          return Directionality(
            textDirection: localization?.textDirection ?? TextDirection.ltr,
            child: child!,
          );
        },
        home: HomeScreen(setLocale: setLocale),
      ),
    );
  }
}