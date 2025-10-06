import 'package:flutter/material.dart';
import 'package:cash_notes/core/services/lock_manager.dart';

/// Secure Route Guard to check authentication before navigating to screens
class SecureRouteGuard {
  static final LockManager _lockManager = LockManager();

  /// Check if user is authenticated and show lock screen if needed
  static Future<bool> checkAccess(BuildContext context) async {
    return await _lockManager.checkAndLockIfNeeded(context);
  }

  /// Wrapper for MaterialPageRoute that includes security check
  static MaterialPageRoute<T> secureRoute<T>(
    Widget Function(BuildContext) builder, {
    RouteSettings? settings,
  }) {
    return MaterialPageRoute<T>(
      builder: (context) => _SecureRouteGuardWidget(builder: builder),
      settings: settings,
    );
  }
}

/// Widget that checks access before building the target widget
class _SecureRouteGuardWidget extends StatefulWidget {
  final Widget Function(BuildContext) builder;

  const _SecureRouteGuardWidget({required this.builder, Key? key}) : super(key: key);

  @override
  State<_SecureRouteGuardWidget> createState() => _SecureRouteGuardWidgetState();
}

class _SecureRouteGuardWidgetState extends State<_SecureRouteGuardWidget> {
  bool? _hasAccess;

  @override
  void initState() {
    super.initState();
    _checkAccess();
  }

  Future<void> _checkAccess() async {
    final access = await SecureRouteGuard.checkAccess(context);
    setState(() {
      _hasAccess = access;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_hasAccess == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    if (_hasAccess == true) {
      return widget.builder(context);
    } else {
      return const Scaffold(
        body: Center(child: Text('Access denied')),
      );
    }
  }
}
