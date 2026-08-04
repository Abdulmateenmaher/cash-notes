# Cash Notes — Project Instruction Manual

> **⚠️ AGENT INSTRUCTION**: When you make any change to the codebase — whether adding a new feature, modifying existing logic, renaming files, updating dependencies, or changing the database schema — you **must** update the relevant sections of this `INSTRUCTION.md` file to keep it accurate and current. An outdated instruction file misleads future agents and causes inconsistencies. first read well the changes and try To update all edits in file at once. Treat this file as a living document that evolves with the codebase.

---

## 1. Project Overview

**Cash Notes** is a personal finance companion Flutter application for tracking expenses and managing income. It is a cross-platform mobile app (Android, iOS, Windows, Linux, macOS) built with Flutter and Dart. The app supports three languages (English, Dari/Persian, Pashto), RTL/LTR text direction, dark/light themes, and a 3D-enhanced visual design system.

- **Version**: 1.2.0+1
- **Dart SDK**: >=3.3.0 <4.0.0
- **Framework**: Flutter with Material 3
- **Primary Language**: Dart
- **Build System**: Gradle (Android), Xcode (iOS/macOS), CMake (Windows/Linux)

---

## 2. Technology Stack & Key Dependencies

| Package | Purpose |
|---------|---------|
| `flutter_bloc` / `bloc` | State management (BLoC pattern) |
| `sqflite` | SQLite local database |
| `equatable` | Value equality for entities/params |
| `dartz` | Either monad for error handling (`Either<Failure, T>`) |
| `get_it` | Dependency injection (service locator) |
| `path` / `path_provider` | File system paths |
| `intl` | Internationalization support |
| `shamsi_date` | Shamsi (Solar/Hijri) calendar conversion |
| `hijri` | Hijri (Lunar) calendar conversion |
| `pdf` | PDF export generation |
| `file_picker` | File/directory picker for folder selection |
| `url_launcher` | Open PDF in system viewer |
| `excel` | Excel (.xlsx) export generation |
| `shared_preferences` | Local settings storage |
| `local_auth` | Biometric authentication (fingerprint/face) |
| `permission_handler` | Runtime permission management |
| `device_info_plus` | Device information |
| `google_nav_bar` | Bottom navigation bar widget |
| `google_fonts` | Custom font loading |
| `shimmer` | Loading shimmer effects |
| `cupertino_icons` | iOS-style icons |
| `image_picker` | Image picking from gallery/camera |

---

## 3. Architecture

### 3.1 Overall Pattern: Feature-Based BLoC Architecture

The project follows a **clean architecture** layered pattern within each feature:

```
presentation (screens, widgets, BLoCs)
    ↑ depends on
domain (entities, repositories, use cases)
    ↑ depends on
data (models, data sources, repository implementations)
```

### 3.2 Key Architectural Components

- **BLoC (Business Logic Component)**: Each feature has its own BLoC managing state and events via `flutter_bloc`. BLoCs are provided at the app root level in `MyApp` using `MultiBlocProvider`.
- **Repository Pattern**: Domain repositories define interfaces; data-layer implementations (`*RepositoryImpl`) handle actual data operations.
- **Use Cases**: Thin classes wrapping single business operations, returning `Either<Failure, T>` via the `dartz` package.
- **Entities**: Domain models (pure Dart classes extending `Equatable`).
- **Models**: Data-layer models (maps to/from database rows).
- **Database Helpers**: SQLite helper classes per entity (expenses, income, accounts, categories, settings).
- **Services**: Singleton services for cross-cutting concerns (security, export, settings, lifecycle, permissions).

### 3.3 Error Handling

- `Failure` abstract class (in `lib/core/error/failures.dart`) with subtypes: `ServerFailure`, `CacheFailure`, `DatabaseFailure`.
- All use cases return `Either<Failure, Type>` — left = failure, right = success.

### 3.4 Dependency Injection

- `DatabaseManager` is a singleton (factory pattern) providing all database helpers.
- `EnterpriseSecurityService`, `LockManager`, `AppLifecycleManager` are singletons.
- `SettingsService` is a static utility class accessing the settings database helper directly.

---

## 4. Project Directory Structure

```
cash-notes/
├── lib/
│   ├── main.dart                    # App entry point with MultiBlocProvider setup
│   ├── main_working.dart            # Alternative/legacy entry point (simpler)
│   ├── core/
│   │   ├── bloc/
│   │   │   └── settings/            # Settings BLoC (theme, language, lock)
│   │   ├── constants/
│   │   │   ├── calendars.dart       # CalendarType enum (gregorian, shamsi, hijri)
│   │   │   ├── currencies.dart      # Supported currencies (AFN, USD, EUR, etc.)
│   │   │   └── filter_types.dart    # FilterType enum (day, week, month, year, custom, all)
│   │   ├── database/
│   │   │   ├── base_database_helper.dart  # SQLite schema, migrations (v1→v11)
│   │   │   ├── database_manager.dart      # Singleton DB manager
│   │   │   ├── database_version_manager.dart
│   │   │   ├── expenses_database_helper.dart
│   │   │   ├── income_database_helper.dart
│   │   │   ├── accounts_database_helper.dart
│   │   │   ├── categories_database_helper.dart
│   │   │   ├── contacts_database_helper.dart
│   │   │   ├── settings_database_helper.dart
│   │   │   └── schema_example.sql
│   │   ├── error/
│   │   │   └── failures.dart            # Failure classes
│   │   ├── localization/
│   │   │   └── app_localizations.dart   # EN/FA/PS translations (1000+ keys)
│   │   ├── models/
│   │   │   └── export_filter_criteria.dart
│   │   ├── services/
│   │   │   ├── app_lifecycle_manager.dart
│   │   │   ├── calendar_service.dart
│   │   │   ├── date_picker_service.dart
│   │   │   ├── enhanced_export_service.dart   # Advanced export with filters
│   │   │   ├── enterprise_export_service.dart # Enterprise export (PDF/Excel/CSV)
│   │   │   ├── enterprise_security_service.dart # PIN/pattern/biometric lock
│   │   │   ├── export_service.dart            # Basic export (PDF/Excel/CSV)
│   │   │   ├── lock_manager.dart              # Lock screen orchestration
│   │   │   ├── permission_service.dart
│   │   │   ├── secure_route_guard.dart
│   │   │   ├── security_check_service.dart
│   │   │   ├── security_service.dart
│   │   │   └── settings_service.dart          # Read/write app settings
│   │   ├── theme/
│   │   │   ├── app_theme.dart           # 3D design system, light/dark themes
│   │   │   ├── theme_cubit.dart         # Theme mode BLoC
│   │   │   └── DESIGN_SYSTEM_GUIDE.md
│   │   ├── usecases/
│   │   │   └── usecase.dart             # Base UseCase abstract class
│   │   ├── utils/
│   │   │   ├── biometric_helper.dart
│   │   │   ├── date_converter.dart      # Date formatting for 3 calendar types
│   │   │   ├── device_capabilities.dart
│   │   │   └── file_operation_helper.dart
│   │   └── widgets/
│   │       ├── biometric_diagnostic.dart
│   │       ├── biometric_not_supported_dialog.dart
│   │       ├── CircularPaymentIconGrid.dart
│   │       ├── custom_app_bar.dart
│   │       ├── date_picker_dialogs.dart
│   │       ├── enhanced_3d_components.dart
│   │       ├── enhanced_pin_lock.dart
│   │       ├── fixed_pin_lock.dart
│   │       ├── localized_date_text.dart
│   │       ├── localized_date_widgets.dart
│   │       ├── password_reset_dialog.dart
│   │       ├── pin_lock.dart
│   │       ├── summary_card.dart
│   │       └── two_column_action_buttons.dart
│   ├── features/
│   │   ├── account_types/               # Account type management (Cash, Bank, Savings, Credit Card)
│   │   ├── accounts/                    # Account CRUD (balance tracking)
│   │   ├── categories/                  # Category management with BLoC
│   │   ├── expenses/                    # Expense tracking (CRUD, filtering, statistics)
│   │   ├── home/                        # Home screen with bottom nav
│   │   ├── income/                      # Income tracking (CRUD, filtering, statistics)
│   │   ├── security/                    # Security settings screens
│   │   ├── settings/                    # App settings (theme, language, export, security)
│   │   ├── statistics/                  # Statistics/analytics screen
│   │   ├── trash/                       # Trash/recycle bin for soft-deleted items
│   │   └── welcome/                     # Welcome/landing screen with lock check
│   └── main.dart                        # Root widget with all BLoC providers
├── android/                             # Android native code
├── ios/                                 # iOS native code
├── windows/                             # Windows native code
├── linux/                               # Linux native code
├── macos/                               # macOS native code
├── web/                                 # Web assets
├── assets/
│   ├── fonts/
│   │   └── Vazirmatn-Regular.ttf        # Persian/Arabic font
│   ├── images/
│   │   └── afghani.png                  # Afghani currency logo
│   └── icon/
│       └── icon.png                     # App launcher icon
├── pubspec.yaml                         # Flutter project config
├── analysis_options.yaml                # Lint rules
├── build_apk.bat                        # APK build script
├── create_icon.html                     # Icon generator
├── flutter_launcher_icons.yaml          # Launcher icon config
└── README.md                            # Project readme
```

---

## 5. Database Schema

### 5.1 SQLite Database (`expenses.db`)

The database is managed by `BaseDatabaseHelper` with migrations from version 1 to 11.

### 5.2 Tables

| Table | Key Columns |
|-------|-------------|
| `accounts` | id, name, type, balance, currency, start_date, end_date, is_deleted, created_at, updated_at |
| `categories` | id, name, icon, is_deleted, created_at, updated_at |
| `expenses` | id, title, amount, date, category, account_id, is_deleted, created_at, updated_at |
| `income` | id, title, amount, date, category, account_id, is_deleted, created_at, updated_at |
| `settings` | id, key, value, created_at, updated_at |
| `account_types` | id, name, icon, color, is_default, transaction_type |
| `contacts` | id, name, phone, email, address, type, balance, image_path, is_deleted, created_at, updated_at |
| `contact_transactions` | id, contact_id, type, amount, description, date, image_path, is_deleted, created_at, updated_at |

### 5.3 Key Database Behaviors

- All dates stored as ISO8601 UTC text strings.
- Soft delete via `is_deleted` INTEGER DEFAULT 0 column (added in migration v7).
- Timestamps (`created_at`, `updated_at`) added in migration v8.
- Default account types inserted in migration v9 (Cash, Bank, Savings, Credit Card).
- Migration v10 restructured account_types to static types: Expenses, Incomes, Both.
- Migration v11 added contacts and contact_transactions tables.
- Database is forcefully cleared on initialization failure in `main.dart` (development safety).

---

## 6. Feature Modules

### 6.1 Home Screen (`features/home`)

The main hub with a `GoogleNavBar` bottom navigation bar containing 5 tabs:
1. **Expenses** — Expense list with filtering
2. **Income** — Income list with filtering
3. **Contacts** — Contact management with credit/debit tracking
4. **Accounts** — Account management
5. **Settings** — App configuration

Double-back-to-exit gesture with 2-second timeout.

### 6.2 Expenses (`features/expenses`)

- **BLoC**: `ExpenseBloc` with events: `LoadExpenses`, `AddExpense`, `DeleteExpense`, `UpdateExpense`, `RestoreExpense`
- **Screens**: `expenses_screen.dart`, `add_edit_expense_screen.dart`, `expense_detail_screen.dart`, `expense_statistics_screen.dart`, `expenses_screen_clip.dart`
- **Widgets**: `expense_list_item.dart`, `expense_filter_widget.dart`, `expense_list_item_shimmer.dart`
- **Use Cases**: `AddExpense`, `DeleteExpense`, `GetExpenses`, `UpdateExpense`, `RestoreExpense`
- **Repository**: `ExpenseRepositoryImpl` using `ExpensesDatabaseHelper`
- **Entity**: `Expense` (domain)
- **Model**: `ExpenseModel` (data layer)

### 6.3 Income (`features/income`)

- **BLoC**: `IncomeBloc` with events: `LoadIncomes`, `AddIncome`, `DeleteIncome`, `UpdateIncome`, `DeleteMultipleIncomes`
- **Screens**: `income_screen.dart`, `add_edit_income_screen.dart`, `income_detail_screen.dart`, `income_statistics_screen.dart`
- **Use Cases**: `AddIncome`, `DeleteIncome`, `DeleteMultipleIncomes`, `GetAllIncomes`, `UpdateIncome`
- **Repository**: `IncomeRepositoryImpl` using `IncomeDatabaseHelper`

### 6.4 Categories (`features/categories`)

- **BLoC**: `CategoryBloc` with events: `LoadCategoriesEvent`, `AddCategory`, `DeleteCategory`, `UpdateCategory`
- **Screens**: `show_categories_screen.dart`, `add_edit_categories_screen.dart`, `category_detail_screen.dart`
- **Use Cases**: `AddCategory`, `DeleteCategory`, `GetAllCategories`, `UpdateCategory`
- **Repository**: `CategoryRepositoryImpl` using `CategoriesDatabaseHelper`

### 6.5 Accounts (`features/accounts`)

- Account CRUD with balance tracking
- Screens: `accounts_screen.dart`, `account_detail_screen.dart`
- Account model with type, currency, start/end dates

### 6.6 Account Types (`features/account_types`)

- Manage account type categories (Cash, Bank, Savings, Credit Card)
- Screens: `account_types_screen.dart`

### 6.7 Settings (`features/settings`)

- **Theme**: Light/dark/system theme via `ThemeCubit`
- **Language**: English, Dari (Persian), Pashto
- **Calendar**: Gregorian, Shamsi (Solar), Hijri (Lunar)
- **Currency**: AFN, USD, EUR, GBP, PKR, IRR, SAR, AED
- **Security**: Lock type (none/PIN/pattern/biometric), timeout, max failed attempts, lockout duration
- **Export**: Format (PDF/Excel/CSV), destination (downloads/cloud/enterprise drive), auto-export, compliance export, encrypted export, audit trail
- **Screens**: `settings_screen.dart`, `security_settings_screen.dart`, `export_settings_screen.dart`, `advanced_export_filter_screen.dart`, `enterprise_security_settings_screen.dart`

### 6.8 Security (`features/security`)

- **EnterpriseSecurityService**: Singleton managing lock settings, failed attempts, lockout periods
- **LockManager**: Orchestrates lock screen display (PIN or biometric)
- **Lock Types**: None, PIN (6-digit), Pattern (connect 4+ dots), Biometric (fingerprint/face)
- **Lockout**: After 5 failed attempts, 30-minute lockout
- **Auto-lock**: After 5 minutes of inactivity (configurable)
- **Lock on Resume**: Re-authenticate when app returns from background
- **Screens**: `security_settings_screen.dart`, `improved_security_settings_screen.dart`

### 6.9 Welcome Screen (`features/welcome`)

- Animated splash/landing screen with 3D logo, particles, gradient backgrounds
- Checks security lock status and navigates to HomeScreen or lock screen
- Locale-aware with `LocaleRebuildWrapper`

### 6.10 Statistics (`features/statistics`)

- Statistics/analytics screen with charts
- Filter by time period (today, week, month, year, custom)
- Expense by category, monthly trend
- Accessible from Settings screen

### 6.11 Contacts (`features/contacts`)

- **BLoC**: `ContactBloc` with events: `LoadContactsEvent`, `AddContactEvent`, `UpdateContactEvent`, `DeleteContactEvent`, `RestoreContactEvent`, `CreditContactEvent`, `DebitContactEvent`, `RefreshContactsEvent`, `UpdateContactImageEvent`, `UpdateContactTransactionImageEvent`, `AddContactTransactionEvent`, `UpdateContactTransactionEvent`, `DeleteContactTransactionEvent`, `LoadContactTransactionsEvent`
- **Screens**: `contacts_screen.dart`, `add_edit_contact_screen.dart`, `contact_detail_screen.dart`, `contact_transaction_detail_screen.dart`
- **Widgets**: `contact_list_item.dart`
- **Use Cases**: `AddContact`, `DeleteContact`, `GetAllContacts`, `UpdateContact`, `RestoreContact`, `CreditContact`, `DebitContact`, `GetContactTransactions`, `DeleteContactTransaction`, `UpdateContactTransaction`, `UpdateContactImage`, `UpdateContactTransactionImage`
- **Repository**: `ContactRepositoryImpl` using `ContactsDatabaseHelper`
- **Entity**: `ContactEntity` (domain), `ContactTransactionEntity` (domain)
- **Model**: `ContactModel` (data layer), `ContactTransactionModel` (data layer)
- **Features**: Create contacts, credit/debit contacts with balance tracking, transaction history, soft delete with restore, **image picker for contacts and contact transactions**, image save to device gallery, full-screen image preview, PDF export with contact/transaction images
- **Image Picker**: Uses `ImagePickerService` singleton with `pickAndSaveImage()`, `saveImageToDeviceGallery()`, `deleteImageFile()`, `isLocalImage()` methods; images saved to app documents directory under `contact_images/` and `transaction_images/` subdirectories

### 6.12 Trash (`features/trash`)

- Soft-deleted items recovery
- Restore or permanently delete items

---

## 7. Export System

### 7.1 Export Formats
- **PDF** — Financial report with tables, RTL support, Afghani logo, compliance section, audit trail
- **Excel** (.xlsx) — Multi-sheet workbook (Expenses, Income, Summary)
- **CSV** — Comma-separated values with headers

### 7.2 Export Destinations
- `downloads` — Device Downloads folder
- `cloud` — Cloud storage (placeholder, uses Documents)
- `enterprise_drive` — Enterprise network drive (placeholder)

### 7.3 Export Services
- `ExportService` — Basic export (no filters, all data)
- `EnhancedExportService` — Advanced export with filters (date range, amount range, transaction type, categories, accounts, sort, include deleted)
- `EnterpriseExportService` — Enterprise export with encryption, audit trail, compliance report

### 7.4 Export Filter Criteria (`ExportFilterCriteria`)
- Transaction type: expense, income, both
- Date range: custom start/end dates
- Amount range: min/max
- Account filter: specific accounts or all
- Category filter: specific categories or all
- Sort: by field and order (ascending/descending)
- Include deleted transactions

---

## 8. Localization

### 8.1 Supported Locales
- `en` — English (LTR)
- `fa` — Dari/Persian (RTL)
- `ps` — Pashto (RTL)

### 8.2 Translation System
- `AppLocalizations` class with static maps for each language (~380+ English keys)
- `_AppLocalizationsDelegate` handles locale resolution
- Text direction auto-detected based on locale (RTL for fa/ps, LTR for en)
- All UI strings accessed via `AppLocalizations.of(context)?.translate('key')`

### 8.3 Key Translation Domains
- Navigation (expenses, income, categories, accounts, settings, statistics, trash)
- Actions (add, edit, delete, save, cancel, update)
- Form fields (title, amount, date, category, account, currency, calendar)
- Security (lock types, PIN, pattern, biometric, lockout)
- Export (PDF, Excel, CSV, format, destination, compliance, audit trail)
- Date ranges (today, week, month, year, custom, all)
- Calendar types (Gregorian, Shamsi, Hijri)
- Error messages and validation

---

## 9. Theme & Design System

### 9.1 Design Philosophy
- **3D-enhanced** with multi-layered shadows, glass morphism, and gradients
- **Material 3** (`useMaterial3: true`)
- **High contrast** for accessibility
- **Premium visual hierarchy** with ample whitespace

### 9.2 Theme Tokens (AppTheme)
- **Light Mode**: White/light gray base, blue primary (#2563EB), teal secondary (#059669), red tertiary (#DC2626)
- **Dark Mode**: Dark slate base (#0F172A), light blue primary (#93C5FD), light teal secondary (#5EEAD4)
- **Gradients**: primaryGradient, secondaryGradient, successGradient, errorGradient, darkBackgroundGradient, lightBackgroundGradient
- **Shadow Systems**: `getPremiumShadow()`, `getGlassShadow()`, `getPressedShadow()`
- **Glass Morphism**: `getGlassDecoration()`, `getGlassEffect()`
- **Spacing**: xs(4), sm(8), md(16), lg(24), xl(32), xxl(48)
- **Border Radius**: sm(8), md(12), lg(16), xl(20), xxl(24), full(50)
- **Typography Scale**: headlineLarge(32) → labelSmall(10)

### 9.3 Theme Cubit
- `ThemeCubit` manages `ThemeMode` (light, dark, system)
- Persisted via `SettingsService` to SQLite

### 9.4 Custom Fonts
- **Vazirmatn** (Vazir Matn) — Persian/Arabic font for RTL support
- Loaded from `assets/fonts/Vazirmatn-Regular.ttf`

---

## 10. Navigation Structure

```
WelcomeScreen (entry point)
  ├── Checks security lock
  └── Navigates to → HomeScreen
        ├── Tab 0: ExpensesScreen
        ├── Tab 1: IncomeScreen
        ├── Tab 2: ContactsScreen
        ├── Tab 3: AccountsScreen
        └── Tab 4: SettingsScreen
              ├── StatisticsScreen
              ├── Security Settings
              ├── Export Settings
              ├── Advanced Export Filter
              ├── Enterprise Security Settings
              └── Language/Theme/Calendar settings
```

- `MaterialPageRoute` for screen transitions
- `onGenerateRoute` handles `/settings` route with locale callback
- `WillPopScope` with double-back-to-exit on all screens
- `HapticFeedback.lightImpact()` on tab changes

---

## 11. Key Files Reference

| File | Role |
|------|------|
| `lib/main.dart` | App entry point, `MyApp` widget, all BLoC providers, database init with force-clear |
| `lib/core/database/base_database_helper.dart` | SQLite schema creation, migrations v1→v12, table definitions |
| `lib/core/database/database_manager.dart` | Singleton DB manager, initializes all helpers |
| `lib/core/database/database_version_manager.dart` | Database version tracking with migration steps |
| `lib/core/database/contacts_database_helper.dart` | Contacts and contact transactions database helper (image_path support) |
| `lib/core/services/image_picker_service.dart` | Image picking service (pickAndSaveImage, saveImageToDeviceGallery, deleteImageFile, isLocalImage) |
| `lib/core/services/contact_export_service.dart` | Contact transaction PDF report generation with image support |
| `lib/core/theme/app_theme.dart` | Complete 3D design system, light/dark themes, gradients, shadows |
| `lib/core/theme/theme_cubit.dart` | Theme mode BLoC |
| `lib/core/localization/app_localizations.dart` | All translations (EN/FA/PS), RTL support |
| `lib/core/services/enterprise_security_service.dart` | PIN/pattern/biometric lock, failed attempts, lockout |
| `lib/core/services/lock_manager.dart` | Lock screen orchestration |
| `lib/core/services/settings_service.dart` | Read/write all app settings from SQLite |
| `lib/core/services/app_lifecycle_manager.dart` | Auto-lock on background, inactivity timeout |
| `lib/core/services/export_service.dart` | Basic PDF/Excel/CSV export |
| `lib/core/services/enhanced_export_service.dart` | Advanced export with filters, calculations, RTL |
| `lib/core/services/enterprise_export_service.dart` | Enterprise export with encryption, audit trail, compliance |
| `lib/core/usecases/usecase.dart` | Base `UseCase<Type, Params>` abstract class |
| `lib/core/error/failures.dart` | `Failure`, `ServerFailure`, `CacheFailure`, `DatabaseFailure` |
| `lib/core/constants/calendars.dart` | `CalendarType` enum (gregorian, shamsi, hijri) |
| `lib/core/constants/currencies.dart` | Supported currencies map |
| `lib/core/constants/filter_types.dart` | `FilterType` enum |
| `lib/core/utils/date_converter.dart` | Date formatting/parsing for 3 calendar systems |
| `lib/features/home/presentation/screens/home_screen.dart` | Main hub with bottom nav |
| `lib/features/welcome/presentation/screens/welcome_screen.dart` | Animated splash with lock check |
| `lib/features/expenses/presentation/bloc/expense_bloc.dart` | Expense state management |
| `lib/features/income/presentation/bloc/income_bloc.dart` | Income state management |
| `lib/features/categories/presentation/bloc/category_bloc.dart` | Category state management |
| `lib/features/settings/presentation/bloc/theme_bloc.dart` | Theme mode BLoC |

---

## 12. Security Architecture

1. **Lock Types**: None, PIN (6-digit stored in SharedPreferences), Pattern (stored in SharedPreferences), Biometric (uses `local_auth` plugin)
2. **Failed Attempts**: Tracked in memory and persisted via SharedPreferences; 5 max before lockout
3. **Lockout Duration**: 30 minutes (configurable)
4. **Inactivity Timeout**: 5 minutes (configurable); auto-locks when app goes to background
5. **Lock on Resume**: Re-prompts authentication when app returns from background
6. **Biometric Support**: Fingerprint, Face, Iris detection with proper error handling
7. **Security Settings**: Stored in SQLite `settings` table via `SettingsDatabaseHelper`
8. **Enterprise Security**: Advanced settings including timeout duration, max failed attempts, lockout duration

---

## 13. Calendar & Currency Support

### 13.1 Calendar Types
- **Gregorian** — Standard Western calendar
- **Shamsi** (Solar Hijri) — Used in Afghanistan/Iran (via `shamsi_date` package)
- **Hijri** (Lunar) — Islamic calendar (via `hijri` package)

### 13.2 Currencies
- AFN (Afghan Afghani), USD (US Dollar), EUR (Euro), GBP (British Pound), PKR (Pakistani Rupee), IRR (Iranian Rial), SAR (Saudi Riyal), AED (UAE Dirham)

---

## 14. Development Notes

- The `main.dart` force-clears the database on initialization failure — this is a development safety measure, not production behavior.
- `main_working.dart` is a simpler alternative entry point without security/BLoC setup.
- The project uses `generate: true` in `pubspec.yaml` for Flutter's built-in localization generation.
- The `analysis_options.yaml` uses `flutter_lints` for static analysis.
- All BLoCs are provided at the top level in `MyApp` via `MultiBlocProvider` — no nested providers.
- The `DatabaseManager` is a singleton; all database helpers are accessed through it.
- Date storage is always UTC ISO8601 text format in SQLite.
- The `dartz` package's `Either` type is used throughout for functional error handling.
- The `equatable` package is used for value equality on all entities, models, params, and failures.

---

## 15. Build & Run

### 15.1 Building APK (Android)
Use `build_apk.bat` in the project root, or run:
```
cd android && ./gradlew assembleRelease
```

### 15.2 Running the App
```
flutter run
```

### 15.3 Testing
```
flutter test
```

### 15.4 Linting
```
flutter analyze
```

---

## 16. Key Patterns to Remember

1. **Adding a new feature**: Create directory under `lib/features/`, add `domain/` (entity, repository, usecase), `data/` (model, datasource, repository_impl), `presentation/` (screen, BLoC, widgets). Register BLoC in `main.dart`'s `MultiBlocProvider`.
2. **Adding a new database table**: Add creation in `BaseDatabaseHelper._createDB()`, add migration method, increment version in `DatabaseVersionManager`.
3. **Adding a new setting**: Add key to `SettingsService`, store in `settings` table via `SettingsDatabaseHelper`, read via `DatabaseManager().settingsDatabaseHelper.getSetting()`.
4. **Adding a new translation**: Add key to `_english` map in `AppLocalizations`, then add to `_dari` and `_pashto` maps.
5. **Adding a new export format**: Extend `ExportService` or `EnhancedExportService` with new format case in the switch statement.
6. **State management**: All feature state is managed via `flutter_bloc` — events go in, states come out. Never mutate state directly.
7. **Error handling**: All use cases return `Either<Failure, T>`. Always handle the left (failure) case.
8. **Database access**: Always go through `DatabaseManager` singleton. Never create database helpers directly.
9. **Adding a bottom nav tab**: Add tab to `home_screen.dart`'s `GButton` list, add screen to `_getScreen()` switch, add BLoC to `main.dart`'s `MultiBlocProvider`.
10. **Moving a screen from bottom nav to settings**: Remove tab from bottom nav, add navigation entry in settings screen's ListView.

---

## 17. Design & Layout Guidelines

### 17.1 Design Philosophy

The app follows a **3D-enhanced premium design language** built on Material 3 foundations. Every screen should feel tactile, layered, and visually hierarchical.

**Core Principles:**
- **3D Depth**: Every surface has layered shadows creating a sense of elevation. Cards, buttons, and containers appear to float above the background.
- **Glass Morphism**: Semi-transparent surfaces with subtle borders and backdrop blur for modern, premium feel.
- **High Contrast**: All text and interactive elements meet WCAG AA accessibility standards (minimum 4.5:1 contrast ratio for normal text, 3:1 for large text).
- **Visual Hierarchy**: Clear distinction between primary actions (prominent), secondary actions (outlined), and tertiary actions (text-only).
- **Dense Grids**: Circular payment icons and action buttons use efficient grid layouts to maximize screen real estate.
- **Outline-Style Icons**: Simple, scannable iconography — no filled icons for primary actions.

### 17.2 Color System

**Light Mode Palette:**
| Token | Color | Usage |
|-------|-------|-------|
| `_lightPrimary` | `#2563EB` | Primary buttons, app bar, links |
| `_lightSecondary` | `#059669` | Success states, income indicators |
| `_lightTertiary` | `#DC2626` | Error states, delete actions, expense indicators |
| `_lightSurface` | `#FFFFFF` | Card backgrounds, dialogs |
| `_lightBackground` | `#FAFAFA` | Main app background |
| `_lightSurfaceVariant` | `#F3F4F6` | Input fields, secondary surfaces |
| `_lightOnSurface` | `#111827` | Primary text |
| `_lightOnSurfaceVariant` | `#374151` | Secondary text |

**Dark Mode Palette:**
| Token | Color | Usage |
|-------|-------|-------|
| `_darkPrimary` | `#93C5FD` | Primary buttons, app bar |
| `_darkSecondary` | `#5EEAD4` | Success states, income indicators |
| `_darkTertiary` | `#FDBA74` | Error states, expense indicators |
| `_darkSurface` | `#1E293B` | Card backgrounds, dialogs |
| `_darkBackground` | `#0F172A` | Main app background |
| `_darkSurfaceVariant` | `#334155` | Input fields, secondary surfaces |
| `_darkOnSurface` | `#F1F5F9` | Primary text |
| `_darkOnSurfaceVariant` | `#CBD5E1` | Secondary text |

**Gradient Usage:**
- `primaryGradient` — Hero sections, app bar backgrounds
- `secondaryGradient` — Success/positive highlights
- `successGradient` — Income-related accents
- `errorGradient` — Expense-related accents
- `darkBackgroundGradient` / `lightBackgroundGradient` — Welcome screen and splash backgrounds

### 17.3 Spacing & Layout System

**Spacing Tokens (use these exclusively — never hardcode values):**
| Token | Value | Typical Usage |
|-------|-------|---------------|
| `AppSpacing.xs` | 4.0 | Inline icon padding, tight gaps |
| `AppSpacing.sm` | 8.0 | Small component gaps, list item padding |
| `AppSpacing.md` | 16.0 | Standard padding, card inner spacing |
| `AppSpacing.lg` | 24.0 | Section padding, screen margins |
| `AppSpacing.xl` | 32.0 | Large section gaps |
| `AppSpacing.xxl` | 48.0 | Major section separators |

**Border Radius Tokens:**
| Token | Value | Typical Usage |
|-------|-------|---------------|
| `AppRadius.sm` | 8.0 | Small buttons, input fields |
| `AppRadius.md` | 12.0 | Medium buttons, chips |
| `AppRadius.lg` | 16.0 | Cards, elevated buttons |
| `AppRadius.xl` | 20.0 | Large cards, dialogs |
| `AppRadius.xxl` | 24.0 | Hero containers |
| `AppRadius.full` | 50.0 | Circular buttons, avatars |

**Section Layout Pattern:**
```
Screen
  ├── AppBar (transparent, no elevation, rounded bottom)
  ├── Body (SingleChildScrollView or Column)
  │   ├── Hero Section (gradient background, rounded corners, shadow)
  │   ├── Section Title (headlineMedium, bold, with sectionPadding vertical)
  │   ├── Content Cards (premium card decoration, rounded xl, shadow)
  │   └── Action Buttons (two-column grid or full-width elevated)
  └── Bottom Navigation (GoogleNavBar, rounded, glass effect)
```

### 17.4 Card Design

All cards use `AppTheme.getPremiumCardDecoration()` which provides:
- Rounded corners (`AppRadius.xl` = 20)
- Subtle border (1px, opacity 0.05-0.1)
- Multi-layered shadow for 3D depth
- Surface color (white in light, dark surface in dark) with 0.9-0.95 opacity

**Card Padding:** `EdgeInsets.all(AppSpacing.md)` (16.0)
**Card Margin:** `EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm)`

### 17.5 Button Design Patterns

**Primary Action (ElevatedButton):**
- Background: `colorScheme.primary`
- Foreground: `colorScheme.onPrimary`
- Elevation: 8-12
- Shadow: premium shadow with opacity 0.3
- Border radius: `AppRadius.lg` (16)
- Padding: `EdgeInsets.symmetric(horizontal: AppSpacing.xl, vertical: AppSpacing.md)`
- Text style: 16sp, weight 600, letter spacing 0.5

**Secondary Action (OutlinedButton):**
- Foreground: `colorScheme.primary`
- Border: 1.5px, `colorScheme.primary` at 0.8 opacity
- Border radius: `AppRadius.md` (12)
- Padding: `EdgeInsets.symmetric(horizontal: AppSpacing.xl, vertical: AppSpacing.sm)`

**Text Action (TextButton):**
- Foreground: `colorScheme.primary`
- Border radius: `AppRadius.sm` (8)
- Padding: minimal

**Two-Column Action Buttons:**
Use `TwoColumnActionButtons` widget for main screen actions. Always use `ActionButtonPresets` for consistent styling:
- `ActionButtonPresets.expense()` — Red, expense icon
- `ActionButtonPresets.income()` — Green, income icon
- `ActionButtonPresets.category()` — Category management
- `ActionButtonPresets.account()` — Account management
- `ActionButtonPresets.stats()` — Statistics view
- `ActionButtonPresets.export()` — Export functionality
- `ActionButtonPresets.settings()` — Settings page

### 17.6 Input Field Design

All text fields use `InputDecorationTheme` with:
- Filled background: `surfaceVariant` at 0.8 opacity
- Border radius: `AppRadius.lg` (16)
- Focused border: 2px `colorScheme.primary`
- Error border: 1px `colorScheme.error`
- Content padding: `EdgeInsets.symmetric(horizontal: AppSpacing.xl, vertical: AppSpacing.lg)` (20 horizontal, 18 vertical)
- Hint style: `onSurfaceVariant` at 0.6 opacity

### 17.7 Typography Scale

| Token | Size | Usage |
|-------|------|-------|
| `AppTextStyle.headlineLarge` | 32.0 | Splash/logo title |
| `AppTextStyle.headlineMedium` | 28.0 | Screen titles |
| `AppTextStyle.headlineSmall` | 24.0 | Section headers |
| `AppTextStyle.titleLarge` | 22.0 | Card titles |
| `AppTextStyle.titleMedium` | 18.0 | Sub-section headers |
| `AppTextStyle.titleSmall` | 16.0 | List item titles |
| `AppTextStyle.bodyLarge` | 16.0 | Body text |
| `AppTextStyle.bodyMedium` | 14.0 | Secondary text, subtitles |
| `AppTextStyle.bodySmall` | 12.0 | Captions, hints |
| `AppTextStyle.labelLarge` | 14.0 | Button labels |
| `AppTextStyle.labelMedium` | 12.0 | Small labels |
| `AppTextStyle.labelSmall` | 10.0 | Micro text |

### 17.8 Shadow & Elevation System

**Three shadow levels:**
1. **Premium Shadow** (`getPremiumShadow()`): Multi-layered, deepest shadow for elevated surfaces (cards, dialogs)
2. **Glass Shadow** (`getGlassShadow()`): Lighter shadow for glass morphism elements
3. **Pressed Shadow** (`getPressedShadow()`): Minimal shadow for pressed/inset states

**Elevation mapping:**
- Cards: elevation 4-8
- Dialogs: elevation 8-12
- FAB: elevation 12-16
- AppBar: elevation 0 (transparent)
- Bottom Nav: elevation 4-8

### 17.9 Glass Morphism

Use for overlay elements, loading indicators, and premium cards:
```dart
// Decoration
AppTheme.getGlassDecoration(context, borderRadius: 20, blur: 20)

// Effect (for containers needing backdrop filter)
AppTheme.getGlassEffect(context, borderRadius: 20, opacity: 0.1)
```

Glass elements have:
- Semi-transparent background (tinted with surface color)
- Subtle border (1px, white/black at 0.1-0.2 opacity)
- Glass shadow for depth
- Rounded corners

### 17.10 Bottom Navigation Bar

The app uses `GoogleNavBar` (google_nav_bar package) with these conventions:
- **Background**: Surface color at 0.95 opacity, rounded top corners (radius 20)
- **Border**: 1px subtle border
- **Shadow**: Single bottom shadow (blur 10, offset 0,-2)
- **Margin**: `EdgeInsets.symmetric(horizontal: 8, vertical: 4)`
- **Padding**: `EdgeInsets.symmetric(horizontal: 8, vertical: 4)`
- **Tab Background**: Transparent
- **Active Color**: White
- **Inactive Color**: `white70` (dark) or `black54` (light)
- **Icon Size**: 22
- **Gap**: 6 between icon and text
- **Duration**: 400ms animation

**5 Tabs (in order):**
1. Expenses — `Icons.shopping_cart_outlined`, error gradient background
2. Income — `Icons.payments_outlined`, success gradient background
3. Contacts — `Icons.people_outlined`, blue background
4. Accounts — `Icons.account_balance_wallet_outlined`, blue background
5. Settings — `Icons.tune_outlined`, secondary color background

### 17.11 Screen Transition Patterns

- **Standard navigation**: `MaterialPageRoute` (default slide transition)
- **Full-screen dialogs** (PIN lock, security): `MaterialPageRoute` with `fullscreenDialog: true`
- **Settings navigation**: Via `onGenerateRoute` with `/settings` named route
- **Welcome → Home**: `Navigator.pushReplacement` (no back navigation)
- **Tab switching**: No animation, just state change with `HapticFeedback.lightImpact()`

### 17.12 RTL/Layout Direction

- The app supports RTL for Dari (fa) and Pashto (ps) locales
- `Directionality` widget wraps the entire `MaterialApp` child based on locale
- All text in exports (PDF/Excel/CSV) uses `textDirection: pw.TextDirection.rtl` for RTL locales
- Custom fonts (Vazirmatn) loaded for RTL script support
- When adding new UI text, always use `AppLocalizations.of(context)?.translate('key')` — never hardcode strings

### 17.13 Responsive Layout Guidelines

- Use `MediaQuery.of(context).size` for adaptive layouts where needed
- `google_nav_bar` handles its own responsive behavior
- Cards use `EdgeInsets.symmetric(horizontal: AppSpacing.lg)` for consistent horizontal margins
- Scrollable content should use `SingleChildScrollView` or `ListView` — never assume fixed screen height
- Two-column action buttons use `Wrap` or `Row` with `Expanded` children for responsive grid

### 17.14 Animation & Motion

**Animation Durations (from AppTheme):**
- `fastAnimation`: 200ms — micro-interactions, button presses
- `normalAnimation`: 300ms — screen transitions, tab switches
- `slowAnimation`: 500ms — entrance animations, splash screen

**Welcome Screen Animation Pattern:**
1. Logo scales from 0.8→1.0 with elastic curve (800ms)
2. Title slides up and fades in (1200ms, 300ms delay)
3. Subtitle fades in (1000ms, 600ms delay)
4. Particles loop continuously (3000ms linear)
5. Loading indicator spins with scale pulse

**Tab Switch Animation:**
- `HapticFeedback.lightImpact()` on tab change
- Scale animation on the screen content (400ms, elasticOut curve)

### 17.15 Loading & Empty States

**Loading State:**
- Use `Shimmer` widget (`shimmer` package) for list placeholders
- Show `CircularProgressIndicator` centered for full-screen loading
- Use `AppTextStyle.bodyMedium` for loading text

**Empty State:**
- Display icon + text message centered
- Use `AppLocalizations` keys like `'no_expenses'`, `'no_income'`, `'no_categories'`
- Show `Tap the + button to add your first` hint for first-time users
- Use `AppTheme.getGlassDecoration()` for the empty state container

### 17.16 Error & Dialog Patterns

**Error Display:**
- Use `SnackBar` for transient errors (red background)
- Use `showDialog` for blocking errors with `Error` title and `Retry` action
- Always provide user-friendly error messages from `AppLocalizations`

**Dialog Conventions:**
- Rounded corners: `AppRadius.xl` (20)
- Title: `AppTextStyle.titleLarge`, bold
- Content: `AppTextStyle.bodyLarge`
- Actions: Two buttons (primary + secondary) with `AppSpacing.md` gap

### 17.17 Export UI Design Pattern

Export screens follow this layout:
1. **Header**: Title + subtitle explaining the export
2. **Format Selection**: Radio-style row for PDF/Excel/CSV
3. **Destination Selection**: Radio-style row for downloads/cloud/enterprise drive
4. **Filter Section**: Expandable advanced filters (date range, amount range, transaction type, categories, accounts, sort options)
5. **Summary**: Active filters chip bar
6. **Export Button**: Full-width elevated button with gradient
7. **Progress Indicator**: Linear progress bar during export
8. **Result**: Success/failure SnackBar with file path

### 17.18 Security UI Design Pattern

Lock screens follow this pattern:
1. **Background**: Gradient (light or dark based on theme)
2. **Logo**: Centered, circular, with 3D shadow and subtle rotation animation
3. **Title**: "Cash Notes" in large bold text
4. **Security Prompt**: Context-appropriate message (Enter PIN, Draw Pattern, Authenticate)
5. **Input Area**: Centered, glass-morphism container
6. **Feedback**: SnackBar for errors (red background), success handled by navigation
7. **Lockout Display**: Countdown timer showing remaining lockout time

### 17.19 Widget Composition Rules

**Never do:**
- Hardcode colors — always use `colorScheme` tokens or `AppTheme` static methods
- Hardcode spacing — always use `AppSpacing` tokens
- Hardcode border radius — always use `AppRadius` tokens
- Use `Container` without explicit decoration when a themed surface is needed
- Nest more than 4 `Padding` widgets deep — use `EdgeInsets` constants
- Use `Text` without specifying `style` for anything other than body text

**Always do:**
- Use `AppTheme.getPremiumCardDecoration()` for card-like containers
- Use `AppTheme.getGlassDecoration()` or `getGlassEffect()` for glass elements
- Use `AppTheme.get3DButtonDecoration()` for custom button shapes
- Use `AppTheme.getHeroGradient()` for hero/header sections
- Use `AppTheme.getPaymentIconColors()` for payment icon color arrays
- Use `AppTheme.getExpenseColor()` / `getIncomeColor()` for transaction indicators
- Use `AppTheme.primaryGradient` / `secondaryGradient` for button backgrounds
- Wrap RTL text in `Directionality` or use `textDirection: pw.TextDirection.rtl` in PDF widgets
- Use `AppLocalizations` for all user-facing strings

### 17.20 Common Layout Patterns

**Screen with AppBar + Content:**
```dart
Scaffold(
  appBar: AppBar(
    title: Text('Screen Title'),
    centerTitle: true,
    backgroundColor: Colors.transparent,
    elevation: 0,
  ),
  body: Padding(
    padding: EdgeInsets.all(AppSpacing.lg),
    child: SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Hero/header section
          // Section with title
          // Content cards
          // Action buttons
        ],
      ),
    ),
  ),
)
```

**Form Screen Pattern:**
```dart
Scaffold(
  appBar: AppBar(title: Text('Form Title')),
  body: Padding(
    padding: EdgeInsets.all(AppSpacing.lg),
    child: Column(
      children: [
        TextField(decoration: InputDecoration(...)),
        SizedBox(height: AppSpacing.md),
        TextField(decoration: InputDecoration(...)),
        SizedBox(height: AppSpacing.xl),
        ElevatedButton(
          onPressed: () {},
          child: Text('Submit'),
        ),
      ],
    ),
  ),
)
```

**List Screen Pattern:**
```dart
Scaffold(
  appBar: AppBar(title: Text('List Title')),
  body: ListView.builder(
    padding: EdgeInsets.all(AppSpacing.md),
    itemCount: items.length,
    itemBuilder: (context, index) {
      return Card(
        child: ListTile(
          leading: Icon(Icons.circle, color: colorScheme.primary),
          title: Text(items[index].title),
          subtitle: Text(items[index].subtitle),
          trailing: Icon(Icons.chevron_right),
        ),
      );
    },
  ),
)
```

---

## 18. Testing Guidelines

### 18.1 Widget Testing
- Test all screens with both light and dark themes
- Test RTL layout for Dari and Pashto locales
- Test all lock types (PIN, pattern, biometric, none)
- Test empty states, loading states, and error states

### 18.2 Export Testing
- Test all three export formats (PDF, Excel, CSV)
- Test all export destinations (downloads, cloud, enterprise)
- Test with and without filters applied
- Test with empty data sets

### 18.3 Security Testing
- Test lock on resume functionality
- Test inactivity timeout
- Test lockout after max failed attempts
- Test biometric availability on unsupported devices

---

## 19. Common Pitfalls

1. **Never use `Colors.red` directly** — use `colorScheme.error` or `AppTheme.getExpenseColor()`
2. **Never use `Colors.green` directly** — use `colorScheme.secondary` or `AppTheme.getIncomeColor()`
3. **Never hardcode `16.0` for padding** — use `AppSpacing.md`
4. **Never hardcode `20.0` for border radius** — use `AppRadius.xl`
5. **Never use `Theme.of(context).primaryColor` directly** — use `colorScheme.primary`
6. **Never create a new `DatabaseManager()` instance** — always use `DatabaseManager()` singleton
7. **Never forget RTL support** — all user-facing text must go through `AppLocalizations`
8. **Never use `print()` for user-facing error messages** — use `AppLocalizations` error keys
9. **Never hardcode date formats** — use `DateConverter.formatDate()` with the user's calendar type
10. **Never use `Navigator.push` for the welcome screen** — always use `Navigator.pushReplacement`
