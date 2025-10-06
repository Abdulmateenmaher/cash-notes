import 'package:local_auth/local_auth.dart';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:cash_notes/core/database/database_manager.dart';

class SecurityService {
  static final LocalAuthentication _auth = LocalAuthentication();

  /// Check if device supports biometric authentication
  static Future<bool> isBiometricAvailable() async {
    try {
      return await _auth.canCheckBiometrics || await _auth.isDeviceSupported();
    } on PlatformException catch (e) {
      print('Error checking biometric availability: $e');
      return false;
    }
  }

  /// Get list of available biometric types
  static Future<List<BiometricType>> getAvailableBiometrics() async {
    try {
      return await _auth.getAvailableBiometrics();
    } on PlatformException catch (e) {
      print('Error getting available biometrics: $e');
      return [];
    }
  }

  /// Authenticate using biometrics
  static Future<bool> authenticateWithBiometrics(BuildContext context, String localizedReason) async {
    try {
      final isAvailable = await isBiometricAvailable();
      if (!isAvailable) {
        return false;
      }

      final authenticated = await _auth.authenticate(
        localizedReason: localizedReason,
        authMessages: const [
        ],
        options: const AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: true,
        ),
      );

      return authenticated;
    } on PlatformException catch (e) {
      print('Error during biometric authentication: $e');
      return false;
    }
  }

  /// Set security setting in database
  static Future<void> setSecuritySetting(String option, bool enabled) async {
    await DatabaseManager().settingsDatabaseHelper.setSetting('security_$option', enabled.toString());
  }

  /// Get security setting from database
  static Future<bool> getSecuritySetting(String option) async {
    final value = await DatabaseManager().settingsDatabaseHelper.getSetting('security_$option');
    return value == 'true';
  }

  /// Enable/disable biometric authentication
  static Future<void> setBiometricEnabled(bool enabled) async {
    await setSecuritySetting('biometric', enabled);
  }

  /// Check if biometric authentication is enabled
  static Future<bool> isBiometricEnabled() async {
    return await getSecuritySetting('biometric');
  }

  /// Enable/disable pattern lock
  static Future<void> setPatternEnabled(bool enabled) async {
    await setSecuritySetting('pattern', enabled);
  }

  /// Check if pattern lock is enabled
  static Future<bool> isPatternEnabled() async {
    return await getSecuritySetting('pattern');
  }

  /// Save pattern to database
  static Future<void> savePattern(String pattern) async {
    await DatabaseManager().settingsDatabaseHelper.setSetting('pattern_code', pattern);
  }

  /// Get saved pattern from database
  static Future<String?> getPattern() async {
    return await DatabaseManager().settingsDatabaseHelper.getSetting('pattern_code');
  }
}