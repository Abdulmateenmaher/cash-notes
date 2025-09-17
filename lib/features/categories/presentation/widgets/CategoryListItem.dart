import 'package:flutter/material.dart';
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
    final child = Card(
        margin: const EdgeInsets.symmetric(vertical: 4),
        child: ListTile(
          contentPadding: const EdgeInsets.all(16),
          leading: isSelectionMode
              ? Checkbox(
                  value: isSelected,
                  onChanged: (_) => onTap(),
                )
              : CircleAvatar(
                  backgroundColor: Theme.of(context).colorScheme.secondaryContainer,
                  child: Icon(
                    _getIcon(category.icon),
                    color: Theme.of(context).colorScheme.onSecondaryContainer,
                  ),
                ),
          title: Text(
            category.name,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          trailing: isSelectionMode
              ? null
              : Icon(
                  Icons.arrow_forward_ios,
                  size: 16,
                  color: Theme.of(context).colorScheme.outline,
                ),
          onTap: onTap,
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
            color: Theme.of(context).colorScheme.errorContainer,
            borderRadius: BorderRadius.circular(12),
          ),
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: Icon(
            Icons.delete_outline,
            color: Theme.of(context).colorScheme.onErrorContainer,
          ),
        ),
        child: child,
      );
    }
    
    return child;
  }
}
