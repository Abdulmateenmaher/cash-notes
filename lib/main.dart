import 'package:cash_notes/core/database/database_manager.dart';
import 'package:cash_notes/core/localization/app_localizations.dart';
import 'package:cash_notes/core/services/settings_service.dart';
import 'package:cash_notes/core/theme/theme_cubit.dart';
import 'package:cash_notes/core/theme/app_theme.dart';
import 'package:cash_notes/core/bloc/settings/settings_bloc.dart';
import 'package:cash_notes/core/bloc/settings/settings_event.dart';
import 'package:cash_notes/features/categories/data/repositories/category_repository_impl.dart';
import 'package:cash_notes/features/categories/domain/usecases/add_category.dart';
import 'package:cash_notes/features/categories/domain/usecases/delete_category.dart';
import 'package:cash_notes/features/categories/domain/usecases/get_all_categories.dart';
import 'package:cash_notes/features/categories/domain/usecases/update_category.dart';
import 'package:cash_notes/features/categories/presentation/bloc/category_bloc.dart';
import 'package:cash_notes/features/categories/presentation/bloc/category_event.dart';
import 'package:cash_notes/features/contacts/data/repositories/contact_repository_impl.dart';
import 'package:cash_notes/features/contacts/domain/usecases/add_contact.dart';
import 'package:cash_notes/features/contacts/domain/usecases/credit_contact.dart';
import 'package:cash_notes/features/contacts/domain/usecases/debit_contact.dart';
import 'package:cash_notes/features/contacts/domain/usecases/delete_contact.dart';
import 'package:cash_notes/features/contacts/domain/usecases/get_all_contacts.dart';
import 'package:cash_notes/features/contacts/domain/usecases/get_contact_transactions.dart';
import 'package:cash_notes/features/contacts/domain/usecases/restore_contact.dart';
import 'package:cash_notes/features/contacts/domain/usecases/update_contact.dart';
import 'package:cash_notes/features/contacts/domain/usecases/update_contact_image.dart';
import 'package:cash_notes/features/contacts/domain/usecases/update_contact_transaction.dart';
import 'package:cash_notes/features/contacts/domain/usecases/update_contact_transaction_image.dart';
import 'package:cash_notes/features/contacts/domain/usecases/delete_contact_transaction.dart';
import 'package:cash_notes/features/contacts/presentation/bloc/contact_bloc.dart';
import 'package:cash_notes/features/contacts/presentation/bloc/contact_event.dart';
import 'package:cash_notes/features/expenses/data/repositories/expense_repository_impl.dart';
import 'package:cash_notes/features/expenses/domain/usecases/add_expense.dart';
import 'package:cash_notes/features/expenses/domain/usecases/delete_expense.dart';
import 'package:cash_notes/features/expenses/domain/usecases/get_expenses.dart';
import 'package:cash_notes/features/expenses/domain/usecases/update_expense.dart';
import 'package:cash_notes/features/expenses/domain/usecases/restore_expense.dart';
import 'package:cash_notes/features/expenses/presentation/bloc/expense_bloc.dart';
import 'package:cash_notes/features/income/data/repositories/income_repository_impl.dart';
import 'package:cash_notes/features/income/domain/usecases/add_income.dart';
import 'package:cash_notes/features/income/domain/usecases/delete_income.dart';
import 'package:cash_notes/features/income/domain/usecases/delete_multiple_incomes.dart';
import 'package:cash_notes/features/income/domain/usecases/get_all_incomes.dart';
import 'package:cash_notes/features/income/domain/usecases/update_income.dart';
import 'package:cash_notes/features/income/presentation/bloc/income_bloc.dart';
import 'package:cash_notes/features/welcome/presentation/screens/welcome_screen.dart';
import 'package:cash_notes/features/settings/presentation/screens/settings_screen.dart';
import 'package:cash_notes/core/services/enterprise_security_service.dart';
import 'package:cash_notes/core/services/app_lifecycle_manager.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Force clear database before initializing to ensure fresh start
  final databaseManager = DatabaseManager();
  try {
    await databaseManager.initialize();
  } catch (e) {
    print('Database initialization error on first try: $e');
    // Close and delete the database to start fresh
    try {
      await databaseManager.close();
    } catch (closeError) {
      print('Error during close: $closeError');
    }
    
    try {
      await databaseManager.deleteDatabase();
      print('Database cleared successfully, retrying initialization...');
    } catch (deleteError) {
      print('Error during delete: $deleteError');
    }
    
    // Re-initialize after clearing
    await databaseManager.initialize();
  }
  
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  MainAppState createState() => MainAppState();
}

class MainAppState extends State<MyApp> {
  Locale _locale = const Locale('en');
  final EnterpriseSecurityService _securityService = EnterpriseSecurityService();
  late AppLifecycleManager _lifecycleManager;

  @override
  void initState() {
    super.initState();
    _loadLocale();
    _initializeSecurityServices();
  }

  Future<void> _loadLocale() async {
    final languageCode = await SettingsService.getLanguage();
    setState(() {
      _locale = Locale(languageCode);
    });
  }

  Future<void> _initializeSecurityServices() async {
    await _securityService.initialize();
    _lifecycleManager = AppLifecycleManager();
  }

  void setLocale(Locale locale) {
    setState(() {
      _locale = locale;
    });
  }

  @override
  void dispose() {
    _lifecycleManager.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) {
            final expenseRepository = ExpenseRepositoryImpl(
                databaseHelper: DatabaseManager().expensesDatabaseHelper);
            return ExpenseBloc(
              addExpense: AddExpense(expenseRepository),
              deleteExpense: DeleteExpense(expenseRepository),
              getExpenses: GetExpenses(expenseRepository),
              updateExpense: UpdateExpense(expenseRepository),
              restoreExpense: RestoreExpense(expenseRepository),
            )..add(LoadExpenses());
          },
        ),
        BlocProvider(
          create: (context) {
            final categoryRepository = CategoryRepositoryImpl(
                databaseHelper: DatabaseManager().categoriesDatabaseHelper);
            return CategoryBloc(
              addCategory: AddCategory(categoryRepository),
              deleteCategory: DeleteCategory(categoryRepository),
              getAllCategories: GetAllCategories(categoryRepository),
              updateCategory: UpdateCategory(categoryRepository),
              refreshCategoryEvent: RefreshCategoryEvent(),
            )..add(LoadCategoriesEvent());
          },
        ),
        BlocProvider(
          create: (context) {
            final incomeRepository = IncomeRepositoryImpl(
                databaseHelper: DatabaseManager().incomeDatabaseHelper);
            return IncomeBloc(
              addIncome: AddIncome(incomeRepository),
              deleteIncome: DeleteIncome(incomeRepository),
              deleteMultipleIncomes: DeleteMultipleIncomes(incomeRepository),
              getAllIncomes: GetAllIncomes(incomeRepository),
              updateIncome: UpdateIncome(incomeRepository),
            );
          },
        ),
        BlocProvider(
          create: (context) => ThemeCubit(),
        ),
        BlocProvider(
          create: (context) => SettingsBloc()..add(LoadSettings()),
        ),
        BlocProvider(
          create: (context) {
            final contactRepository = ContactRepositoryImpl(
                databaseHelper: DatabaseManager().contactsDatabaseHelper);
            return ContactBloc(
              addContact: AddContact(contactRepository),
              deleteContact: DeleteContact(contactRepository),
              getAllContacts: GetAllContacts(contactRepository),
              updateContact: UpdateContact(contactRepository),
              updateContactImage: UpdateContactImage(contactRepository),
              updateContactTransactionImage: UpdateContactTransactionImage(contactRepository),
              restoreContact: RestoreContact(contactRepository),
              creditContact: CreditContact(contactRepository),
              debitContact: DebitContact(contactRepository),
              getContactTransactions: GetContactTransactions(contactRepository),
              deleteContactTransaction: DeleteContactTransaction(contactRepository),
              updateContactTransaction: UpdateContactTransaction(contactRepository),
            )..add(LoadContactsEvent());
          },
        ),
      ],
      child: BlocBuilder<ThemeCubit, ThemeMode>(
        builder: (context, themeMode) {
          return MaterialApp(
            title: 'Cash Notes',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeMode,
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
            home: WelcomeScreen(setLocale: setLocale),
            onGenerateRoute: (settings) {
              // Pass setLocale callback to all screens that need it
              if (settings.name == '/settings') {
                return MaterialPageRoute(
                  builder: (context) => SettingsScreen(onLanguageChanged: setLocale),
                );
              }
              return null;
            },
          );
        },
      ),
    );
  }
}
