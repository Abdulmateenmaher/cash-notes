import 'package:cash_notes/core/database/database_manager.dart';
import 'package:cash_notes/features/expenses/domain/entities/expense.dart';
import 'package:flutter/material.dart';
import 'package:cash_notes/core/services/settings_service.dart';
import 'package:cash_notes/core/constants/currencies.dart';
import 'package:cash_notes/core/widgets/localized_date_text.dart';
import 'package:cash_notes/core/widgets/enhanced_3d_components.dart';
import 'package:cash_notes/core/theme/app_theme.dart';

class ExpenseListItem extends StatefulWidget {
  final Expense expense;
  final VoidCallback onTap;
  final bool isSelected;
  final bool isSelectionMode;

  const ExpenseListItem({
    super.key,
    required this.expense,
    required this.onTap,
    this.isSelected = false,
    this.isSelectionMode = false,
  });

  @override
  State<ExpenseListItem> createState() => _ExpenseListItemState();
}

class _ExpenseListItemState extends State<ExpenseListItem>
    with SingleTickerProviderStateMixin {
  String _selectedCurrency = 'AFN';
  String _accountName = '';
  late AnimationController _animationController;
  late Animation<double> _slideAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _loadSettings();
    _loadAccountName();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _slideAnimation = Tween<double>(
      begin: 20.0,
      end: 0.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutCubic,
    ));
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOut,
    ));
    
    // Start animation
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  // Added robust error handling to ensure the widget doesn't fail
  // if currency settings cannot be loaded, thus ensuring the data always renders.
  void _loadSettings() async {
    try {
      final currency = await SettingsService.getCurrency();
      if (mounted) {
        setState(() {
          _selectedCurrency = currency;
        });
      }
    } catch (e) {
      debugPrint('Error loading currency setting for ExpenseListItem: $e');
    }
  }

  void _loadAccountName() async {
    try {
      final account = await DatabaseManager()
          .accountsDatabaseHelper
          .readAccount(widget.expense.accountId);
      if (mounted) {
        setState(() {
          _accountName = account?['name'] ?? 'Unknown Account';
        });
      }
    } catch (e) {
      debugPrint('Error loading account name for ExpenseListItem: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    // Get colors and theme data
    final colorScheme = Theme.of(context).colorScheme;
    final theme = Theme.of(context);
    
    // Define the expense color (red) and visual constants
    const expenseColor = Color.fromARGB(255, 239, 83, 80); 
    const double borderRadius = 16.0; 
    
    // Determine dynamic properties based on selection mode
    final isSelected = widget.isSelected && widget.isSelectionMode;

    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, _slideAnimation.value),
          child: Opacity(
            opacity: _fadeAnimation.value,
            child: Enhanced3DListItem(
              enable3DEffects: true,
              onTap: widget.onTap,
              leading: widget.isSelectionMode
                  ? Checkbox(
                      value: widget.isSelected,
                      onChanged: (_) => widget.onTap(),
                      activeColor: expenseColor,
                    )
                  : Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            expenseColor.withOpacity(0.2),
                            expenseColor.withOpacity(0.1),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: expenseColor.withOpacity(0.3),
                          width: 1,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: expenseColor.withOpacity(0.15),
                            blurRadius: 4,
                            offset: const Offset(0, 1),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.trending_down_rounded,
                        color: expenseColor,
                        size: 22,
                      ),
                    ),
              title: Text(
                widget.expense.title,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: colorScheme.onSurface,
                  letterSpacing: 0.2,
                ),
              ),
               subtitle: Column(
                 crossAxisAlignment: CrossAxisAlignment.start,
                 children: [
                   const SizedBox(height: 4),
                   Container(
                     padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                     decoration: BoxDecoration(
                       color: colorScheme.secondaryContainer.withOpacity(0.6),
                       borderRadius: BorderRadius.circular(8),
                       border: Border.all(
                         color: colorScheme.secondary.withOpacity(0.2),
                         width: 0.5,
                       ),
                     ),
                     child: Text(
                       _accountName.isEmpty
                           ? widget.expense.category
                           : _accountName,
                       style: theme.textTheme.bodySmall?.copyWith(
                         color: colorScheme.secondary,
                         fontWeight: FontWeight.w600,
                         fontSize: 12,
                       ),
                     ),
                   ),
                  const SizedBox(height: 6),
                  Row(
                    children: [LocalizedDateText(
                          widget.expense.date,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.outline,
                            fontSize: 12,
                          ),
                        ),
                      
                    ],
                  ),
                ],
              ),
              trailing: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      expenseColor.withOpacity(0.15),
                      expenseColor.withOpacity(0.05),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: expenseColor.withOpacity(0.3),
                    width: 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: expenseColor.withOpacity(0.1),
                      blurRadius: 3,
                      offset: const Offset(0, 1),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '-${Currencies.symbols[_selectedCurrency] ?? '\$'}${widget.expense.amount.toStringAsFixed(2)}',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: expenseColor,
                        letterSpacing: 0.3,
                      ),
                    ),
                    if (isSelected) ...[
                      const SizedBox(height: 3),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: expenseColor.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          'Selected',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: expenseColor,
                            fontWeight: FontWeight.w600,
                            fontSize: 10,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
