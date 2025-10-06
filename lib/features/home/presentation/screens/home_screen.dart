import 'package:cash_notes/core/localization/app_localizations.dart';
import 'package:cash_notes/features/accounts/presentation/screens/accounts_screen.dart';
import 'package:cash_notes/features/categories/presentation/screen/show_categories_screen.dart';
import 'package:cash_notes/features/expenses/presentation/screens/expenses_screen.dart';
import 'package:cash_notes/features/income/presentation/screens/income_screen.dart';
import 'package:cash_notes/features/settings/presentation/screens/settings_screen.dart';
import 'package:cash_notes/features/statistics/presentation/screens/statistics_screen.dart';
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
  bool _isBottomNavVisible = true;
  late ScrollController _scrollController;
  late AnimationController _animationController;
  late Animation<double> _animation;
  double _scrollThreshold = 50.0;
  bool _doubleBackExit = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _scrollController.addListener(_scrollListener);
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _animation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutCubic,
    );
    _animationController.forward();
  }

  void _scrollListener() {
    // Trigger the hide/show behavior based on scroll direction
    if (_scrollController.position.userScrollDirection == ScrollDirection.reverse) {
      // Scrolling down - hide the bottom bar if it's visible
      if (_isBottomNavVisible) {
        setState(() => _isBottomNavVisible = false);
        _animationController.reverse();
      }
    } else if (_scrollController.position.userScrollDirection == ScrollDirection.forward) {
      // Scrolling up - show the bottom bar if it's hidden
      if (!_isBottomNavVisible) {
        setState(() => _isBottomNavVisible = true);
        _animationController.forward();
      }
    }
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
    _animationController.dispose();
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
        return SettingsScreen(scrollController: _scrollController);
      default:
        return ExpensesScreen(scrollController: _scrollController);
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        body: _getScreen(_selectedIndex),
        bottomNavigationBar: _isBottomNavVisible
          ? AnimatedBuilder(
              animation: _animation,
              builder: (context, child) {
                return Transform.translate(
                  offset: Offset(0, (1 - _animation.value) * 100),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surface,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 10,
                          offset: const Offset(0, -2),
                        ),
                      ],
                    ),
                    child: SafeArea(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                        child: GNav(
                          selectedIndex: _selectedIndex,
                          onTabChange: (index) {
                            if (index != _selectedIndex) {
                              HapticFeedback.lightImpact();
                              setState(() {
                                _selectedIndex = index;
                              });
                            }
                          },
                          gap: 6,
                          activeColor: Colors.white,
                          iconSize: 22,
                          padding:
                              const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          duration: const Duration(milliseconds: 400),
                          tabBackgroundColor:
                              Theme.of(context).colorScheme.primary.withOpacity(0.8),
                          color: Colors.grey[600],
                          tabs: [
                            GButton(
                              icon: Icons.shopping_cart_outlined,
                              text: AppLocalizations.of(context)?.translate('expenses') ??
                                  'Expenses',
                              backgroundColor: Colors.red.withOpacity(0.7),
                            ),
                            GButton(
                              icon: Icons.payments_outlined,
                              text: AppLocalizations.of(context)?.translate('income') ??
                                  'Income',
                              backgroundColor: Colors.green.withOpacity(0.7),
                            ),
                            GButton(
                              icon: Icons.bar_chart_sharp,
                              text: AppLocalizations.of(context)?.translate('statistics') ??
                                  'Statistics',
                              backgroundColor:
                                  Colors.deepPurple.withOpacity(0.7),
                            ),
                            GButton(
                              icon: Icons.account_balance_wallet_outlined,
                              text: AppLocalizations.of(context)?.translate('accounts') ??
                                  'Accounts',
                              backgroundColor:
                                  const Color.fromARGB(255, 3, 24, 41).withOpacity(0.7),
                            ),
                            GButton(
                              icon: Icons.tune_outlined,
                              text: AppLocalizations.of(context)?.translate('settings') ??
                                  'Settings',
                              backgroundColor: Theme.of(context)
                                  .colorScheme
                                  .secondary
                                  .withOpacity(0.7),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            )
          : null,
      ),
    );
  }
}
