import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cash_notes/core/bloc/settings/settings_bloc.dart';
import 'package:cash_notes/core/bloc/settings/settings_event.dart';
import 'package:cash_notes/core/bloc/settings/settings_state.dart';
import 'package:cash_notes/core/services/enterprise_security_service.dart';
import 'package:cash_notes/core/widgets/pin_lock.dart';
import 'package:cash_notes/core/widgets/pattern_lock.dart';
import 'package:cash_notes/core/localization/app_localizations.dart';

class EnterpriseSecuritySettingsScreen extends StatefulWidget {
  const EnterpriseSecuritySettingsScreen({super.key});

  @override
  State<EnterpriseSecuritySettingsScreen> createState() => _EnterpriseSecuritySettingsScreenState();
}

class _EnterpriseSecuritySettingsScreenState extends State<EnterpriseSecuritySettingsScreen> {
  final EnterpriseSecurityService _securityService = EnterpriseSecurityService();
  bool _isLockEnabled = false;
  String _lockType = 'none';
  bool _lockOnResume = false;
  bool _lockAfterTimeout = false;
  int _timeoutDuration = 300; // 5 minutes
  int _maxFailedAttempts = 5;
  int _lockoutDuration = 30; // 30 minutes

  @override
  void initState() {
    super.initState();
    _loadSecuritySettings();
  }

  Future<void> _loadSecuritySettings() async {
    await _securityService.initialize();
    
    setState(() {
      _isLockEnabled = _securityService.isLockEnabled();
      _lockType = _securityService.getLockType();
      _lockOnResume = _securityService.isLockOnResumeEnabled();
      _lockAfterTimeout = _securityService.isLockAfterTimeoutEnabled();
      _timeoutDuration = _securityService.getTimeoutDuration();
      _maxFailedAttempts = _securityService.getMaxFailedAttempts();
      _lockoutDuration = _securityService.getLockoutDuration();
    });
  }

  Future<void> _toggleLock(bool value) async {
    setState(() {
      _isLockEnabled = value;
    });

    await _securityService.setLockEnabled(value);
  }

  Future<void> _setLockType(String type) async {
    setState(() {
      _lockType = type;
    });

    await _securityService.setLockType(type);
    
    // If setting to PIN or Pattern, show setup screen
    if (type == 'pin' && context.mounted) {
      await _setupPIN();
    } else if (type == 'pattern' && context.mounted) {
      await _setupPattern();
    }
  }

  Future<void> _setupPIN() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PINLockScreen(
          isNewPIN: true,
          onAuthenticationResult: (result) {
            Navigator.pop(context, result);
          },
        ),
      ),
    );

    if (result != true) {
      // Reset to previous lock type if setup failed
      setState(() {
        _lockType = _securityService.getLockType();
      });
    }
  }

  Future<void> _setupPattern() async {
    String? newPattern;
    
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PatternLockScreen(
          isNewPattern: true,
          onPatternCompleted: (pattern) {
            newPattern = pattern;
            Navigator.pop(context);
          },
        ),
      ),
    );

    if (newPattern != null) {
      await _securityService.savePattern(newPattern!);
    } else {
      // Reset to previous lock type if setup failed
      setState(() {
        _lockType = _securityService.getLockType();
      });
    }
  }

  Future<void> _toggleLockOnResume(bool value) async {
    setState(() {
      _lockOnResume = value;
    });

    await _securityService.setLockOnResume(value);
  }

  Future<void> _toggleLockAfterTimeout(bool value) async {
    setState(() {
      _lockAfterTimeout = value;
    });

    await _securityService.setLockAfterTimeout(value);
  }

  Future<void> _setTimeoutDuration(int seconds) async {
    setState(() {
      _timeoutDuration = seconds;
    });

    await _securityService.setTimeoutDuration(seconds);
  }

  Future<void> _setMaxFailedAttempts(int attempts) async {
    setState(() {
      _maxFailedAttempts = attempts;
    });

    await _securityService.setMaxFailedAttempts(attempts);
  }

  Future<void> _setLockoutDuration(int minutes) async {
    setState(() {
      _lockoutDuration = minutes;
    });

    await _securityService.setLockoutDuration(minutes);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppLocalizations.of(context)?.translate('security_settings') ?? 'Security Settings',
        ),
      ),
      body: BlocBuilder<SettingsBloc, SettingsState>(
        builder: (context, state) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Lock Settings Section
                Text(
                  AppLocalizations.of(context)?.translate('lock_settings') ?? 'Lock Settings',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 16),
                Card(
                  child: Column(
                    children: [
                      SwitchListTile(
                        title: Text(
                          AppLocalizations.of(context)?.translate('enable_lock') ?? 'Enable Lock',
                        ),
                        subtitle: Text(
                          AppLocalizations.of(context)?.translate('require_authentication') ?? 
                          'Require authentication to access the app',
                        ),
                        value: _isLockEnabled,
                        onChanged: _toggleLock,
                      ),
                      const Divider(height: 1),
                      if (_isLockEnabled) ...[
                        ListTile(
                          title: Text(
                            AppLocalizations.of(context)?.translate('lock_type') ?? 'Lock Type',
                          ),
                          subtitle: Text(
                            _getLockTypeDisplayName(_lockType),
                          ),
                          trailing: DropdownButton<String>(
                            value: _lockType,
                            items: [
                              DropdownMenuItem(
                                value: 'none',
                                child: Text(
                                  AppLocalizations.of(context)?.translate('none') ?? 'None',
                                ),
                              ),
                              DropdownMenuItem(
                                value: 'pin',
                                child: Text(
                                  AppLocalizations.of(context)?.translate('pin') ?? 'PIN',
                                ),
                              ),
                              DropdownMenuItem(
                                value: 'pattern',
                                child: Text(
                                  AppLocalizations.of(context)?.translate('pattern') ?? 'Pattern',
                                ),
                              ),
                              DropdownMenuItem(
                                value: 'biometric',
                                child: Text(
                                  AppLocalizations.of(context)?.translate('biometric') ?? 'Biometric',
                                ),
                              ),
                            ],
                            onChanged: (String? value) {
                              if (value != null) {
                                _setLockType(value);
                              }
                            },
                          ),
                        ),
                        const Divider(height: 1),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                // Enterprise Security Features Section
                Text(
                  AppLocalizations.of(context)?.translate('enterprise_features') ?? 'Enterprise Features',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 16),
                Card(
                  child: Column(
                    children: [
                      SwitchListTile(
                        title: Text(
                          AppLocalizations.of(context)?.translate('lock_on_resume') ?? 'Lock on Resume',
                        ),
                        subtitle: Text(
                          AppLocalizations.of(context)?.translate('require_auth_return') ?? 
                          'Require authentication when returning to the app',
                        ),
                        value: _lockOnResume,
                        onChanged: _toggleLockOnResume,
                      ),
                      const Divider(height: 1),
                      SwitchListTile(
                        title: Text(
                          AppLocalizations.of(context)?.translate('lock_after_timeout') ?? 'Lock After Timeout',
                        ),
                        subtitle: Text(
                          AppLocalizations.of(context)?.translate('auto_lock_inactive') ?? 
                          'Automatically lock after period of inactivity',
                        ),
                        value: _lockAfterTimeout,
                        onChanged: _toggleLockAfterTimeout,
                      ),
                      if (_lockAfterTimeout) ...[
                        const Divider(height: 1),
                        ListTile(
                          title: Text(
                            AppLocalizations.of(context)?.translate('timeout_duration') ?? 'Timeout Duration',
                          ),
                          subtitle: Text(
                            '${_timeoutDuration ~/ 60}:${(_timeoutDuration % 60).toString().padLeft(2, '0')} minutes',
                          ),
                          trailing: IconButton(
                            icon: const Icon(Icons.edit),
                            onPressed: () => _showTimeoutDurationDialog(context),
                          ),
                        ),
                      ],
                      const Divider(height: 1),
                      ListTile(
                        title: Text(
                          AppLocalizations.of(context)?.translate('max_failed_attempts') ?? 'Max Failed Attempts',
                        ),
                        subtitle: Text(
                          '$_maxFailedAttempts ${AppLocalizations.of(context)?.translate('attempts') ?? 'attempts'}',
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.edit),
                          onPressed: () => _showMaxFailedAttemptsDialog(context),
                        ),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        title: Text(
                          AppLocalizations.of(context)?.translate('lockout_duration') ?? 'Lockout Duration',
                        ),
                        subtitle: Text(
                          '$_lockoutDuration ${AppLocalizations.of(context)?.translate('minutes') ?? 'minutes'}',
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.edit),
                          onPressed: () => _showLockoutDurationDialog(context),
                        ),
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

  String _getLockTypeDisplayName(String lockType) {
    switch (lockType) {
      case 'pin':
        return AppLocalizations.of(context)?.translate('pin') ?? 'PIN';
      case 'pattern':
        return AppLocalizations.of(context)?.translate('pattern') ?? 'Pattern';
      case 'biometric':
        return AppLocalizations.of(context)?.translate('biometric') ?? 'Biometric';
      default:
        return AppLocalizations.of(context)?.translate('none') ?? 'None';
    }
  }

  void _showTimeoutDurationDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          AppLocalizations.of(context)?.translate('set_timeout_duration') ?? 'Set Timeout Duration',
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text('1 ${AppLocalizations.of(context)?.translate('minute') ?? 'minute'}'),
              onTap: () {
                _setTimeoutDuration(60);
                Navigator.pop(context);
              },
            ),
            ListTile(
              title: Text('2 ${AppLocalizations.of(context)?.translate('minutes') ?? 'minutes'}'),
              onTap: () {
                _setTimeoutDuration(120);
                Navigator.pop(context);
              },
            ),
            ListTile(
              title: Text('5 ${AppLocalizations.of(context)?.translate('minutes') ?? 'minutes'}'),
              onTap: () {
                _setTimeoutDuration(300);
                Navigator.pop(context);
              },
            ),
            ListTile(
              title: Text('10 ${AppLocalizations.of(context)?.translate('minutes') ?? 'minutes'}'),
              onTap: () {
                _setTimeoutDuration(600);
                Navigator.pop(context);
              },
            ),
            ListTile(
              title: Text('15 ${AppLocalizations.of(context)?.translate('minutes') ?? 'minutes'}'),
              onTap: () {
                _setTimeoutDuration(900);
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showMaxFailedAttemptsDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          AppLocalizations.of(context)?.translate('set_max_failed_attempts') ?? 'Set Max Failed Attempts',
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('3'),
              onTap: () {
                _setMaxFailedAttempts(3);
                Navigator.pop(context);
              },
            ),
            ListTile(
              title: const Text('5'),
              onTap: () {
                _setMaxFailedAttempts(5);
                Navigator.pop(context);
              },
            ),
            ListTile(
              title: const Text('10'),
              onTap: () {
                _setMaxFailedAttempts(10);
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showLockoutDurationDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          AppLocalizations.of(context)?.translate('set_lockout_duration') ?? 'Set Lockout Duration',
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text('10 ${AppLocalizations.of(context)?.translate('minutes') ?? 'minutes'}'),
              onTap: () {
                _setLockoutDuration(10);
                Navigator.pop(context);
              },
            ),
            ListTile(
              title: Text('30 ${AppLocalizations.of(context)?.translate('minutes') ?? 'minutes'}'),
              onTap: () {
                _setLockoutDuration(30);
                Navigator.pop(context);
              },
            ),
            ListTile(
              title: Text('1 ${AppLocalizations.of(context)?.translate('hour') ?? 'hour'}'),
              onTap: () {
                _setLockoutDuration(60);
                Navigator.pop(context);
              },
            ),
            ListTile(
              title: Text('2 ${AppLocalizations.of(context)?.translate('hours') ?? 'hours'}'),
              onTap: () {
                _setLockoutDuration(120);
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }
}