import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cash_notes/core/services/enterprise_security_service.dart';
import 'package:cash_notes/core/services/lock_manager.dart';

/// App Lifecycle Manager to handle locking when app goes to background
class AppLifecycleManager with WidgetsBindingObserver {
  final EnterpriseSecurityService _securityService = EnterpriseSecurityService();
  final LockManager _lockManager = LockManager();
  Timer? _backgroundTimer;

  AppLifecycleManager() {
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);

    switch (state) {
      case AppLifecycleState.paused:
        _onAppPaused();
        break;
      case AppLifecycleState.resumed:
        _onAppResumed();
        break;
      case AppLifecycleState.inactive:
        _onAppInactive();
        break;
      case AppLifecycleState.detached:
        _onAppDetached();
        break;
      case AppLifecycleState.hidden:
        // Handle hidden state if needed
        break;
    }
  }

  /// Handle app going to background
  void _onAppPaused() {
    // Start timer to lock app after timeout if enabled
    if (_securityService.isLockAfterTimeoutEnabled() && _securityService.isLockEnabled()) {
      _backgroundTimer = Timer(Duration(seconds: _securityService.getTimeoutDuration()), () {
        _lockManager.setLocked(true);
      });
    }
  }

  /// Handle app coming to foreground
  void _onAppResumed() {
    // Cancel background timer
    if (_backgroundTimer != null) {
      _backgroundTimer!.cancel();
      _backgroundTimer = null;
    }

    // If lock on resume is enabled, the lock manager will handle authentication
  }

  /// Handle app becoming inactive (e.g., notification panel pulled down)
  void _onAppInactive() {
    // Don't lock immediately, wait for paused state
  }

  /// Handle app being detached (about to be destroyed)
  void _onAppDetached() {
    // Clean up resources
    if (_backgroundTimer != null) {
      _backgroundTimer!.cancel();
      _backgroundTimer = null;
    }
  }

  /// Dispose of the lifecycle manager
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    if (_backgroundTimer != null) {
      _backgroundTimer!.cancel();
    }
  }
}