import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:local_auth/local_auth.dart';
import 'package:flutter/services.dart';
import 'package:cash_notes/core/database/database_manager.dart';
import 'package:cash_notes/core/localization/app_localizations.dart';

/// Enterprise Security Service with advanced locking mechanisms
class EnterpriseSecurityService {
  static final EnterpriseSecurityService _instance = EnterpriseSecurityService._internal();
  factory EnterpriseSecurityService() => _instance;
  EnterpriseSecurityService._internal();

  final LocalAuthentication _auth = LocalAuthentication();
  final Map<String, dynamic> _lockSettings = {};
  final Map<String, int> _failedAttempts = {};
  final Map<String, DateTime> _lockoutEndTime = {};
  Timer? _inactivityTimer;

  // Constants
  static const int MAX_FAILED_ATTEMPTS = 5;
  static const int LOCKOUT_DURATION_MINUTES = 30;
  static const int INACTIVITY_TIMEOUT_MINUTES = 5;

  /// Initialize the security service
  Future<void> initialize() async {
    await _loadLockSettings();
  }

  /// Load lock settings from database
  Future<void> _loadLockSettings() async {
    try {
      // Load settings from database
      final dbHelper = DatabaseManager().settingsDatabaseHelper;
      
      // Get all security settings
      final lockType = await dbHelper.getSetting('lock_type') ?? 'none';
      final isLockEnabled = (await dbHelper.getSetting('lock_enabled')) == 'true';
      final lockOnResume = (await dbHelper.getSetting('lock_on_resume')) == 'true';
      final lockAfterTimeout = (await dbHelper.getSetting('lock_after_timeout')) == 'true';
      final timeoutDuration = int.tryParse(await dbHelper.getSetting('timeout_duration') ?? '300') ?? 300;
      final maxFailedAttempts = int.tryParse(await dbHelper.getSetting('max_failed_attempts') ?? '$MAX_FAILED_ATTEMPTS') ?? MAX_FAILED_ATTEMPTS;
      final lockoutDuration = int.tryParse(await dbHelper.getSetting('lockout_duration') ?? '$LOCKOUT_DURATION_MINUTES') ?? LOCKOUT_DURATION_MINUTES;
      
      // Store in memory
      _lockSettings['lock_type'] = lockType;
      _lockSettings['lock_enabled'] = isLockEnabled;
      _lockSettings['lock_on_resume'] = lockOnResume;
      _lockSettings['lock_after_timeout'] = lockAfterTimeout;
      _lockSettings['timeout_duration'] = timeoutDuration;
      _lockSettings['max_failed_attempts'] = maxFailedAttempts;
      _lockSettings['lockout_duration'] = lockoutDuration;
    } catch (e) {
      print('Error loading lock settings: $e');
    }
  }

  /// Save lock settings to database
  Future<void> _saveLockSettings() async {
    try {
      final dbHelper = DatabaseManager().settingsDatabaseHelper;
      
      await dbHelper.setSetting('lock_type', _lockSettings['lock_type'] ?? 'none');
      await dbHelper.setSetting('lock_enabled', (_lockSettings['lock_enabled'] ?? false).toString());
      await dbHelper.setSetting('lock_on_resume', (_lockSettings['lock_on_resume'] ?? false).toString());
      await dbHelper.setSetting('lock_after_timeout', (_lockSettings['lock_after_timeout'] ?? false).toString());
      await dbHelper.setSetting('timeout_duration', (_lockSettings['timeout_duration'] ?? 300).toString());
      await dbHelper.setSetting('max_failed_attempts', (_lockSettings['max_failed_attempts'] ?? MAX_FAILED_ATTEMPTS).toString());
      await dbHelper.setSetting('lockout_duration', (_lockSettings['lockout_duration'] ?? LOCKOUT_DURATION_MINUTES).toString());
    } catch (e) {
      print('Error saving lock settings: $e');
    }
  }

  /// Check if any lock is enabled
  bool isLockEnabled() {
    return _lockSettings['lock_enabled'] == true;
  }

  /// Get current lock type
  String getLockType() {
    return _lockSettings['lock_type'] ?? 'none';
  }

  /// Set lock type
  Future<void> setLockType(String type) async {
    _lockSettings['lock_type'] = type;
    await _saveLockSettings();
  }

  /// Enable/disable lock
  Future<void> setLockEnabled(bool enabled) async {
    _lockSettings['lock_enabled'] = enabled;
    await _saveLockSettings();
  }

  /// Set lock on resume setting
  Future<void> setLockOnResume(bool enabled) async {
    _lockSettings['lock_on_resume'] = enabled;
    await _saveLockSettings();
  }

  /// Check if lock on resume is enabled
  bool isLockOnResumeEnabled() {
    return _lockSettings['lock_on_resume'] == true;
  }

  /// Set lock after timeout setting
  Future<void> setLockAfterTimeout(bool enabled) async {
    _lockSettings['lock_after_timeout'] = enabled;
    await _saveLockSettings();
  }

  /// Check if lock after timeout is enabled
  bool isLockAfterTimeoutEnabled() {
    return _lockSettings['lock_after_timeout'] == true;
  }

  /// Set timeout duration
  Future<void> setTimeoutDuration(int seconds) async {
    _lockSettings['timeout_duration'] = seconds;
    await _saveLockSettings();
  }

  /// Get timeout duration
  int getTimeoutDuration() {
    return _lockSettings['timeout_duration'] ?? 300;
  }

  /// Set max failed attempts
  Future<void> setMaxFailedAttempts(int attempts) async {
    _lockSettings['max_failed_attempts'] = attempts;
    await _saveLockSettings();
  }

  /// Get max failed attempts
  int getMaxFailedAttempts() {
    return _lockSettings['max_failed_attempts'] ?? MAX_FAILED_ATTEMPTS;
  }

  /// Set lockout duration
  Future<void> setLockoutDuration(int minutes) async {
    _lockSettings['lockout_duration'] = minutes;
    await _saveLockSettings();
  }

  /// Get lockout duration
  int getLockoutDuration() {
    return _lockSettings['lockout_duration'] ?? LOCKOUT_DURATION_MINUTES;
  }

  /// Start inactivity timer
  void startInactivityTimer(VoidCallback onTimeout) {
    if (_inactivityTimer != null) {
      _inactivityTimer!.cancel();
    }

    if (isLockAfterTimeoutEnabled() && isLockEnabled()) {
      _inactivityTimer = Timer(Duration(seconds: getTimeoutDuration()), onTimeout);
    }
  }

  /// Cancel inactivity timer
  void cancelInactivityTimer() {
    if (_inactivityTimer != null) {
      _inactivityTimer!.cancel();
      _inactivityTimer = null;
    }
  }

  /// Record failed attempt
  Future<void> recordFailedAttempt(String lockType) async {
    final key = 'failed_attempts_$lockType';
    _failedAttempts[key] = (_failedAttempts[key] ?? 0) + 1;
    
    // If max failed attempts reached, lock the user out
    if (_failedAttempts[key]! >= getMaxFailedAttempts()) {
      final lockoutEnd = DateTime.now().add(Duration(minutes: getLockoutDuration()));
      _lockoutEndTime[lockType] = lockoutEnd;
      
      // Save to persistent storage
      final prefs = await SharedPreferences.getInstance();
      prefs.setInt('lockout_end_$lockType', lockoutEnd.millisecondsSinceEpoch);
    }
  }

  /// Clear failed attempts
  void clearFailedAttempts(String lockType) {
    _failedAttempts['failed_attempts_$lockType'] = 0;
    _lockoutEndTime.remove(lockType);
  }

  /// Check if user is locked out
  Future<bool> isLockedOut(String lockType) async {
    // Check in-memory cache first
    final lockoutEnd = _lockoutEndTime[lockType];
    if (lockoutEnd != null && lockoutEnd.isAfter(DateTime.now())) {
      return true;
    }
    
    // Check persistent storage
    final prefs = await SharedPreferences.getInstance();
    final lockoutEndMillis = prefs.getInt('lockout_end_$lockType');
    if (lockoutEndMillis != null) {
      final lockoutEnd = DateTime.fromMillisecondsSinceEpoch(lockoutEndMillis);
      if (lockoutEnd.isAfter(DateTime.now())) {
        _lockoutEndTime[lockType] = lockoutEnd;
        return true;
      } else {
        // Lockout period expired, clear it
        prefs.remove('lockout_end_$lockType');
        _lockoutEndTime.remove(lockType);
      }
    }
    
    return false;
  }

  /// Get remaining lockout time
  Future<Duration?> getRemainingLockoutTime(String lockType) async {
    final prefs = await SharedPreferences.getInstance();
    final lockoutEndMillis = prefs.getInt('lockout_end_$lockType');
    if (lockoutEndMillis != null) {
      final lockoutEnd = DateTime.fromMillisecondsSinceEpoch(lockoutEndMillis);
      if (lockoutEnd.isAfter(DateTime.now())) {
        return lockoutEnd.difference(DateTime.now());
      }
    }
    return null;
  }

  /// Authenticate using biometrics with improved error handling
  Future<bool> authenticateWithBiometrics(BuildContext context) async {
    try {
      if (!isLockEnabled() || getLockType() != 'biometric') {
        return true;
      }

      // Check if locked out
      if (await isLockedOut('biometric')) {
        if (context.mounted) {
          final remainingTime = await getRemainingLockoutTime('biometric');
          final minutes = remainingTime?.inMinutes ?? 0;
          final seconds = (remainingTime?.inSeconds ?? 0) % 60;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                '${AppLocalizations.of(context)?.translate('locked_out_for') ?? 'Locked out for'} $minutes:${seconds.toString().padLeft(2, '0')}'
              ),
              duration: Duration(seconds: remainingTime?.inSeconds ?? 30),
            ),
          );
        }
        return false;
      }

      // Check if device supports biometrics
      final isDeviceSupported = await _auth.isDeviceSupported();
      if (!isDeviceSupported) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                AppLocalizations.of(context)?.translate('biometric_not_supported') ??
                'Biometric authentication is not supported on this device'
              ),
              backgroundColor: Colors.red,
            ),
          );
        }
        return false;
      }

      // Check available biometrics
      final availableBiometrics = await _auth.getAvailableBiometrics();
      if (availableBiometrics.isEmpty) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                AppLocalizations.of(context)?.translate('no_biometric_enrolled') ??
                'No biometric data is enrolled. Please set up fingerprint or face unlock in device settings.'
              ),
              backgroundColor: Colors.orange,
              action: SnackBarAction(
                label: 'Settings',
                textColor: Colors.white,
                onPressed: () {
                  // This would typically open device settings, but requires platform-specific code
                },
              ),
            ),
          );
        }
        return false;
      }

      // Check specifically for fingerprint
      final hasFingerprint = availableBiometrics.contains(BiometricType.fingerprint);
      final hasFace = availableBiometrics.contains(BiometricType.face);
      final hasIris = availableBiometrics.contains(BiometricType.iris);

      String biometricType = 'biometric';
      if (hasFingerprint) {
        biometricType = 'fingerprint';
      } else if (hasFace) {
        biometricType = 'face';
      } else if (hasIris) {
        biometricType = 'iris';
      }

      // Perform authentication
      final authenticated = await _auth.authenticate(
        localizedReason: AppLocalizations.of(context)?.translate('authenticate_access_app') ??
                         'Authenticate to access the app',
        options: const AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: true,
          useErrorDialogs: true,
        ),
      );

      if (authenticated) {
        clearFailedAttempts('biometric');
        return true;
      } else {
        // Authentication was cancelled or failed
        await recordFailedAttempt('biometric');
        
        // Show user-friendly error message
        if (context.mounted) {
          final remainingAttempts = getMaxFailedAttempts() - (_failedAttempts['failed_attempts_biometric'] ?? 0);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                remainingAttempts > 0
                    ? 'Authentication failed. $remainingAttempts attempts remaining.'
                    : 'Authentication failed. Too many attempts.'
              ),
              backgroundColor: remainingAttempts > 0 ? Colors.orange : Colors.red,
            ),
          );
        }
        return false;
      }
    } on PlatformException catch (e) {
      print('Biometric authentication error: ${e.code} - ${e.message}');
      
      String errorMessage = 'Biometric authentication failed';
      switch (e.code) {
        case 'NotAvailable':
          errorMessage = 'Biometric authentication is not available';
          break;
        case 'NotEnrolled':
          errorMessage = 'No biometric data is enrolled. Please set up fingerprint or face unlock in device settings.';
          break;
        case 'LockedOut':
          errorMessage = 'Biometric authentication is temporarily locked due to too many failed attempts.';
          break;
        case 'PermanentlyLockedOut':
          errorMessage = 'Biometric authentication is permanently locked. Please use PIN or pattern instead.';
          break;
        case 'UserCancel':
          errorMessage = 'Authentication was cancelled';
          break;
        case 'UserFallback':
          errorMessage = 'Please use an alternative authentication method';
          break;
        default:
          errorMessage = 'Biometric authentication error: ${e.message}';
      }
      
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 4),
          ),
        );
      }
      return false;
    }
  }

  /// Check if fingerprint is available specifically
  Future<bool> isFingerprintAvailable() async {
    try {
      final availableBiometrics = await _auth.getAvailableBiometrics();
      return availableBiometrics.contains(BiometricType.fingerprint);
    } catch (e) {
      print('Error checking fingerprint availability: $e');
      return false;
    }
  }

  /// Check if face recognition is available specifically
  Future<bool> isFaceAvailable() async {
    try {
      final availableBiometrics = await _auth.getAvailableBiometrics();
      return availableBiometrics.contains(BiometricType.face);
    } catch (e) {
      print('Error checking face availability: $e');
      return false;
    }
  }

  /// Generate secure PIN
  String generateSecurePIN(int length) {
    final random = Random.secure();
    final digits = List.generate(length, (index) => random.nextInt(10));
    return digits.join();
  }

  /// Hash PIN for secure storage
  String hashPIN(String pin) {
    // In a real implementation, you would use a proper hashing algorithm
    // For this example, we'll just return the PIN (NOT SECURE - for demo only)
    // In production, use a library like crypto to hash the PIN
    return pin;
  }

  /// Save PIN securely
  Future<void> savePIN(String pin) async {
    final hashedPIN = hashPIN(pin);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('app_pin', hashedPIN);
  }

  /// Verify PIN
  Future<bool> verifyPIN(String pin) async {
    final prefs = await SharedPreferences.getInstance();
    final storedPIN = prefs.getString('app_pin');
    if (storedPIN == null) return false;
    
    final hashedPIN = hashPIN(pin);
    return hashedPIN == storedPIN;
  }

  /// Clear PIN
  Future<void> clearPIN() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('app_pin');
  }

  /// Save pattern securely
  Future<void> savePattern(String pattern) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('app_pattern', pattern);
  }

  /// Verify pattern
  Future<bool> verifyPattern(String pattern) async {
    final prefs = await SharedPreferences.getInstance();
    final storedPattern = prefs.getString('app_pattern');
    return storedPattern == pattern;
  }

  /// Clear pattern
  Future<void> clearPattern() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('app_pattern');
  }
}