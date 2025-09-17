// settings_screen.dart

import 'package:cash_notes/main.dart';
import 'package:cash_notes/core/constants/currencies.dart';
import 'package:cash_notes/core/localization/app_localizations.dart';
import 'package:cash_notes/core/theme/theme_cubit.dart';
import 'package:cash_notes/core/widgets/custom_app_bar.dart';
import 'package:cash_notes/core/bloc/settings/settings_bloc.dart';
import 'package:cash_notes/core/bloc/settings/settings_state.dart';
import 'package:cash_notes/core/bloc/settings/settings_event.dart';
import 'package:cash_notes/core/constants/calendars.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SettingsScreen extends StatefulWidget {
  final ScrollController? scrollController;
  const SettingsScreen({super.key, this.scrollController});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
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

  void _showCalendarDialog(BuildContext context, CalendarType currentCalendar) {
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
              leading: currentCalendar == CalendarType.gregorian
                  ? const Icon(Icons.check, color: Colors.green)
                  : null,
              onTap: () {
                context
                    .read<SettingsBloc>()
                    .add(UpdateCalendarType(CalendarType.gregorian));
                Navigator.pop(context);
              },
            ),
            ListTile(
              title: const Text('Shamsi (Solar)'),
              leading: currentCalendar == CalendarType.shamsi
                  ? const Icon(Icons.check, color: Colors.green)
                  : null,
              onTap: () {
                context
                    .read<SettingsBloc>()
                    .add(UpdateCalendarType(CalendarType.shamsi));
                Navigator.pop(context);
              },
            ),
            ListTile(
              title: const Text('Hijri (Lunar)'),
              leading: currentCalendar == CalendarType.qamari
                  ? const Icon(Icons.check, color: Colors.green)
                  : null,
              onTap: () {
                context
                    .read<SettingsBloc>()
                    .add(UpdateCalendarType(CalendarType.qamari));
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
                if (mounted) {
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(builder: (context) => const MyApp()),
                    (route) => false,
                  );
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
                          subtitle: Text(CalendarConstants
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
                              leading: const Icon(Icons.cloud_sync),
                              title: Text(AppLocalizations.of(context)
                                      ?.translate('data_sync') ??
                                  'Data Sync'),
                              trailing:
                                  const Icon(Icons.arrow_forward_ios, size: 16),
                              onTap: () =>
                                  _showComingSoonSnackBar(context), // Updated
                            ),
                            const Divider(height: 1),
                            ListTile(
                              leading: const Icon(Icons.security),
                              title: Text(AppLocalizations.of(context)
                                      ?.translate('security') ??
                                  'Security'),
                              trailing:
                                  const Icon(Icons.arrow_forward_ios, size: 16),
                              onTap: () =>
                                  _showComingSoonSnackBar(context), // Updated
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      // --- REPORTS & PLANNING ---
                      Card(
                        margin: const EdgeInsets.fromLTRB(8.0, 0, 8.0, 8.0),
                        child: Column(
                          children: [
                            ListTile(
                              leading: const Icon(Icons.file_download),
                              title: Text(AppLocalizations.of(context)
                                      ?.translate('export_data') ??
                                  'Export Data'),
                              trailing:
                                  const Icon(Icons.arrow_forward_ios, size: 16),
                              onTap: () =>
                                  _showComingSoonSnackBar(context), // Updated
                            ),
                            const Divider(height: 1),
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
