import 'package:flutter/material.dart';
import 'package:cash_notes/core/widgets/enhanced_3d_components.dart';
import 'package:cash_notes/core/theme/app_theme.dart';
import '../../domain/entities/CategoryEntity.dart';

class CategoryListItem extends StatelessWidget {
  final CategoryEntity category;
  final VoidCallback onTap;
  final DismissDirectionCallback? onDismissed;
  final bool isSelected;
  final bool isSelectionMode;

  const CategoryListItem({
    super.key,
    required this.category,
    required this.onTap,
    this.onDismissed,
    this.isSelected = false,
    this.isSelectionMode = false,
  });

  IconData _getIcon(String? iconName) {
    switch (iconName) {
      case 'shopping':
        return Icons.shopping_cart;
      case 'food':
        return Icons.restaurant;
      case 'transport':
        return Icons.directions_car;
      case 'entertainment':
        return Icons.movie;
      case 'health':
        return Icons.local_hospital;
      case 'education':
        return Icons.school;
      case 'utilities':
        return Icons.electrical_services;
      case 'home':
        return Icons.home;
      case 'travel':
        return Icons.flight;
      case 'clothing':
        return Icons.checkroom;
      default:
        return Icons.category;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final theme = Theme.of(context);
    
    final categoryColor = Color.fromARGB(255, 139, 69, 19); // Brown color for categories
    
    final child = Enhanced3DListItem(
      enable3DEffects: true,
      onTap: onTap,
      leading: isSelectionMode
          ? Checkbox(
              value: isSelected,
              onChanged: (_) => onTap(),
              activeColor: categoryColor,
            )
          : Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    categoryColor.withOpacity(0.2),
                    categoryColor.withOpacity(0.1),
                  ],
                ),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: categoryColor.withOpacity(0.3),
                  width: 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: categoryColor.withOpacity(0.15),
                    blurRadius: 4,
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
              child: Icon(
                _getIcon(category.icon),
                color: categoryColor,
                size: 20,
              ),
            ),
      title: Text(
        category.name,
        style: theme.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w700,
          color: colorScheme.onSurface,
          letterSpacing: 0.2,
        ),
      ),
      trailing: isSelectionMode
          ? null
          : Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: colorScheme.outline,
            ),
    );
      
    if (onDismissed != null && !isSelectionMode) {
      return Dismissible(
        key: Key(category.id!.toString()),
        direction: DismissDirection.endToStart,
        onDismissed: onDismissed!,
        background: Container(
          margin: const EdgeInsets.symmetric(vertical: 4),
          decoration: BoxDecoration(
            color: colorScheme.errorContainer,
            borderRadius: BorderRadius.circular(12),
          ),
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: Icon(
            Icons.delete_outline,
            color: colorScheme.onErrorContainer,
          ),
        ),
        child: child,
      );
    }
    
    return child;
  }
}
