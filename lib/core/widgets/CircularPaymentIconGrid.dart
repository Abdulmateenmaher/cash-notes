import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Dense grid of circular payment icons
/// 
/// Features:
/// - Circular icons in a responsive grid layout
/// - Support for various payment methods (cards, banks, digital wallets)
/// - High contrast outline-style icons
/// - Consistent with app's design system
/// - Accessible color combinations
/// - Dense layout for maximum information density

class CircularPaymentIconGrid extends StatelessWidget {
  final List<PaymentIconConfig> paymentMethods;
  final int crossAxisCount;
  final double spacing;
  final EdgeInsetsGeometry? padding;
  final double? iconSize;
  final bool showLabels;
  final bool isInteractive;
  final Function(PaymentIconConfig)? onIconTap;

  const CircularPaymentIconGrid({
    super.key,
    required this.paymentMethods,
    this.crossAxisCount = 4,
    this.spacing = AppSpacing.sm,
    this.padding,
    this.iconSize,
    this.showLabels = false,
    this.isInteractive = true,
    this.onIconTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    
    return Container(
      padding: padding ?? const EdgeInsets.all(AppSpacing.md),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: crossAxisCount,
          crossAxisSpacing: spacing,
          mainAxisSpacing: spacing,
          childAspectRatio: showLabels ? 0.8 : 1.0,
        ),
        itemCount: paymentMethods.length,
        itemBuilder: (context, index) {
          final config = paymentMethods[index];
          return _buildPaymentIcon(context, config, colorScheme, index);
        },
      ),
    );
  }

  Widget _buildPaymentIcon(BuildContext context, PaymentIconConfig config, ColorScheme colorScheme, int index) {
    final colors = AppTheme.getPaymentIconColors(context);
    final iconColor = config.color ?? colors[index % colors.length];
    
    return GestureDetector(
      onTap: isInteractive && config.onTap != null ? config.onTap : null,
      child: Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: iconColor.withOpacity(0.3),
            width: 1,
          ),
        ),
        child: CircleAvatar(
          radius: iconSize ?? 24,
          backgroundColor: iconColor.withOpacity(0.1),
          child: Icon(
            config.icon,
            size: iconSize ?? 24,
            color: iconColor,
          ),
        ),
      ),
    );
  }
}

/// Configuration for payment icons
class PaymentIconConfig {
  final String id;
  final String name;
  final IconData icon;
  final Color? color;
  final VoidCallback? onTap;

  const PaymentIconConfig({
    required this.id,
    required this.name,
    required this.icon,
    this.color,
    this.onTap,
  });
}

/// Pre-defined payment method configurations
class PaymentMethodPresets {
  static List<PaymentIconConfig> getCommonPaymentMethods(BuildContext context) {
    final colors = AppTheme.getPaymentIconColors(context);
    
    return [
      PaymentIconConfig(
        id: 'visa',
        name: 'Visa',
        icon: Icons.credit_card,
        color: colors[0],
      ),
      PaymentIconConfig(
        id: 'mastercard',
        name: 'Mastercard',
        icon: Icons.credit_card,
        color: colors[1],
      ),
      PaymentIconConfig(
        id: 'amex',
        name: 'American Express',
        icon: Icons.credit_card,
        color: colors[2],
      ),
      PaymentIconConfig(
        id: 'discover',
        name: 'Discover',
        icon: Icons.credit_card,
        color: colors[3],
      ),
      PaymentIconConfig(
        id: 'paypal',
        name: 'PayPal',
        icon: Icons.account_balance_wallet,
        color: colors[4],
      ),
      PaymentIconConfig(
        id: 'apple_pay',
        name: 'Apple Pay',
        icon: Icons.phone_iphone,
        color: colors[5],
      ),
      PaymentIconConfig(
        id: 'google_pay',
        name: 'Google Pay',
        icon: Icons.payment,
        color: colors[6],
      ),
      PaymentIconConfig(
        id: 'samsung_pay',
        name: 'Samsung Pay',
        icon: Icons.contactless,
        color: colors[7],
      ),
      PaymentIconConfig(
        id: 'bank_transfer',
        name: 'Bank Transfer',
        icon: Icons.account_balance,
        color: colors[8],
      ),
      PaymentIconConfig(
        id: 'cash',
        name: 'Cash',
        icon: Icons.money,
        color: colors[9],
      ),
      PaymentIconConfig(
        id: 'check',
        name: 'Check',
        icon: Icons.receipt_long,
        color: colors[10],
      ),
      PaymentIconConfig(
        id: 'crypto',
        name: 'Cryptocurrency',
        icon: Icons.currency_bitcoin,
        color: colors[11],
      ),
    ];
  }

  static List<PaymentIconConfig> getDigitalWallets(BuildContext context) {
    final colors = AppTheme.getPaymentIconColors(context);
    
    return [
      PaymentIconConfig(
        id: 'apple_pay',
        name: 'Apple Pay',
        icon: Icons.phone_iphone,
        color: colors[0],
      ),
      PaymentIconConfig(
        id: 'google_pay',
        name: 'Google Pay',
        icon: Icons.payment,
        color: colors[1],
      ),
      PaymentIconConfig(
        id: 'samsung_pay',
        name: 'Samsung Pay',
        icon: Icons.contactless,
        color: colors[2],
      ),
      PaymentIconConfig(
        id: 'amazon_pay',
        name: 'Amazon Pay',
        icon: Icons.shopping_cart,
        color: colors[3],
      ),
      PaymentIconConfig(
        id: 'venmo',
        name: 'Venmo',
        icon: Icons.send,
        color: colors[4],
      ),
      PaymentIconConfig(
        id: 'cashapp',
        name: 'Cash App',
        icon: Icons.attach_money,
        color: colors[5],
      ),
      PaymentIconConfig(
        id: 'zelle',
        name: 'Zelle',
        icon: Icons.send_to_mobile,
        color: colors[6],
      ),
      PaymentIconConfig(
        id: 'paypal',
        name: 'PayPal',
        icon: Icons.account_balance_wallet,
        color: colors[7],
      ),
    ];
  }

  static List<PaymentIconConfig> getBanks(BuildContext context) {
    final colors = AppTheme.getPaymentIconColors(context);
    
    return [
      PaymentIconConfig(
        id: 'chase',
        name: 'Chase Bank',
        icon: Icons.account_balance,
        color: colors[0],
      ),
      PaymentIconConfig(
        id: 'bank_of_america',
        name: 'Bank of America',
        icon: Icons.account_balance,
        color: colors[1],
      ),
      PaymentIconConfig(
        id: 'wells_fargo',
        name: 'Wells Fargo',
        icon: Icons.account_balance,
        color: colors[2],
      ),
      PaymentIconConfig(
        id: 'citi',
        name: 'Citibank',
        icon: Icons.account_balance,
        color: colors[3],
      ),
      PaymentIconConfig(
        id: 'us_bank',
        name: 'US Bank',
        icon: Icons.account_balance,
        color: colors[4],
      ),
      PaymentIconConfig(
        id: 'pnc',
        name: 'PNC Bank',
        icon: Icons.account_balance,
        color: colors[5],
      ),
      PaymentIconConfig(
        id: 'capital_one',
        name: 'Capital One',
        icon: Icons.account_balance,
        color: colors[6],
      ),
      PaymentIconConfig(
        id: 'td_bank',
        name: 'TD Bank',
        icon: Icons.account_balance,
        color: colors[7],
      ),
    ];
  }

  static List<PaymentIconConfig> getCreditCards(BuildContext context) {
    final colors = AppTheme.getPaymentIconColors(context);
    
    return [
      PaymentIconConfig(
        id: 'visa',
        name: 'Visa',
        icon: Icons.credit_card,
        color: colors[0],
      ),
      PaymentIconConfig(
        id: 'mastercard',
        name: 'Mastercard',
        icon: Icons.credit_card,
        color: colors[1],
      ),
      PaymentIconConfig(
        id: 'amex',
        name: 'American Express',
        icon: Icons.credit_card,
        color: colors[2],
      ),
      PaymentIconConfig(
        id: 'discover',
        name: 'Discover',
        icon: Icons.credit_card,
        color: colors[3],
      ),
      PaymentIconConfig(
        id: 'diners',
        name: 'Diners Club',
        icon: Icons.credit_card,
        color: colors[4],
      ),
      PaymentIconConfig(
        id: 'jcb',
        name: 'JCB',
        icon: Icons.credit_card,
        color: colors[5],
      ),
    ];
  }
}

/// Compact payment icon widget for use in lists and cards
class CompactPaymentIcon extends StatelessWidget {
  final PaymentIconConfig config;
  final double size;
  final bool showBorder;

  const CompactPaymentIcon({
    super.key,
    required this.config,
    this.size = 32,
    this.showBorder = true,
  });

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.getPaymentIconColors(context);
    final iconColor = config.color ?? colors[0];
    
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: showBorder ? Border.all(
          color: iconColor.withOpacity(0.3),
          width: 1,
        ) : null,
      ),
      child: CircleAvatar(
        radius: size / 2,
        backgroundColor: iconColor.withOpacity(0.1),
        child: Icon(
          config.icon,
          size: size * 0.6,
          color: iconColor,
        ),
      ),
    );
  }
}