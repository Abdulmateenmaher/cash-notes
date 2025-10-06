import 'package:flutter/material.dart';
import 'package:cash_notes/core/services/security_service.dart';
import 'package:cash_notes/core/widgets/pattern_lock.dart';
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
      final isPatternEnabled = await SecurityService.isPatternEnabled();
      
      // If no security is enabled, allow access
      if (!isBiometricEnabled && !isPatternEnabled) {
        return true;
      }
      
      // First try biometric authentication if enabled
      if (isBiometricEnabled) {
        final authenticated = await SecurityService.authenticateWithBiometrics(
          context,
          AppLocalizations.of(context)?.translate('authenticate_access_app') ?? 
              'Authenticate to access the app',
        );
        
        if (authenticated) {
          return true;
        }
        
        // If biometric failed and pattern is also enabled, fall back to pattern
        if (isPatternEnabled) {
          return await _checkPattern(context);
        }
        
        return false;
      }
      
      // If only pattern is enabled, check pattern
      if (isPatternEnabled) {
        return await _checkPattern(context);
      }
      
      return true;
    } finally {
      _isChecking = false;
    }
  }
  
  /// Check pattern authentication
  static Future<bool> _checkPattern(BuildContext context) async {
    final savedPattern = await SecurityService.getPattern();
    if (savedPattern == null || savedPattern.isEmpty) {
      return false;
    }
    
    String? enteredPattern;
    
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PatternLockScreen(
          isNewPattern: false,
          onPatternCompleted: (pattern) {
            enteredPattern = pattern;
            Navigator.pop(context);
          },
        ),
      ),
    );
    
    return enteredPattern == savedPattern;
  }
}