import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';
import 'package:cash_notes/core/services/enterprise_security_service.dart';
import 'package:cash_notes/core/utils/device_capabilities.dart';
import 'package:cash_notes/core/widgets/enhanced_pin_lock.dart';
import 'package:cash_notes/core/widgets/fixed_pin_lock.dart';
import 'package:cash_notes/core/widgets/password_reset_dialog.dart';
import 'package:cash_notes/core/localization/app_localizations.dart';

class ImprovedSecuritySettingsScreen extends StatefulWidget {
  final Function(Locale)? setLocale;
  
  const ImprovedSecuritySettingsScreen({super.key, this.setLocale});

  @override
  State<ImprovedSecuritySettingsScreen> createState() => _ImprovedSecuritySettingsScreenState();
}

class _ImprovedSecuritySettingsScreenState extends State<ImprovedSecuritySettingsScreen> {
  final EnterpriseSecurityService _securityService = EnterpriseSecurityService();
  
  bool _isLoading = true;
  bool _isLockEnabled = false;
  String _lockType = 'none';
  bool _lockOnResume = false;
  bool _lockAfterTimeout = false;
  int _timeoutDuration = 300; // 5 minutes in seconds
  bool _hasBackupPassword = false;
  String _backupPassword = '';
  
  // Device capability detection
  BiometricSupport? _biometricSupport;
  bool _isEmulator = false;
  List<AuthMethod> _availableMethods = [];

  @override
  void initState() {
    super.initState();
    _initializeSecuritySettings();
  }

  Future<void> _initializeSecuritySettings() async {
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
      
      // Check device capabilities
      _biometricSupport = await DeviceCapabilities.getBiometricSupport();
      _isEmulator = await DeviceCapabilities.checkIfEmulator();
      _availableMethods = await DeviceCapabilities.getRecommendedAuthMethods();
      
      // Check if backup password exists
      _hasBackupPassword = await _checkBackupPassword();
      
    } catch (e) {
      print('Error loading security settings: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<bool> _checkBackupPassword() async {
    // This would check if a backup password is set
    // For now, return false
    return false;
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
          const SnackBar(
            content: Text('Security settings saved successfully'),
          ),
        );
      }
    } catch (e) {
      print('Error saving security settings: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Error saving settings'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _showLockSetupDialog() async {
    final methods = _availableMethods.where((m) => m.isAvailable).toList();
    
    if (methods.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No authentication methods available')),
      );
      return;
    }

    String? selectedType = methods.first.type;

    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Choose Authentication Method'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: methods.map((method) {
            return RadioListTile<String>(
              title: Text(method.name),
              subtitle: Text(method.description),
              value: method.type,
              groupValue: selectedType,
              onChanged: (value) {
                setState(() {
                  selectedType = value!;
                });
              },
            );
          }).toList(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, {'type': selectedType, 'setupComplete': false}),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => _startLockSetup(selectedType!),
            child: const Text('Setup'),
          ),
        ],
      ),
    );

    if (result != null) {
      final setupComplete = result['setupComplete'] as bool;
      if (setupComplete) {
        setState(() {
          _lockType = result['type'] as String;
          _isLockEnabled = true;
        });
        await _saveSecuritySettings();
      }
    }
  }

  Future<void> _startLockSetup(String lockType) async {
    Navigator.pop(context);
    
    if (lockType == 'pin' || lockType == 'password') {
      final result = await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => FixedPINLockScreen(
            isNewPIN: true,
            onAuthenticationResult: (success) {
              Navigator.pop(context, {'type': lockType, 'setupComplete': success});
            },
          ),
        ),
      );
      
      if (result == null && mounted) {
        Navigator.pop(context, {'type': lockType, 'setupComplete': false});
      }
    } else if (lockType == 'biometric') {
      // Biometric setup - just enable it since it's handled by the device
      Navigator.pop(context, {'type': 'biometric', 'setupComplete': true});
    }
  }

  Future<void> _showPasswordResetDialog() async {
    // Show password reset dialog for PIN or password
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => PasswordResetDialog(
        resetType: _lockType == 'pin' ? 'pin' : 'password',
      ),
    );

    if (result == true) {
      // Settings were successfully reset
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Password reset completed'),
            backgroundColor: Colors.green,
          ),
        );
      }
    }
  }

  Future<void> _showBiometricSetupInstructions() async {
    if (_biometricSupport == null) return;

    String message;
    if (_isEmulator) {
      message = 'Biometric authentication is not available on Android emulators. '
                'This is normal as emulators don\'t have fingerprint sensors.\n\n'
                'Please use PIN or Password instead.';
    } else if (!_biometricSupport!.supported) {
      message = 'Your device does not support biometric authentication.\n\n'
                'Please use PIN or Password instead.';
    } else if (_biometricSupport!.availableTypes.isEmpty) {
      message = 'To use biometric authentication:\n\n'
                '1. Go to Device Settings\n'
                '2. Find Security or Biometrics\n'
                '3. Add fingerprint or face data\n'
                '4. Return to this app and try again';
    } else {
      message = 'Biometric authentication is available on your device.';
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Biometric Authentication'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Security Settings'),
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Security Settings'),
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
                title: const Text('Enable App Security'),
                subtitle: const Text('Require authentication to access the app'),
                value: _isLockEnabled,
                onChanged: (value) async {
                  setState(() {
                    _isLockEnabled = value;
                  });
                  
                  if (value && _lockType == 'none') {
                    await _showLockSetupDialog();
                  } else {
                    await _saveSecuritySettings();
                  }
                },
              ),
            ),

            if (_isLockEnabled) ...[
              const SizedBox(height: 16),
              
              // Device Capability Info
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: Icon(
                        Icons.info_outline,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      title: const Text('Device Capabilities'),
                      subtitle: Text(_getDeviceCapabilityMessage()),
                    ),
                    if (_biometricSupport != null && !_biometricSupport!.supported || 
                        _biometricSupport!.availableTypes.isEmpty)
                      ListTile(
                        leading: const Icon(Icons.help_outline, color: Colors.orange),
                        title: const Text('Biometric Setup Help'),
                        onTap: _showBiometricSetupInstructions,
                      ),
                  ],
                ),
              ),

              const SizedBox(height: 16),
              
              // Lock Type Selection
              Card(
                child: Column(
                  children: [
                    const ListTile(
                      title: Text('Authentication Method'),
                      subtitle: Text('Choose your preferred security method'),
                    ),
                    
                    // PIN Lock Option
                    RadioListTile<String>(
                      title: const Row(
                        children: [
                          Icon(Icons.lock_outline),
                          SizedBox(width: 8),
                          Text('PIN Lock'),
                        ],
                      ),
                      subtitle: const Text('4-15 digit PIN code'),
                      value: 'pin',
                      groupValue: _lockType,
                      onChanged: (value) async {
                        setState(() {
                          _lockType = value!;
                        });
                        await _showLockSetupDialog();
                      },
                    ),
                    
                    // Password Option
                    RadioListTile<String>(
                      title: const Row(
                        children: [
                          Icon(Icons.password),
                          SizedBox(width: 8),
                          Text('Password'),
                        ],
                      ),
                      subtitle: const Text('4-15 character alphanumeric password'),
                      value: 'password',
                      groupValue: _lockType,
                      onChanged: (value) async {
                        setState(() {
                          _lockType = value!;
                        });
                        await _showLockSetupDialog();
                      },
                    ),
                    
                    // Biometric Option (only if available)
                    if (_biometricSupport?.supported == true && _biometricSupport!.availableTypes.isNotEmpty)
                      RadioListTile<String>(
                        title: const Row(
                          children: [
                            Icon(Icons.fingerprint),
                            SizedBox(width: 8),
                            Text('Biometric Lock'),
                          ],
                        ),
                        subtitle: Text(_getBiometricDescription()),
                        value: 'biometric',
                        groupValue: _lockType,
                        onChanged: (value) async {
                          setState(() {
                            _lockType = value!;
                          });
                          await _saveSecuritySettings();
                        },
                      ),
                    
                    // Biometric Not Available Message
                    if (_biometricSupport?.supported == false || 
                        _biometricSupport?.availableTypes.isEmpty == true)
                      const ListTile(
                        leading: Icon(Icons.block, color: Colors.grey),
                        title: Text('Biometric Lock'),
                        subtitle: Text('Not available on this device'),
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
                      title: const Text('Lock on App Resume'),
                      subtitle: const Text('Require authentication when returning to the app'),
                      value: _lockOnResume,
                      onChanged: (value) {
                        setState(() {
                          _lockOnResume = value;
                        });
                      },
                    ),
                    
                    SwitchListTile(
                      title: const Text('Lock After Inactivity'),
                      subtitle: const Text('Lock app after period of inactivity'),
                      value: _lockAfterTimeout,
                      onChanged: (value) {
                        setState(() {
                          _lockAfterTimeout = value;
                        });
                      },
                    ),
                    
                    if (_lockAfterTimeout)
                      ListTile(
                        title: const Text('Timeout Duration'),
                        subtitle: Text('${(_timeoutDuration / 60).toInt()} minutes'),
                        onTap: _showTimeoutDialog,
                      ),
                  ],
                ),
              ),

              const SizedBox(height: 16),
              
              // Backup Options
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.backup, color: Colors.blue),
                      title: const Text('Backup Authentication'),
                      subtitle: Text(_hasBackupPassword ? 'Backup password set' : 'No backup configured'),
                      onTap: _showBackupPasswordDialog,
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
                      leading: const Icon(Icons.lock_reset, color: Colors.blue),
                      title: const Text('Reset PIN/Password'),
                      subtitle: const Text('Change your current authentication method'),
                      onTap: _showPasswordResetDialog,
                    ),
                    
                    ListTile(
                      leading: const Icon(Icons.refresh, color: Colors.orange),
                      title: const Text('Reset Authentication'),
                      subtitle: const Text('Clear current lock and set up a new one'),
                      onTap: _showLockSetupDialog,
                    ),
                    
                    ListTile(
                      leading: const Icon(Icons.delete_forever, color: Colors.red),
                      title: const Text('Disable Security'),
                      subtitle: const Text('Turn off all security features'),
                      onTap: _showDisableSecurityDialog,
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
                          'Security Information',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Your security settings are stored locally on your device. '
                      'The app will never transmit your PIN, password, or biometric data to external servers.',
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

  String _getDeviceCapabilityMessage() {
    if (_isEmulator) {
      return 'Running on emulator - biometric authentication not available';
    } else if (_biometricSupport?.supported == false) {
      return 'Device does not support biometric authentication';
    } else if (_biometricSupport?.availableTypes.isEmpty == true) {
      return 'Biometric data not enrolled on device';
    } else if (_biometricSupport?.availableTypes.isNotEmpty == true) {
      return 'Biometric authentication is available';
    }
    return 'Checking device capabilities...';
  }

  String _getBiometricDescription() {
    if (_biometricSupport?.availableTypes.isNotEmpty != true) return 'Biometric authentication';
    
    final hasFingerprint = _biometricSupport!.availableTypes.contains(BiometricType.fingerprint);
    final hasFace = _biometricSupport!.availableTypes.contains(BiometricType.face);
    
    if (hasFingerprint && hasFace) {
      return 'Use fingerprint or face recognition';
    } else if (hasFingerprint) {
      return 'Use fingerprint authentication';
    } else if (hasFace) {
      return 'Use face recognition';
    }
    return 'Biometric authentication available';
  }

  Future<void> _showTimeoutDialog() async {
    final durations = [60, 300, 600, 900, 1800]; // 1, 5, 10, 15, 30 minutes
    
    final result = await showDialog<int>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Timeout Duration'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: durations.map((seconds) => RadioListTile<int>(
            title: Text('${(seconds / 60).toInt()} minutes'),
            value: seconds,
            groupValue: _timeoutDuration,
            onChanged: (value) => Navigator.pop(context, value),
          )).toList(),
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

  Future<void> _showBackupPasswordDialog() async {
    // Implementation for backup password setup
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Backup Authentication'),
        content: const Text('Backup password feature coming soon!'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Future<void> _showDisableSecurityDialog() async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Disable Security'),
        content: const Text('Are you sure you want to disable all security features? This will allow anyone to access your financial data without authentication.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Disable'),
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