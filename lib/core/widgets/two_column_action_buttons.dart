import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Two-column action buttons component for hierarchical layout
/// 
/// Features:
/// - Large, prominent buttons in a 2-column grid
/// - Ample whitespace for hierarchical separation
/// - Support for icons and titles
/// - Consistent with the app's design system
/// - High contrast for accessibility

class TwoColumnActionButtons extends StatelessWidget {
  final List<ActionButtonConfig> buttons;
  final double spacing;
  final EdgeInsetsGeometry? padding;
  final bool isFullWidth;

  const TwoColumnActionButtons({
    super.key,
    required this.buttons,
    this.spacing = AppSpacing.md,
    this.padding,
    this.isFullWidth = false,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    
    return Container(
      padding: padding ?? const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        children: [
          for (int i = 0; i < buttons.length; i += 2)
            Padding(
              padding: EdgeInsets.only(
                bottom: i + 2 < buttons.length ? spacing : 0,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _buildButton(context, buttons[i], true),
                  ),
                  SizedBox(width: spacing),
                  if (i + 1 < buttons.length)
                    Expanded(
                      child: _buildButton(context, buttons[i + 1], false),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildButton(BuildContext context, ActionButtonConfig config, bool isLeft) {
    final colorScheme = Theme.of(context).colorScheme;
    
    return SizedBox(
      height: 80,
      child: ElevatedButton(
        onPressed: config.onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: config.backgroundColor ?? colorScheme.primary,
          foregroundColor: config.textColor ?? colorScheme.onPrimary,
          elevation: 2,
          shadowColor: Colors.black.withOpacity(0.1),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              config.icon,
              size: 28,
              color: config.iconColor ?? colorScheme.onPrimary,
            ),
            const SizedBox(height: 4),
            Text(
              config.title,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

/// Configuration for action buttons
class ActionButtonConfig {
  final String title;
  final IconData icon;
  final VoidCallback? onPressed;
  final Color? backgroundColor;
  final Color? textColor;
  final Color? iconColor;

  const ActionButtonConfig({
    required this.title,
    required this.icon,
    this.onPressed,
    this.backgroundColor,
    this.textColor,
    this.iconColor,
  });
}

/// Pre-defined button configurations for common actions
class ActionButtonPresets {
  static ActionButtonConfig expense({
    required VoidCallback onPressed,
    Color? color,
  }) =>
      ActionButtonConfig(
        title: 'Add Expense',
        icon: Icons.add_circle_outline,
        onPressed: onPressed,
        backgroundColor: color ?? Colors.red,
        iconColor: Colors.white,
        textColor: Colors.white,
      );

  static ActionButtonConfig income({
    required VoidCallback onPressed,
    Color? color,
  }) =>
      ActionButtonConfig(
        title: 'Add Income',
        icon: Icons.trending_up_outlined,
        onPressed: onPressed,
        backgroundColor: color ?? Colors.green,
        iconColor: Colors.white,
        textColor: Colors.white,
      );

  static ActionButtonConfig category({
    required VoidCallback onPressed,
    Color? color,
  }) =>
      ActionButtonConfig(
        title: 'Categories',
        icon: Icons.category_outlined,
        onPressed: onPressed,
        backgroundColor: color,
      );

  static ActionButtonConfig account({
    required VoidCallback onPressed,
    Color? color,
  }) =>
      ActionButtonConfig(
        title: 'Accounts',
        icon: Icons.account_balance_wallet_outlined,
        onPressed: onPressed,
        backgroundColor: color,
      );

  static ActionButtonConfig stats({
    required VoidCallback onPressed,
    Color? color,
  }) =>
      ActionButtonConfig(
        title: 'Statistics',
        icon: Icons.analytics_outlined,
        onPressed: onPressed,
        backgroundColor: color,
      );

  static ActionButtonConfig export({
    required VoidCallback onPressed,
    Color? color,
  }) =>
      ActionButtonConfig(
        title: 'Export',
        icon: Icons.download_outlined,
        onPressed: onPressed,
        backgroundColor: color,
      );

  static ActionButtonConfig settings({
    required VoidCallback onPressed,
    Color? color,
  }) =>
      ActionButtonConfig(
        title: 'Settings',
        icon: Icons.settings_outlined,
        onPressed: onPressed,
        backgroundColor: color,
      );

  static ActionButtonConfig help({
    required VoidCallback onPressed,
    Color? color,
  }) =>
      ActionButtonConfig(
        title: 'Help',
        icon: Icons.help_outline,
        onPressed: onPressed,
        backgroundColor: color,
      );
}