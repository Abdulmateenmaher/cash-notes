import 'package:cash_notes/core/localization/app_localizations.dart';
import 'package:cash_notes/features/accounts/presentation/screens/accounts_screen.dart';
import 'package:cash_notes/features/categories/presentation/screen/show_categories_screen.dart';
import 'package:cash_notes/features/expenses/presentation/screens/expenses_screen.dart';
import 'package:cash_notes/features/income/presentation/screens/income_screen.dart';
import 'package:cash_notes/features/settings/presentation/screens/settings_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:google_nav_bar/google_nav_bar.dart';
import 'package:flutter/services.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  int _selectedIndex = 0;
  bool _isBottomNavVisible = true;
  late ScrollController _scrollController;
  late AnimationController _animationController;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    // _scrollController.addListener(_scrollListener);
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _animation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    );
    _animationController.forward();
  }

  // void _scrollListener() {
  //   if (_scrollController.position.userScrollDirection ==
  //       ScrollDirection.reverse) {
  //     if (_isBottomNavVisible) {
  //       setState(() => _isBottomNavVisible = false);
  //       _animationController.reverse();
  //     }
  //   } else if (_scrollController.position.userScrollDirection ==
  //       ScrollDirection.forward) {
  //     if (!_isBottomNavVisible) {
  //       setState(() => _isBottomNavVisible = true);
  //       _animationController.forward();
  //     }
  //   }
  // }

  @override
  void dispose() {
    _scrollController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  Widget _getScreen(int index) {
    switch (index) {
      case 0:
        return ExpensesScreen(scrollController: _scrollController);
      case 1:
        return IncomeScreen(scrollController: _scrollController);
      case 2:
        return CategoriesScreen(scrollController: _scrollController);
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
    return Scaffold(
      body: _getScreen(_selectedIndex),
      bottomNavigationBar: AnimatedSlide(
        offset: _isBottomNavVisible ? Offset.zero : const Offset(0, 1),
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOutCubic,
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
                    icon: Icons.trending_down,
                    text: AppLocalizations.of(context)?.translate('expenses') ??
                        'Expenses',
                    backgroundColor: Colors.red.withOpacity(0.7),
                  ),
                  GButton(
                    icon: Icons.trending_up,
                    text: AppLocalizations.of(context)?.translate('income') ??
                        'Income',
                    backgroundColor: Colors.green.withOpacity(0.7),
                  ),
                  GButton(
                    icon: Icons.apps,
                    text:
                        AppLocalizations.of(context)?.translate('categories') ??
                            'Categories',
                    backgroundColor:
                        Theme.of(context).colorScheme.primary.withOpacity(0.7),
                  ),
                  GButton(
                    icon: Icons.account_balance_wallet,
                    text: AppLocalizations.of(context)?.translate('accounts') ??
                        'Accounts',
                    backgroundColor:
                        const Color.fromARGB(255, 3, 24, 41).withOpacity(0.7),
                  ),
                  GButton(
                    icon: Icons.tune,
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
      ),
    );
  }
}
