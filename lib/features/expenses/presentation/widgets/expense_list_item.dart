import 'package:cash_notes/features/expenses/domain/entities/expense.dart';
import 'package:flutter/material.dart';
import 'package:cash_notes/core/services/settings_service.dart';
import 'package:cash_notes/core/constants/currencies.dart';
import 'package:cash_notes/core/widgets/localized_date_text.dart';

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

class _ExpenseListItemState extends State<ExpenseListItem> {
  String _selectedCurrency = 'AFN';

  @override
  void initState() {
    super.initState();
    _loadSettings();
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
      // If there is an error loading settings, we use the default currency ('AFN')
      // and prevent a potential crash or hang that might stop the list item from rendering.
      debugPrint('Error loading currency setting for ExpenseListItem: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    // Get colors and theme data
    final colorScheme = Theme.of(context).colorScheme;
    final theme = Theme.of(context);
    
    // Define the expense color (red) and visual constants
    const expenseColor = Color.fromARGB(255, 239, 83, 80); 
    const double borderRadius = 12.0; 
    
    // Determine dynamic properties based on selection mode
    final isSelected = widget.isSelected && widget.isSelectionMode;

    return Card(
      elevation: 0, // Flat design
      // Margin matching the requested design
      margin: const EdgeInsets.symmetric(vertical: 2, horizontal: 2),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(borderRadius),
        side: BorderSide(
          // Dynamic border color based on selection
          color: isSelected
              ? expenseColor.withOpacity(0.8) // High visibility border when selected
              : theme.dividerColor.withOpacity(0.2), // Subtle border when not selected
          width: isSelected ? 1.5 : 1.0,
        ),
      ),
      // Dynamic background color based on selection
      color: isSelected
          ? expenseColor.withOpacity(0.1) // Light red background when selected
          : theme.cardColor, // Use theme's card color when not selected
      child: ListTile(
        onTap: widget.onTap,
        // Set content padding to be consistent with a typical card list item
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 1),
        
        // --- LEADING: Checkbox or Icon Badge ---
        leading: widget.isSelectionMode
            ? Checkbox(
                value: widget.isSelected,
                onChanged: (_) => widget.onTap(),
                activeColor: expenseColor, // Use expense color for the checkmark
              )
            : Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  // Badge color based on a light expense tint
                  color: expenseColor.withOpacity(0.15), 
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.trending_down_rounded, // Expense Icon
                  color: expenseColor, // Expense Color
                  size: 24,
                ),
              ),
        
        // --- TITLE: Expense Title ---
        title: Text(
          widget.expense.title,
          style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600, // Bolder title
                color: colorScheme.onSurface,
              ),
        ),
        
        // --- SUBTITLE: Category and Date ---
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            // Category text style
            Text(
              widget.expense.category,
              style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.primary, 
                    fontWeight: FontWeight.w500,
                  ),
            ),
            const SizedBox(height: 2),
            // Date text style
            LocalizedDateText(
              widget.expense.date,
              style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.outline, 
                  ),
            ),
          ],
        ),
        
        // --- TRAILING: Amount Pill ---
        trailing: Container(
          padding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(
            // Pill background color (light expense)
            color: expenseColor.withOpacity(0.1), 
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            // Display currency symbol and amount
            '-${Currencies.symbols[_selectedCurrency] ?? '\$'}${widget.expense.amount.toStringAsFixed(2)}',
            style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: expenseColor, // Pill text color (expense color)
                ),
          ),
        ),
      ),
    );
  }
}
