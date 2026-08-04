// settings_screen.dart

import 'package:cash_notes/core/services/enterprise_export_service.dart' hide SettingsService;
import 'package:cash_notes/core/constants/currencies.dart';
import 'package:cash_notes/core/localization/app_localizations.dart';
import 'package:cash_notes/core/theme/theme_cubit.dart';
import 'package:cash_notes/core/widgets/custom_app_bar.dart';
import 'package:cash_notes/core/bloc/settings/settings_bloc.dart';
import 'package:cash_notes/core/bloc/settings/settings_state.dart';
import 'package:cash_notes/core/bloc/settings/settings_event.dart';
import 'package:cash_notes/core/constants/calendars.dart' as calendar_constants;
import 'package:cash_notes/core/services/export_service.dart';
import 'package:cash_notes/core/services/settings_service.dart';
import 'package:cash_notes/core/services/enterprise_security_service.dart';
import 'package:cash_notes/core/utils/file_operation_helper.dart';
import 'package:cash_notes/features/categories/presentation/screen/show_categories_screen.dart';
import 'package:cash_notes/features/statistics/presentation/screens/statistics_screen.dart';
import 'package:cash_notes/features/trash/presentation/screens/trash_screen.dart';
import 'package:cash_notes/features/settings/presentation/screens/enterprise_security_settings_screen.dart';
import 'package:cash_notes/features/settings/presentation/screens/export_settings_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SettingsScreen extends StatefulWidget {
  final ScrollController? scrollController;
  final Function(Locale)? onLanguageChanged;

  const SettingsScreen(
      {super.key, this.scrollController, this.onLanguageChanged});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final ExportService _exportService = ExportService();
  final EnterpriseExportService _enterpriseExportService =
      EnterpriseExportService();
  final EnterpriseSecurityService _securityService =
      EnterpriseSecurityService();

  @override
  void initState() {
    super.initState();
  }

String _getLanguageName(String code) {
    switch (code) {
      case 'fa':
        return 'دری (Dari)';
      case 'ps':
        return 'پښتو (Pashto)';
      default:
        return 'English';
    }
  }

  Future<bool> _verifyCredentials() async {
    await _securityService.initialize();

    if (!_securityService.isLockEnabled()) {
      return true;
    }

    String lockType = _securityService.getLockType();

    if (lockType == 'pin') {
      final pinController = TextEditingController();
      return await showDialog<bool>(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: const Text('Enter PIN'),
            content: TextField(
              controller: pinController,
              obscureText: true,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'PIN',
              ),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context, false);
                },
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () async {
                  final isValid = await _securityService.verifyPIN(pinController.text);
                  Navigator.pop(context, isValid);
                },
                child: const Text('Verify'),
              ),
            ],
          );
        },
      ) ?? false;
    } else if (lockType == 'biometric') {
      return await _securityService.authenticateWithBiometrics(context);
    }

    return true;
  }

  // Show export options dialog with enterprise features
  void _showExportOptionsDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppLocalizations.of(context)?.translate('export_data') ??
            'Export Data'),
        content: SizedBox(
          width: double.maxFinite,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.picture_as_pdf, color: Colors.red),
                title: const Text('PDF'),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () => _exportToFormat(context, 'pdf'),
              ),
              ListTile(
                leading: const Icon(Icons.table_chart, color: Colors.green),
                title: const Text('Excel'),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () => _exportToFormat(context, 'excel'),
              ),
              ListTile(
                leading: const Icon(Icons.text_snippet, color: Colors.blue),
                title: const Text('CSV'),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () => _exportToFormat(context, 'csv'),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.settings, color: Colors.orange),
                title: Text(AppLocalizations.of(context)
                        ?.translate('export_settings') ??
                    'Export Settings'),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () {
                  Navigator.pop(context); // Close the export dialog
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const ExportSettingsScreen(),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Export data to selected format
  void _exportToFormat(BuildContext context, String format) async {
    Navigator.pop(context); // Close the dialog

    // Get enterprise export settings
    bool includeAuditTrail = false;
    bool complianceExport = false;
    String exportDestination = 'downloads';

    // In a real implementation, you would get these values from persistent storage
    // For now, get the default values from settings or use defaults
    includeAuditTrail =
        await _getEnterpriseSetting('includeAuditTrail', defaultValue: false);
    complianceExport =
        await _getEnterpriseSetting('complianceExport', defaultValue: false);
    exportDestination = await _getEnterpriseSettingString('exportDestination',
        defaultValue: 'downloads');

    // Show loading indicator
    BuildContext? dialogContext;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext ctx) {
        dialogContext = ctx;
        return AlertDialog(
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: 16),
              Text(AppLocalizations.of(context)?.translate('exporting_data') ??
                  'Exporting data...'),
            ],
          ),
        );
      },
    );

    try {
      // Perform export based on format with timeout using enterprise features
      String filePath;

      // For now, use enterprise export service which includes basic functionality
      filePath = await _enterpriseExportService
          .exportWithEnterpriseFeatures(
        format: format,
        includeAuditTrail: includeAuditTrail,
        complianceExport: complianceExport,
        exportDestination: exportDestination,
      )
          .timeout(
        const Duration(seconds: 30),
        onTimeout: () {
          throw Exception('Export operation timed out after 30 seconds');
        },
      );

      // Dismiss the dialog
      if (dialogContext != null && Navigator.canPop(dialogContext!)) {
        Navigator.pop(dialogContext!);
      }

      // Show success message with enhanced actions
      if (context.mounted) {
        FileOperationHelper.showExportSuccessWithBothActions(context, filePath);
      }
    } catch (error) {
      // Dismiss the dialog
      if (dialogContext != null && Navigator.canPop(dialogContext!)) {
        Navigator.pop(dialogContext!);
      }

      // Show error message with error details
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                '${AppLocalizations.of(context)?.translate('export_failed') ?? 'Failed to export data'}: ${error.toString()}'),
            duration: const Duration(seconds: 10),
          ),
        );
      }
    }
  }

  // Helper method to show a snackbar for features that are not yet implemented
  void _showComingSoonSnackBar(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
            AppLocalizations.of(context)?.translate('feature_coming_soon') ??
                'This feature is coming soon!'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  // Get enterprise setting from persistent storage
  Future<bool> _getEnterpriseSetting(String key,
      {bool defaultValue = false}) async {
    try {
      switch (key) {
        case 'complianceExport':
          return await SettingsService.getComplianceExport();
        case 'encryptedExport':
          return await SettingsService.getEncryptedExport();
        case 'includeAuditTrail':
          return await SettingsService.getIncludeAuditTrail();
        case 'requireExportApproval':
          return await SettingsService.getRequireExportApproval();
        case 'autoExport':
          return await SettingsService.getAutoExport();
        default:
          return defaultValue;
      }
    } catch (e) {
      print('Error getting enterprise setting $key: $e');
      return defaultValue;
    }
  }

  Future<String> _getEnterpriseSettingString(String key,
      {String defaultValue = 'downloads'}) async {
    try {
      switch (key) {
        case 'exportDestination':
          return await SettingsService.getExportDestination();
        case 'exportFormat':
          return await SettingsService.getExportFormat();
        case 'dataRange':
          return await SettingsService.getDataRange();
        case 'autoExportSchedule':
          return await SettingsService.getAutoExportSchedule();
        default:
          return defaultValue;
      }
    } catch (e) {
      print('Error getting enterprise setting string $key: $e');
      return defaultValue;
    }
  }

  void _showCurrencyDialog(BuildContext context, String currentCurrency) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
            AppLocalizations.of(context)?.translate('select_currency') ??
                'Select Currency'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: Currencies.currencies.length,
            itemBuilder: (context, index) {
              final entry = Currencies.currencies.entries.elementAt(index);
              return ListTile(
                title: Text(entry.value),
                leading: currentCurrency == entry.key
                    ? const Icon(Icons.check, color: Colors.green)
                    : null,
                onTap: () {
                  context.read<SettingsBloc>().add(UpdateCurrency(entry.key));
                  Navigator.pop(context);
                },
              );
            },
          ),
        ),
      ),
    );
  }

  void _showCalendarDialog(
      BuildContext context, calendar_constants.CalendarType currentCalendar) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
            AppLocalizations.of(context)?.translate('select_calendar') ??
                'Select Calendar'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('Gregorian'),
              leading:
                  currentCalendar == calendar_constants.CalendarType.gregorian
                      ? const Icon(Icons.check, color: Colors.green)
                      : null,
              onTap: () {
                context.read<SettingsBloc>().add(const UpdateCalendarType(
                    calendar_constants.CalendarType.gregorian));
                Navigator.pop(context);
              },
            ),
            ListTile(
              title: const Text('Shamsi (Solar)'),
              leading: currentCalendar == calendar_constants.CalendarType.shamsi
                  ? const Icon(Icons.check, color: Colors.green)
                  : null,
              onTap: () {
                context.read<SettingsBloc>().add(
                    const UpdateCalendarType(calendar_constants.CalendarType.shamsi));
                Navigator.pop(context);
              },
            ),
            ListTile(
              title: const Text('Hijri (Lunar)'),
              leading: currentCalendar == calendar_constants.CalendarType.qamari
                  ? const Icon(Icons.check, color: Colors.green)
                  : null,
              onTap: () {
                context.read<SettingsBloc>().add(
                    const UpdateCalendarType(calendar_constants.CalendarType.qamari));
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showLanguageDialog(BuildContext context, String currentLanguage) {
    final languages = {
      'en': 'English',
      'fa': 'دری (Dari)',
      'ps': 'پښتو (Pashto)',
    };

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
            AppLocalizations.of(context)?.translate('select_language') ??
                'Select Language'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: languages.entries.map((entry) {
            return ListTile(
              title: Text(entry.value),
              leading: currentLanguage == entry.key
                  ? const Icon(Icons.check, color: Colors.green)
                  : null,
              onTap: () {
                context.read<SettingsBloc>().add(UpdateLanguage(entry.key));
                Navigator.pop(context);
                // Update the app locale without restarting
                // Since we can't directly access the main app state,
                // we'll use a callback if one is provided
                if (widget.onLanguageChanged != null) {
                  widget.onLanguageChanged!(Locale(entry.key));
                }
              },
            );
          }).toList(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title:
            AppLocalizations.of(context)?.translate('settings') ?? 'Settings',
      ),
      body: BlocBuilder<SettingsBloc, SettingsState>(
        builder: (context, settingsState) {
          if (settingsState is! SettingsLoaded) {
            return const Center(child: CircularProgressIndicator());
          }

          return BlocBuilder<ThemeCubit, ThemeMode>(
            builder: (context, themeMode) {
              return ListView(
                controller: widget.scrollController,
                padding: const EdgeInsets.all(16),
                children: <Widget>[
                  // --- THEME CARD ---
                  Card(
                    child: Column(
                      children: [
                        ListTile(
                          leading: Icon(
                            themeMode == ThemeMode.dark
                                ? Icons.dark_mode
                                : Icons.light_mode,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          title: Text(
                            AppLocalizations.of(context)?.translate('theme') ??
                                'Theme',
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Text(
                            themeMode == ThemeMode.dark
                                ? AppLocalizations.of(context)
                                        ?.translate('dark_mode') ??
                                    'Dark Mode'
                                : themeMode == ThemeMode.light
                                    ? AppLocalizations.of(context)
                                            ?.translate('light_mode') ??
                                        'Light Mode'
                                    : AppLocalizations.of(context)
                                            ?.translate('system_theme') ??
                                        'System',
                          ),
                          trailing: IconButton(
                            icon: Icon(
                              themeMode == ThemeMode.dark
                                  ? Icons.dark_mode
                                  : themeMode == ThemeMode.light
                                      ? Icons.light_mode
                                      : Icons.brightness_auto,
                            ),
                            onPressed: () {
                              switch (themeMode) {
                                case ThemeMode.light:
                                  context
                                      .read<ThemeCubit>()
                                      .changeTheme(ThemeMode.dark);
                                  break;
                                case ThemeMode.dark:
                                  context
                                      .read<ThemeCubit>()
                                      .changeTheme(ThemeMode.system);
                                  break;
                                case ThemeMode.system:
                                  context
                                      .read<ThemeCubit>()
                                      .changeTheme(ThemeMode.light);
                                  break;
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  // --- GENERAL SETTINGS CARD ---
                  Card(
                    child: Column(
                      children: [
                        ListTile(
                          leading: Icon(
                            Icons.category_outlined,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          title: Text(
                            AppLocalizations.of(context)
                                    ?.translate('categories') ??
                                'Categories',
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Text(AppLocalizations.of(context)
                                  ?.translate('manage_categories') ??
                              'Manage your expense and income categories'),
                          trailing:
                              const Icon(Icons.arrow_forward_ios, size: 16),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const CategoriesScreen(),
                              ),
                            );
                          },
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: Icon(
                            Icons.currency_exchange,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          title: Text(
                            AppLocalizations.of(context)
                                    ?.translate('currency') ??
                                'Currency',
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Text(
                              Currencies.currencies[settingsState.currency] ??
                                  'Afghan Afghani (؋)'),
                          trailing:
                              const Icon(Icons.arrow_forward_ios, size: 16),
                          onTap: () => _showCurrencyDialog(
                              context, settingsState.currency),
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: Icon(
                            Icons.calendar_today,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          title: Text(
                            AppLocalizations.of(context)
                                    ?.translate('calendar') ??
                                'Calendar',
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Text(calendar_constants.CalendarConstants
                                  .calendarNames[settingsState.calendarType] ??
                              'Shamsi (Solar)'),
                          trailing:
                              const Icon(Icons.arrow_forward_ios, size: 16),
                          onTap: () => _showCalendarDialog(
                              context, settingsState.calendarType),
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: Icon(
                            Icons.language,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          title: Text(
                            AppLocalizations.of(context)
                                    ?.translate('language') ??
                                'Language',
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle:
                              Text(_getLanguageName(settingsState.language)),
                          trailing:
                              const Icon(Icons.arrow_forward_ios, size: 16),
onTap: () => _showLanguageDialog(
                              context, settingsState.language),
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: Icon(
                            Icons.security,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          title: Text(
                            AppLocalizations.of(context)
                                    ?.translate('security') ??
                                'Security',
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Text(AppLocalizations.of(context)
                                  ?.translate('manage_security') ??
                              'Manage your security settings'),
                          trailing:
                              const Icon(Icons.arrow_forward_ios, size: 16),
                          onTap: () async {
                            final isVerified = await _verifyCredentials();
                            if (isVerified) {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      const EnterpriseSecuritySettingsScreen(),
                                ),
                              );
                            }
                          },
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: Icon(
                            Icons.file_download,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          title: Text(
                            AppLocalizations.of(context)
                                    ?.translate('export_data') ??
                                'Export Data',
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          trailing:
                              const Icon(Icons.arrow_forward_ios, size: 16),
                          onTap: () => _showExportOptionsDialog(context),
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: Icon(
                            Icons.delete_outline,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          title: Text(
                            AppLocalizations.of(context)?.translate('trash') ??
                                'Trash',
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Text(AppLocalizations.of(context)
                                  ?.translate('items_will_appear_here') ??
                              'Deleted items will appear here'),
                          trailing:
                              const Icon(Icons.arrow_forward_ios, size: 16),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const TrashScreen(),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  // --- ABOUT CARD ---
                  Card(
                    child: Column(
                      children: [
                        ListTile(
                          leading: Icon(
                            Icons.info_outline,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          title: Text(
                            AppLocalizations.of(context)?.translate('about') ??
                                'About',
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Text(AppLocalizations.of(context)
                                  ?.translate('version') ??
                              'Cache Note v1.0.0'),
                          onTap: () {
                            showAboutDialog(
                              context: context,
                              applicationName: 'Cache Note',
                              applicationVersion: '1.0.0',
                              applicationIcon: Icon(
                                Icons.account_balance_wallet,
                                size: 48,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                              children: [
                                Text(
                                  AppLocalizations.of(context)
                                          ?.translate('description') ??
                                      'A comprehensive expense and income tracking app for Afghanistan.',
                                ),
                              ],
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  // --- COMING SOON CARD ---
                  Card(
                    color: Theme.of(context)
                        .colorScheme
                        .secondaryContainer
                        .withOpacity(0.4),
                    child: Column(children: [
                      ListTile(
                          leading: const Icon(
                            Icons.next_plan_sharp,
                            size: 29,
                          ),
                          title: Text(
                            AppLocalizations.of(context)
                                    ?.translate('upcoming') ??
                                'Coming In Next Updates',
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 22,
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSecondaryContainer),
                          )),
                      const SizedBox(height: 16),
                      // --- BACKUP & SYNC ---
                      Card(
                        margin: const EdgeInsets.symmetric(horizontal: 8.0),
                        child: Column(
                          children: [
                            ListTile(
                              leading: const Icon(Icons.file_download),
                              title: Text(AppLocalizations.of(context)
                                      ?.translate('export_settings') ??
                                  'Export Settings'),
                              trailing:
                                  const Icon(Icons.arrow_forward_ios, size: 16),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        const ExportSettingsScreen(),
                                  ),
                                );
                              },
                            ),
                            const Divider(height: 1),
                            ListTile(
                              leading: const Icon(Icons.backup),
                              title: Text(AppLocalizations.of(context)
                                      ?.translate('backup') ??
                                  'Backup'),
                              subtitle: Text(AppLocalizations.of(context)
                                      ?.translate('auto_backup') ??
                                  'Auto Backup'),
                              trailing: Switch(
                                value:
                                    settingsState.autoBackupEnabled, // Updated
                                onChanged: (value) {
                                  // Updated
                                  context
                                      .read<SettingsBloc>()
                                      .add(UpdateAutoBackup(value));
                                },
                              ),
                            ),
                       const Divider(height: 1),
                        ListTile(
                          leading: Icon(
                            Icons.bar_chart_sharp,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          title: Text(
                            AppLocalizations.of(context)
                                    ?.translate('statistics') ??
                                'Statistics',
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Text(AppLocalizations.of(context)
                                  ?.translate('view_statistics') ??
                              'View expense and income statistics'),
                          trailing:
                              const Icon(Icons.arrow_forward_ios, size: 16),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const StatisticsScreen(),
                              ),
                            );
                          },
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: Icon(
                            Icons.analytics,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          title: Text(
                            AppLocalizations.of(context)
                                    ?.translate('financial_reports') ??
                                'Financial Reports',
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          trailing:
                              const Icon(Icons.arrow_forward_ios, size: 16),
                          onTap: () =>
                              _showComingSoonSnackBar(context),
                        ),
const Divider(height: 1),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      // --- REPORTS & PLANNING (excluding export data) ---
                      Card(
                        margin: const EdgeInsets.fromLTRB(8.0, 0, 8.0, 8.0),
                        child: Column(
                          children: [
                            ListTile(
                              leading: const Icon(Icons.analytics),
                              title: Text(AppLocalizations.of(context)
                                      ?.translate('financial_reports') ??
                                  'Financial Reports'),
                              trailing:
                                  const Icon(Icons.arrow_forward_ios, size: 16),
                              onTap: () =>
                                  _showComingSoonSnackBar(context), // Updated
                            ),
                            const Divider(height: 1),
                            ListTile(
                              leading: const Icon(Icons.account_balance),
                              title: Text(AppLocalizations.of(context)
                                      ?.translate('budget_planning') ??
                                  'Budget Planning'),
                              trailing:
                                  const Icon(Icons.arrow_forward_ios, size: 16),
                              onTap: () =>
                                  _showComingSoonSnackBar(context), // Updated
                            ),
                          ],
                        ),
                      ),
                    ]),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
