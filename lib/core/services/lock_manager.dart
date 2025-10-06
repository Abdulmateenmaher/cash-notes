import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cash_notes/core/services/enterprise_security_service.dart';
import 'package:cash_notes/core/widgets/pin_lock.dart';
import 'package:cash_notes/core/widgets/pattern_lock.dart';
import 'package:cash_notes/core/localization/app_localizations.dart';

class LockManager {
  static final LockManager _instance = LockManager._internal();
  factory LockManager() => _instance;
  LockManager._internal();

  final EnterpriseSecurityService _securityService = EnterpriseSecurityService();
  bool _isLocked = false;

  /// Check if app should be locked and prompt authentication if needed
  Future<bool> checkAndLockIfNeeded(BuildContext context) async {
    // If already locked, return false
    if (_isLocked) {
      return false;
    }

    // If no lock is enabled, allow access
    if (!_securityService.isLockEnabled()) {
      return true;
    }

    // Check if user is locked out due to failed attempts
    final lockType = _securityService.getLockType();
    if (await _securityService.isLockedOut(lockType)) {
      final remainingTime = await _securityService.getRemainingLockoutTime(lockType);
      if (remainingTime != null && context.mounted) {
        final minutes = remainingTime.inMinutes;
        final seconds = remainingTime.inSeconds % 60;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${AppLocalizations.of(context)?.translate('locked_out_for') ?? 'Locked out for'} $minutes:${seconds.toString().padLeft(2, '0')}'
            ),
          ),
        );
      }
      return false;
    }

    // Show appropriate lock screen
    return await _showLockScreen(context);
  }

  /// Show appropriate lock screen based on lock type
  Future<bool> _showLockScreen(BuildContext context) async {
    final lockType = _securityService.getLockType();
    
    switch (lockType) {
      case 'pin':
        return await _showPINLock(context);
      case 'pattern':
        return await _showPatternLock(context);
      case 'biometric':
        return await _securityService.authenticateWithBiometrics(context);
      default:
        return true;
    }
  }

  /// Show PIN lock screen
  Future<bool> _showPINLock(BuildContext context) async {
    final completer = Completer<bool>();
    
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PINLockScreen(
          isNewPIN: false,
          onAuthenticationResult: (result) {
            completer.complete(result);
            if (result) {
              Navigator.pop(context);
            }
          },
        ),
        fullscreenDialog: true,
      ),
    );

    return completer.future;
  }

  /// Show pattern lock screen
  Future<bool> _showPatternLock(BuildContext context) async {
    final completer = Completer<bool>();
    
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PatternLockScreen(
          isNewPattern: false,
          onPatternCompleted: (pattern) async {
            final isValid = await _securityService.verifyPattern(pattern);
            if (isValid) {
              _securityService.clearFailedAttempts('pattern');
              completer.complete(true);
              Navigator.pop(context);
            } else {
              await _securityService.recordFailedAttempt('pattern');
              completer.complete(false);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      AppLocalizations.of(context)?.translate('incorrect_pattern') ?? 
                      'Incorrect pattern'
                    ),
                  ),
                );
              }
            }
          },
        ),
        fullscreenDialog: true,
      ),
    );

    return completer.future;
  }

  /// Set app as locked
  void setLocked(bool locked) {
    _isLocked = locked;
  }

  /// Check if app is currently locked
  bool isLocked() {
    return _isLocked;
  }
}