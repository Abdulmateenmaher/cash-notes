import 'package:cash_notes/features/home/presentation/screens/home_screen.dart';
import 'package:cash_notes/core/services/lock_manager.dart';
import 'package:cash_notes/core/services/enterprise_security_service.dart';
import 'package:flutter/material.dart';
import 'dart:async';

class WelcomeScreen extends StatefulWidget {
  final Function(Locale)? setLocale;
  
  const WelcomeScreen({super.key, this.setLocale});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  bool _doubleBackExit = false;
  bool _isCheckingSecurity = true;
  Timer? _timer;
  final LockManager _lockManager = LockManager();
  final EnterpriseSecurityService _securityService = EnterpriseSecurityService();

  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    // Show splash screen for 1.5 seconds
    await Future.delayed(const Duration(milliseconds: 1500));
    
    if (mounted) {
      // Check if security is enabled and prompt for authentication
      await _checkSecurityAndNavigate();
    }
  }

  Future<void> _checkSecurityAndNavigate() async {
    setState(() {
      _isCheckingSecurity = true;
    });

    try {
      // Check if app should be locked
      final hasAccess = await _lockManager.checkAndLockIfNeeded(context);
      
      if (hasAccess) {
        // Security check passed, navigate to home
        _navigateToHome();
      } else {
        // Security check failed or user is locked out
        // Keep showing the welcome screen until authentication succeeds
        setState(() {
          _isCheckingSecurity = false;
        });
      }
    } catch (e) {
      print('Error during security check: $e');
      // On error, still allow access but log the issue
      _navigateToHome();
    }
  }

  void _navigateToHome() {
    if (mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => WillPopScope(
            onWillPop: _onWillPop,
            child: HomeScreen(setLocale: widget.setLocale),
          ),
        ),
      );
    }
  }

  Future<bool> _onWillPop() async {
    if (_doubleBackExit) {
      return true;
    }

    _doubleBackExit = true;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Press again to exit the app'),
        duration: Duration(milliseconds: 2000),
      ),
    );

    _timer = Timer(const Duration(milliseconds: 2000), () {
      _doubleBackExit = false;
    });

    return false;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFF00796B), // Dark teal
                Color(0xFF009688), // Teal
                Color(0xFF4DB6AC), // Light teal
              ],
            ),
          ),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Animated app logo
                AnimatedScale(
                  scale: 1.0,
                  duration: const Duration(milliseconds: 1000),
                  child: Icon(
                    Icons.account_balance_wallet,
                    size: 120,
                    color: Colors.white.withValues(alpha: 0.9),
                  ),
                ),
                const SizedBox(height: 40),
                
                // Animated app title with additional decoration
                AnimatedContainer(
                  duration: const Duration(milliseconds: 800),
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.account_balance_wallet_outlined,
                        size: 36,
                        color: Colors.white,
                      ),
                      const SizedBox(width: 16),
                      const Text(
                        'Cash Notes',
                        style: TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          shadows: [
                            Shadow(
                              offset: Offset(1, 1),
                              blurRadius: 3,
                              color: Colors.black45,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 24),
                
                // Subtitle with animation
                AnimatedOpacity(
                  opacity: 1.0,
                  duration: const Duration(milliseconds: 1200),
                  child: Text(
                    _isCheckingSecurity 
                        ? 'Checking security settings...'
                        : 'Manage your finances with ease',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
                      color: Colors.white70,
                      shadows: [
                        Shadow(
                          offset: Offset(1, 1),
                          blurRadius: 2,
                          color: Colors.black45,
                        ),
                      ],
                    ),
                  ),
                ),
                
                const SizedBox(height: 40),
                
                // Loading indicator
                if (_isCheckingSecurity)
                  AnimatedBuilder(
                    animation: Tween<double>(begin: 0, end: 1).animate(
                      CurvedAnimation(parent: const AlwaysStoppedAnimation(0), curve: Curves.easeInOut),
                    ),
                    builder: (context, child) {
                      return Transform.rotate(
                        angle: 2 * 3.14159 * (1.0),
                        child: Container(
                          width: 40,
                          height: 40,
                          padding: const EdgeInsets.all(2),
                          child: CircularProgressIndicator(
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.white.withValues(alpha: 0.8),
                            ),
                            strokeWidth: 3,
                          ),
                        ),
                      );
                    },
                  ),
              ],
            ),
          ),
        ),
        // Add a subtle overlay animation
        floatingActionButton: AnimatedBuilder(
          animation: Tween<double>(begin: 0, end: 1).animate(
            CurvedAnimation(
              parent: const AlwaysStoppedAnimation(0),
              curve: const Interval(0.5, 1.0, curve: Curves.easeInOut),
            ),
          ),
          builder: (context, child) {
            return IgnorePointer(
              ignoring: true,
              child: Opacity(
                opacity: 0.1,
                child: Container(
                  width: 200,
                  height: 200,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white,
                      width: 1,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
