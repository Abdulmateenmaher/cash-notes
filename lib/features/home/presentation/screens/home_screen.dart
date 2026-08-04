import 'package:cash_notes/core/localization/app_localizations.dart';
import 'package:cash_notes/features/accounts/presentation/screens/accounts_screen.dart';
import 'package:cash_notes/features/categories/presentation/screen/show_categories_screen.dart';
import 'package:cash_notes/features/expenses/presentation/screens/expenses_screen.dart';
import 'package:cash_notes/features/income/presentation/screens/income_screen.dart';
import 'package:cash_notes/features/settings/presentation/screens/settings_screen.dart';
import 'package:cash_notes/features/statistics/presentation/screens/statistics_screen.dart';
import 'package:cash_notes/core/widgets/enhanced_3d_components.dart';
import 'package:cash_notes/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:google_nav_bar/google_nav_bar.dart';
import 'package:flutter/services.dart';
import 'dart:async';

class HomeScreen extends StatefulWidget {
  final Function(Locale)? setLocale;
  
  const HomeScreen({super.key, this.setLocale});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  int _selectedIndex = 0;
  late ScrollController _scrollController;
  late AnimationController _slideController;
  late Animation<double> _slideAnimation;
  bool _doubleBackExit = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    _slideAnimation = Tween<double>(
      begin: 1.0,
      end: 0.0,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.elasticOut,
    ));
  }

  Future<bool> _onWillPop() async {
    // If on any screen other than expenses (index 0), navigate to expenses
    if (_selectedIndex != 0) {
      setState(() {
        _selectedIndex = 0;
      });
      return false; // Don't exit the app, just navigate to expenses
    } else {
      // If already on expenses screen, implement double tap to exit
      if (_doubleBackExit) {
        return true; // Allow app to exit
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
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _slideController.dispose();
    _timer?.cancel();
    super.dispose();
  }

  Widget _getScreen(int index) {
    switch (index) {
      case 0:
        return ExpensesScreen(scrollController: _scrollController);
      case 1:
        return IncomeScreen(scrollController: _scrollController);
      case 2:
        return StatisticsScreen(scrollController: _scrollController);
      case 3:
        return AccountsScreen(scrollController: _scrollController);
      case 4:
        return SettingsScreen(
          scrollController: _scrollController,
          onLanguageChanged: widget.setLocale,
        );
      default:
        return ExpensesScreen(scrollController: _scrollController);
    }
  }

  void _onTabChange(int index) {
    if (index != _selectedIndex) {
      HapticFeedback.lightImpact();
      setState(() {
        _selectedIndex = index;
      });
      _slideController.forward().then((_) {
        _slideController.reset();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        body: AnimatedBuilder(
          animation: _slideAnimation,
          builder: (context, child) {
            return Transform.scale(
              scale: 1.0,
              child: _getScreen(_selectedIndex),
            );
          },
        ),
        bottomNavigationBar: Container(
          margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface.withOpacity(0.95),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: (isDark ? Colors.white : Colors.black).withOpacity(0.1),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 10,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: SafeArea(
            child: GNav(
              selectedIndex: _selectedIndex,
              onTabChange: _onTabChange,
              gap: 6,
              activeColor: Colors.white,
              iconSize: 22,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              duration: const Duration(milliseconds: 400),
              tabBackgroundColor: Colors.transparent,
              color: isDark ? Colors.white70 : Colors.black54,
              tabs: [
                GButton(
                  icon: Icons.shopping_cart_outlined,
                  text: AppLocalizations.of(context)?.translate('expenses') ?? 'Expenses',
                  backgroundColor: AppTheme.errorGradient.colors.first.withOpacity(0.8),
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                ),
                GButton(
                  icon: Icons.payments_outlined,
                  text: AppLocalizations.of(context)?.translate('income') ?? 'Income',
                  backgroundColor: AppTheme.successGradient.colors.first.withOpacity(0.8),
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                ),
                GButton(
                  icon: Icons.bar_chart_sharp,
                  text: AppLocalizations.of(context)?.translate('statistics') ?? 'Statistics',
                  backgroundColor: const Color(0xFF8B5CF6).withOpacity(0.8),
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                ),
                GButton(
                  icon: Icons.account_balance_wallet_outlined,
                  text: AppLocalizations.of(context)?.translate('accounts') ?? 'Accounts',
                  backgroundColor: const Color(0xFF3B82F6).withOpacity(0.8),
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                ),
                GButton(
                  icon: Icons.tune_outlined,
                  text: AppLocalizations.of(context)?.translate('settings') ?? 'Settings',
                  backgroundColor: colorScheme.secondary.withOpacity(0.8),
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
