import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cash_notes/core/bloc/settings/settings_bloc.dart';
import 'package:cash_notes/core/bloc/settings/settings_state.dart';
import 'package:cash_notes/core/services/security_service.dart';
import 'package:cash_notes/core/localization/app_localizations.dart';

class SecuritySettingsScreen extends StatefulWidget {
  const SecuritySettingsScreen({super.key});

  @override
  State<SecuritySettingsScreen> createState() => _SecuritySettingsScreenState();
}

class _SecuritySettingsScreenState extends State<SecuritySettingsScreen> {
  bool _isBiometricEnabled = false;

  @override
  void initState() {
    super.initState();
    _loadSecuritySettings();
  }

  Future<void> _loadSecuritySettings() async {
    final biometricEnabled = await SecurityService.isBiometricEnabled();

    setState(() {
      _isBiometricEnabled = biometricEnabled;
    });
  }

  Future<void> _toggleBiometric(bool value) async {
    setState(() {
      _isBiometricEnabled = value;
    });

    await SecurityService.setBiometricEnabled(value);
    
    // If enabling biometric, check if it's available
    if (value) {
      final isAvailable = await SecurityService.isBiometricAvailable();
      if (!isAvailable) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                AppLocalizations.of(context)?.translate('biometric_not_available') ?? 
                'Biometric authentication is not available on this device',
              ),
            ),
          );
        }
        setState(() {
          _isBiometricEnabled = false;
        });
        await SecurityService.setBiometricEnabled(false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppLocalizations.of(context)?.translate('security') ?? 'Security',
        ),
      ),
      body: BlocBuilder<SettingsBloc, SettingsState>(
        builder: (context, state) {
          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocalizations.of(context)?.translate('security_settings') ?? 
                  'Security Settings',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 16),
                Card(
                  child: Column(
                    children: [
                      SwitchListTile(
                        title: Text(
                          AppLocalizations.of(context)?.translate('biometric_lock') ?? 
                          'Biometric Lock',
                        ),
                        subtitle: Text(
                          AppLocalizations.of(context)?.translate('use_fingerprint_face') ?? 
                          'Use fingerprint or face recognition to unlock the app',
                        ),
                        value: _isBiometricEnabled,
                        onChanged: _toggleBiometric,
                        secondary: Icon(
                          Icons.fingerprint,
                          color: _isBiometricEnabled 
                              ? Theme.of(context).colorScheme.primary 
                              : null,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  AppLocalizations.of(context)?.translate('recommended_settings') ?? 
                  'Recommended Settings',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 16),
                Card(
                  child: Column(
                    children: [
                      SwitchListTile(
                        title: Text(
                          AppLocalizations.of(context)?.translate('lock_on_resume') ?? 
                          'Lock on Resume',
                        ),
                        subtitle: Text(
                          AppLocalizations.of(context)?.translate('require_auth_return') ?? 
                          'Require authentication when returning to the app',
                        ),
                        value: true, // This would be loaded from settings
                        onChanged: (value) {
                          // Save setting
                        },
                      ),
                      const Divider(height: 1),
                      SwitchListTile(
                        title: Text(
                          AppLocalizations.of(context)?.translate('lock_after_timeout') ?? 
                          'Lock After Timeout',
                        ),
                        subtitle: Text(
                          AppLocalizations.of(context)?.translate('auto_lock_inactive') ?? 
                          'Automatically lock after period of inactivity',
                        ),
                        value: true, // This would be loaded from settings
                        onChanged: (value) {
                          // Save setting
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}