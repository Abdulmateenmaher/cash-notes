import 'package:cash_notes/features/home/presentation/screens/home_screen.dart';
import 'package:cash_notes/core/services/lock_manager.dart';
import 'package:cash_notes/core/services/enterprise_security_service.dart';
import 'package:cash_notes/core/widgets/enhanced_3d_components.dart';
import 'package:cash_notes/core/theme/app_theme.dart';
import 'package:cash_notes/core/localization/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:async';
import 'dart:math' as math;

class WelcomeScreen extends StatelessWidget {
  final Function(Locale)? setLocale;
  
  const WelcomeScreen({super.key, this.setLocale});

  @override
  Widget build(BuildContext context) {
    // This widget will rebuild whenever the locale changes
    return LocaleRebuildWrapper(
      setLocale: setLocale,
    );
  }
}

/// A wrapper that forces rebuilds when locale changes
class LocaleRebuildWrapper extends StatelessWidget {
  final Function(Locale)? setLocale;

  const LocaleRebuildWrapper({
    super.key,
    this.setLocale,
  });

  @override
  Widget build(BuildContext context) {
    // Force dependency on locale
    final locale = Localizations.localeOf(context);
    
    // Return the actual welcome screen content
    return _WelcomeScreenContent(
      key: ValueKey(locale), // This ensures rebuild on locale change
      setLocale: setLocale,
    );
  }
}

/// The actual welcome screen content
class _WelcomeScreenContent extends StatefulWidget {
  final Function(Locale)? setLocale;
  
  const _WelcomeScreenContent({super.key, this.setLocale});

  @override
  State<_WelcomeScreenContent> createState() => _WelcomeScreenContentState();
}

class _WelcomeScreenContentState extends State<_WelcomeScreenContent>
    with TickerProviderStateMixin {
  bool _doubleBackExit = false;
  bool _isCheckingSecurity = true;
  Timer? _timer;
  final LockManager _lockManager = LockManager();
  final EnterpriseSecurityService _securityService = EnterpriseSecurityService();

  // Enhanced animation controllers
  late AnimationController _logoController;
  late AnimationController _titleController;
  late AnimationController _subtitleController;
  late AnimationController _particlesController;
  late AnimationController _scaleController;

  late Animation<double> _logoAnimation;
  late Animation<double> _titleAnimation;
  late Animation<double> _subtitleAnimation;
  late Animation<double> _particlesAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _initializeApp();
  }

  void _initializeAnimations() {
    // Logo animation controller
    _logoController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _logoAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _logoController,
      curve: Curves.elasticOut,
    ));

    // Title animation controller
    _titleController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );
    _titleAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _titleController,
      curve: Curves.easeOutCubic,
    ));

    // Subtitle animation controller
    _subtitleController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _subtitleAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _subtitleController,
      curve: Curves.easeOut,
    ));

    // Particles animation controller
    _particlesController = AnimationController(
      duration: const Duration(milliseconds: 3000),
      vsync: this,
    );
    _particlesAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _particlesController,
      curve: Curves.linear,
    ));

    // Scale animation controller
    _scaleController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(
      begin: 0.8,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _scaleController,
      curve: Curves.easeOutBack,
    ));

    // Start all animations
    _logoController.forward();
    Future.delayed(const Duration(milliseconds: 300), () {
      _titleController.forward();
    });
    Future.delayed(const Duration(milliseconds: 600), () {
      _subtitleController.forward();
    });
    Future.delayed(const Duration(milliseconds: 800), () {
      _scaleController.forward();
    });
    _particlesController.repeat();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _logoController.dispose();
    _titleController.dispose();
    _subtitleController.dispose();
    _particlesController.dispose();
    _scaleController.dispose();
    super.dispose();
  }

  Future<void> _initializeApp() async {
    // Minimal delay for smooth transition
    await Future.delayed(const Duration(milliseconds: 800));
    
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
      // Quick security check - no artificial delays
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
            child: HomeScreen(setLocale: widget.setLocale), // Pass setLocale callback from widget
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
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorScheme = Theme.of(context).colorScheme;
    final localizations = AppLocalizations.of(context);
    
    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        body: Container(
          decoration: BoxDecoration(
            gradient: isDark 
                ? AppTheme.darkBackgroundGradient
                : AppTheme.lightBackgroundGradient,
          ),
          child: Stack(
            children: [
              // Animated background particles
              AnimatedBuilder(
                animation: _particlesAnimation,
                builder: (context, child) {
                  return CustomPaint(
                    painter: ParticlesPainter(_particlesAnimation.value),
                    child: Container(),
                  );
                },
              ),
              
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Premium 3D animated app logo with enhanced depth
                    AnimatedBuilder(
                      animation: _logoAnimation,
                      builder: (context, child) {
                        return Transform.scale(
                          scale: _logoAnimation.value,
                          child: AnimatedBuilder(
                            animation: _particlesController,
                            builder: (context, child) {
                              return Transform.rotate(
                                angle: _particlesController.value * 0.1,
                                child: PhysicalModel(
                                  elevation: 12,
                                  color: Colors.transparent,
                                  shadowColor: colorScheme.primary.withOpacity(0.4 + math.sin(_particlesController.value * 2 * math.pi) * 0.1),
                                  borderRadius: BorderRadius.circular(70),
                                  child: Container(
                                    width: 140,
                                    height: 140,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      gradient: RadialGradient(
                                        colors: [
                                          colorScheme.primary.withOpacity(0.4 + math.sin(_particlesController.value * 2 * math.pi) * 0.1),
                                          colorScheme.primary.withOpacity(0.2 + math.sin(_particlesController.value * 2 * math.pi) * 0.05),
                                          Colors.transparent,
                                        ],
                                        stops: [0.0, 0.7, 1.0],
                                      ),
                                      border: Border.all(
                                        color: colorScheme.onSurface.withOpacity(0.3 + math.sin(_particlesController.value * 2 * math.pi) * 0.1),
                                        width: 2,
                                      ),
                                    ),
                                    child: Transform.scale(
                                      scale: 1.0 + math.sin(_particlesController.value * 2 * math.pi) * 0.05,
                                      child: Icon(
                                        Icons.account_balance_wallet,
                                        size: 70,
                                        color: colorScheme.primary,
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        );
                      },
                    ),
                    
                    const SizedBox(height: 50),
                    
                    // Enhanced animated app title with premium styling
                    AnimatedBuilder(
                      animation: _titleAnimation,
                      builder: (context, child) {
                        return Transform.translate(
                          offset: Offset(0, (1 - _titleAnimation.value) * 50),
                          child: Opacity(
                            opacity: _titleAnimation.value,
                            child: Gradient3DContainer(
                              borderRadius: 24,
                              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 20),
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  colorScheme.surface.withOpacity(0.2),
                                  colorScheme.surface.withOpacity(0.1),
                                ],
                              ),
                              customShadows: [
                                BoxShadow(
                                  color: colorScheme.shadow.withOpacity(0.3),
                                  blurRadius: 20,
                                  offset: const Offset(0, 10),
                                  spreadRadius: 0,
                                ),
                                BoxShadow(
                                  color: colorScheme.onSurface.withOpacity(0.1),
                                  blurRadius: 10,
                                  offset: const Offset(0, 5),
                                  spreadRadius: -2,
                                ),
                              ],
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: colorScheme.primary.withOpacity(0.2),
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(
                                        color: colorScheme.primary.withOpacity(0.3),
                                        width: 1,
                                      ),
                                    ),
                                    child: Icon(
                                      Icons.account_balance_wallet_outlined,
                                      size: 32,
                                      color: colorScheme.primary,
                                    ),
                                  ),
                                  const SizedBox(width: 20),
                                  AnimatedBuilder(
                                    animation: _particlesController,
                                    builder: (context, child) {
                                      return Transform.translate(
                                        offset: Offset(math.sin(_particlesController.value * 2 * math.pi) * 2, 0),
                                        child: Text(
                                          'Cash Notes',
                                          style: TextStyle(
                                            fontSize: 32,
                                            fontWeight: FontWeight.w800,
                                            color: colorScheme.onSurface,
                                            letterSpacing: 1.2,
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                    
                    const SizedBox(height: 40),
                    
                    // Enhanced subtitle with animation
                    AnimatedBuilder(
                      animation: _subtitleAnimation,
                      builder: (context, child) {
                        return Transform.translate(
                          offset: Offset(0, (1 - _subtitleAnimation.value) * 30),
                          child: Opacity(
                            opacity: _subtitleAnimation.value,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                              decoration: AppTheme.getGlassDecoration(context, borderRadius: 20),
                              child: AnimatedBuilder(
                                animation: _particlesController,
                                builder: (context, child) {
                                  return Transform.translate(
                                    offset: Offset(0, math.sin(_particlesController.value * 2 * math.pi + 1) * 1),
                                    child: Text(
                                      _isCheckingSecurity
                                          ? (localizations?.translate('loading') ?? 'Loading...')
                                          : (localizations?.translate('welcome_message') ?? 'Manage your finances with ease'),
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w500,
                                        color: colorScheme.onSurface.withOpacity(0.9),
                                        letterSpacing: 0.5,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                    
                    const SizedBox(height: 60),
                    
                    // Enhanced loading indicator with 3D effects
                    if (_isCheckingSecurity)
                      AnimatedBuilder(
                        animation: _scaleAnimation,
                        builder: (context, child) {
                          return Transform.scale(
                            scale: _scaleAnimation.value,
                            child: Container(
                              width: 60,
                              height: 60,
                              decoration: AppTheme.getGlassEffect(
                                context,
                                borderRadius: 30,
                                opacity: 0.1,
                              ),
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  AnimatedBuilder(
                                    animation: _particlesController,
                                    builder: (context, child) {
                                      return Transform.rotate(
                                        angle: _particlesController.value * 2 * math.pi,
                                        child: SizedBox(
                                          width: 40,
                                          height: 40,
                                          child: CircularProgressIndicator(
                                            valueColor: AlwaysStoppedAnimation<Color>(
                                              colorScheme.primary.withOpacity(0.8),
                                            ),
                                            strokeWidth: 3,
                                            value: _particlesController.value,
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                  Icon(
                                    Icons.security,
                                    color: colorScheme.primary.withOpacity(0.8),
                                    size: 20,
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Custom painter for animated background particles
class ParticlesPainter extends CustomPainter {
  final double animationValue;

  ParticlesPainter(this.animationValue);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.grey.withOpacity(0.1)
      ..style = PaintingStyle.fill;

    final random = math.Random(42); // Fixed seed for consistent particles

    for (int i = 0; i < 20; i++) {
      final x = (random.nextDouble() * size.width * (1 + math.sin(animationValue * 2 * math.pi + i) * 0.1));
      final y = (random.nextDouble() * size.height * (1 + math.cos(animationValue * 2 * math.pi + i) * 0.1));
      final radius = random.nextDouble() * 3 + 1;

      canvas.drawCircle(
        Offset(x, y),
        radius,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
