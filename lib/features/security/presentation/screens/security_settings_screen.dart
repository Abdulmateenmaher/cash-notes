import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';
import 'package:cash_notes/core/services/enterprise_security_service.dart';
import 'package:cash_notes/core/services/security_service.dart';
import 'package:cash_notes/core/widgets/pin_lock.dart';
import 'package:cash_notes/core/widgets/pattern_lock.dart';
import 'package:cash_notes/core/localization/app_localizations.dart';

class SecuritySettingsScreen extends StatefulWidget {
  final Function(Locale)? setLocale;
  
  const SecuritySettingsScreen({super.key, this.setLocale});

  @override
  State<SecuritySettingsScreen> createState() => _SecuritySettingsScreenState();
}

class _SecuritySettingsScreenState extends State<SecuritySettingsScreen> {
  final EnterpriseSecurityService _securityService = EnterpriseSecurityService();
  
  bool _isLoading = true;
  bool _isLockEnabled = false;
  String _lockType = 'none';
  bool _lockOnResume = false;
  bool _lockAfterTimeout = false;
  int _timeoutDuration = 300; // 5 minutes in seconds
  bool _biometricAvailable = false;
  List<BiometricType> _availableBiometrics = [];

  @override
  void initState() {
    super.initState();
    _loadSecuritySettings();
  }

  Future<void> _loadSecuritySettings() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Load security settings
      _isLockEnabled = _securityService.isLockEnabled();
      _lockType = _securityService.getLockType();
      _lockOnResume = _securityService.isLockOnResumeEnabled();
      _lockAfterTimeout = _securityService.isLockAfterTimeoutEnabled();
      _timeoutDuration = _securityService.getTimeoutDuration();
      
      // Check biometric availability
      _biometricAvailable = await SecurityService.isBiometricAvailable();
      _availableBiometrics = await SecurityService.getAvailableBiometrics();
    } catch (e) {
      print('Error loading security settings: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _saveSecuritySettings() async {
    try {
      await _securityService.setLockEnabled(_isLockEnabled);
      await _securityService.setLockType(_lockType);
      await _securityService.setLockOnResume(_lockOnResume);
      await _securityService.setLockAfterTimeout(_lockAfterTimeout);
      await _securityService.setTimeoutDuration(_timeoutDuration);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context)?.translate('settings_saved') ?? 
              'Security settings saved successfully'
            ),
          ),
        );
      }
    } catch (e) {
      print('Error saving security settings: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context)?.translate('error_saving_settings') ?? 
              'Error saving settings'
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _showLockSetupDialog() async {
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => _LockSetupDialog(),
    );

    if (result != null && mounted) {
      final lockType = result['type'] as String;
      final setupComplete = result['setupComplete'] as bool;
      
      if (setupComplete) {
        setState(() {
          _lockType = lockType;
          _isLockEnabled = true;
        });
        await _saveSecuritySettings();
      }
    }
  }

  String _getBiometricTypeString() {
    if (_availableBiometrics.contains(BiometricType.face)) {
      return 'Face ID';
    } else if (_availableBiometrics.contains(BiometricType.fingerprint)) {
      return 'Fingerprint';
    } else if (_availableBiometrics.contains(BiometricType.iris)) {
      return 'Iris';
    }
    return 'Biometric';
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(
          title: Text(
            AppLocalizations.of(context)?.translate('security_settings') ?? 
            'Security Settings'
          ),
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppLocalizations.of(context)?.translate('security_settings') ?? 
          'Security Settings'
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _saveSecuritySettings,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Security Enable/Disable
            Card(
              child: SwitchListTile(
                title: Text(
                  AppLocalizations.of(context)?.translate('enable_security') ?? 
                  'Enable App Security'
                ),
                subtitle: Text(
                  AppLocalizations.of(context)?.translate('enable_security_desc') ?? 
                  'Require authentication to access the app'
                ),
                value: _isLockEnabled,
                onChanged: (value) async {
                  setState(() {
                    _isLockEnabled = value;
                  });
                  
                  if (value && _lockType == 'none') {
                    // Show lock setup if no lock type selected
                    await _showLockSetupDialog();
                  } else {
                    await _saveSecuritySettings();
                  }
                },
              ),
            ),

            if (_isLockEnabled) ...[
              const SizedBox(height: 16),
              
              // Lock Type Selection
              Card(
                child: Column(
                  children: [
                    ListTile(
                      title: Text(
                        AppLocalizations.of(context)?.translate('lock_type') ?? 
                        'Lock Type'
                      ),
                      subtitle: Text(
                        AppLocalizations.of(context)?.translate('lock_type_desc') ?? 
                        'Choose your preferred authentication method'
                      ),
                    ),
                    
                    // PIN Lock Option
                    RadioListTile<String>(
                      title: Row(
                        children: [
                          const Icon(Icons.lock_outline),
                          const SizedBox(width: 8),
                          Text(
                            AppLocalizations.of(context)?.translate('pin_lock') ?? 
                            'PIN Lock'
                          ),
                        ],
                      ),
                      subtitle: Text(
                        AppLocalizations.of(context)?.translate('pin_lock_desc') ?? 
                        '6-digit PIN code'
                      ),
                      value: 'pin',
                      groupValue: _lockType,
                      onChanged: (value) async {
                        setState(() {
                          _lockType = value!;
                        });
                        await _showLockSetupDialog();
                      },
                    ),
                    
                    // Pattern Lock Option
                    RadioListTile<String>(
                      title: Row(
                        children: [
                          const Icon(Icons.grid_view),
                          const SizedBox(width: 8),
                          Text(
                            AppLocalizations.of(context)?.translate('pattern_lock') ?? 
                            'Pattern Lock'
                          ),
                        ],
                      ),
                      subtitle: Text(
                        AppLocalizations.of(context)?.translate('pattern_lock_desc') ?? 
                        'Custom unlock pattern'
                      ),
                      value: 'pattern',
                      groupValue: _lockType,
                      onChanged: (value) async {
                        setState(() {
                          _lockType = value!;
                        });
                        await _showLockSetupDialog();
                      },
                    ),
                    
                    // Biometric Lock Option (if available)
                    if (_biometricAvailable)
                      RadioListTile<String>(
                        title: Row(
                          children: [
                            const Icon(Icons.fingerprint),
                            const SizedBox(width: 8),
                            Text(
                              AppLocalizations.of(context)?.translate('biometric_lock') ?? 
                              'Biometric Lock'
                            ),
                          ],
                        ),
                        subtitle: Text(
                          '${AppLocalizations.of(context)?.translate('biometric_lock_desc') ?? 'Use'} ${_getBiometricTypeString()}',
                        ),
                        value: 'biometric',
                        groupValue: _lockType,
                        onChanged: (value) async {
                          setState(() {
                            _lockType = value!;
                          });
                          await _saveSecuritySettings();
                        },
                      ),
                  ],
                ),
              ),

              const SizedBox(height: 16),
              
              // Lock Triggers
              Card(
                child: Column(
                  children: [
                    SwitchListTile(
                      title: Text(
                        AppLocalizations.of(context)?.translate('lock_on_resume') ?? 
                        'Lock on App Resume'
                      ),
                      subtitle: Text(
                        AppLocalizations.of(context)?.translate('lock_on_resume_desc') ?? 
                        'Require authentication when returning to the app'
                      ),
                      value: _lockOnResume,
                      onChanged: (value) {
                        setState(() {
                          _lockOnResume = value;
                        });
                      },
                    ),
                    
                    SwitchListTile(
                      title: Text(
                        AppLocalizations.of(context)?.translate('lock_after_timeout') ?? 
                        'Lock After Inactivity'
                      ),
                      subtitle: Text(
                        AppLocalizations.of(context)?.translate('lock_after_timeout_desc') ?? 
                        'Lock app after period of inactivity'
                      ),
                      value: _lockAfterTimeout,
                      onChanged: (value) {
                        setState(() {
                          _lockAfterTimeout = value;
                        });
                      },
                    ),
                    
                    if (_lockAfterTimeout)
                      ListTile(
                        title: Text(
                          AppLocalizations.of(context)?.translate('timeout_duration') ?? 
                          'Timeout Duration'
                        ),
                        subtitle: Text(
                          '${(_timeoutDuration / 60).toInt()} ${AppLocalizations.of(context)?.translate('minutes') ?? 'minutes'}'
                        ),
                        onTap: () => _showTimeoutDialog(),
                      ),
                  ],
                ),
              ),

              const SizedBox(height: 16),
              
              // Security Actions
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.refresh, color: Colors.orange),
                      title: Text(
                        AppLocalizations.of(context)?.translate('reset_lock') ?? 
                        'Reset Lock'
                      ),
                      subtitle: Text(
                        AppLocalizations.of(context)?.translate('reset_lock_desc') ?? 
                        'Clear current lock and set up a new one'
                      ),
                      onTap: _showLockSetupDialog,
                    ),
                    
                    ListTile(
                      leading: const Icon(Icons.delete_forever, color: Colors.red),
                      title: Text(
                        AppLocalizations.of(context)?.translate('disable_security') ?? 
                        'Disable Security'
                      ),
                      subtitle: Text(
                        AppLocalizations.of(context)?.translate('disable_security_desc') ?? 
                        'Turn off all security features'
                      ),
                      onTap: () => _showDisableSecurityDialog(),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 32),
            
            // Security Information
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.info_outline,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          AppLocalizations.of(context)?.translate('security_info') ?? 
                          'Security Information',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      AppLocalizations.of(context)?.translate('security_info_desc') ?? 
                      'Your security settings are stored locally on your device. The app will never transmit your PIN, pattern, or biometric data to external servers.',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showTimeoutDialog() async {
    final result = await showDialog<int>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          AppLocalizations.of(context)?.translate('select_timeout') ?? 
          'Select Timeout Duration'
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Choose how long to wait before locking the app:'),
            const SizedBox(height: 16),
            ...[
              60,  // 1 minute
              300, // 5 minutes
              600, // 10 minutes
              900, // 15 minutes
              1800, // 30 minutes
            ].map((seconds) => RadioListTile<int>(
              title: Text('${(seconds / 60).toInt()} minutes'),
              value: seconds,
              groupValue: _timeoutDuration,
              onChanged: (value) => Navigator.pop(context, value),
            )),
          ],
        ),
      ),
    );

    if (result != null) {
      setState(() {
        _timeoutDuration = result;
      });
      await _saveSecuritySettings();
    }
  }

  Future<void> _showDisableSecurityDialog() async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          AppLocalizations.of(context)?.translate('disable_security') ?? 
          'Disable Security'
        ),
        content: Text(
          AppLocalizations.of(context)?.translate('disable_security_warning') ?? 
          'Are you sure you want to disable all security features? This will allow anyone to access your financial data without authentication.'
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(
              AppLocalizations.of(context)?.translate('cancel') ?? 
              'Cancel'
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: Text(
              AppLocalizations.of(context)?.translate('disable') ?? 
              'Disable'
            ),
          ),
        ],
      ),
    );

    if (result == true) {
      setState(() {
        _isLockEnabled = false;
        _lockType = 'none';
      });
      await _saveSecuritySettings();
    }
  }
}

class _LockSetupDialog extends StatefulWidget {
  @override
  State<_LockSetupDialog> createState() => _LockSetupDialogState();
}

class _LockSetupDialogState extends State<_LockSetupDialog> {
  String _selectedLockType = 'pin';
  final EnterpriseSecurityService _securityService = EnterpriseSecurityService();

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        AppLocalizations.of(context)?.translate('choose_lock_type') ?? 
        'Choose Lock Type'
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          RadioListTile<String>(
            title: Row(
              children: [
                const Icon(Icons.lock_outline),
                const SizedBox(width: 8),
                Text(
                  AppLocalizations.of(context)?.translate('pin_lock') ?? 
                  'PIN Lock'
                ),
              ],
            ),
            value: 'pin',
            groupValue: _selectedLockType,
            onChanged: (value) {
              setState(() {
                _selectedLockType = value!;
              });
            },
          ),
          
          RadioListTile<String>(
            title: Row(
              children: [
                const Icon(Icons.grid_view),
                const SizedBox(width: 8),
                Text(
                  AppLocalizations.of(context)?.translate('pattern_lock') ?? 
                  'Pattern Lock'
                ),
              ],
            ),
            value: 'pattern',
            groupValue: _selectedLockType,
            onChanged: (value) {
              setState(() {
                _selectedLockType = value!;
              });
            },
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, {'type': _selectedLockType, 'setupComplete': false}),
          child: Text(
            AppLocalizations.of(context)?.translate('cancel') ?? 
            'Cancel'
          ),
        ),
        TextButton(
          onPressed: () => _startLockSetup(),
          child: Text(
            AppLocalizations.of(context)?.translate('setup') ?? 
            'Setup'
          ),
        ),
      ],
    );
  }

  Future<void> _startLockSetup() async {
    Navigator.pop(context);
    
    if (_selectedLockType == 'pin') {
      // Show PIN setup
      final result = await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => PINLockScreen(
            isNewPIN: true,
            onAuthenticationResult: (success) {
              Navigator.pop(context, {'type': 'pin', 'setupComplete': success});
            },
          ),
        ),
      );
      
      if (result == null && mounted) {
        Navigator.pop(context, {'type': 'pin', 'setupComplete': false});
      }
    } else if (_selectedLockType == 'pattern') {
      // Show Pattern setup
      final result = await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => PatternLockScreen(
            isNewPattern: true,
            onPatternCompleted: (pattern) async {
              await _securityService.savePattern(pattern);
              if (mounted) {
                Navigator.pop(context, {'type': 'pattern', 'setupComplete': true});
              }
            },
          ),
        ),
      );
      
      if (result == null && mounted) {
        Navigator.pop(context, {'type': 'pattern', 'setupComplete': false});
      }
    }
  }
}