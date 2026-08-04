import 'package:flutter/material.dart';
import 'package:cash_notes/core/services/security_service.dart';
import 'package:cash_notes/core/localization/app_localizations.dart';

class SecurityCheckService {
  static bool _isChecking = false;

  /// Check if security is enabled and prompt user to authenticate
  static Future<bool> checkSecurity(BuildContext context) async {
    // Prevent multiple simultaneous security checks
    if (_isChecking) return false;
    
    _isChecking = true;
    
    try {
      // Check if any security method is enabled
      final isBiometricEnabled = await SecurityService.isBiometricEnabled();
      
      // If no security is enabled, allow access
      if (!isBiometricEnabled) {
        return true;
      }
      
      // Try biometric authentication if enabled
      if (isBiometricEnabled) {
        final authenticated = await SecurityService.authenticateWithBiometrics(
          context,
          AppLocalizations.of(context)?.translate('authenticate_access_app') ?? 
              'Authenticate to access the app',
        );
        
        return authenticated;
      }
      
      return true;
    } finally {
      _isChecking = false;
    }
  }
}