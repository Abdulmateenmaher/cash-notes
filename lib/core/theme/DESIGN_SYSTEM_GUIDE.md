# Cash Notes Design System Guide

## Overview

This document outlines the comprehensive design system implemented for the Cash Notes app, featuring dark and light mode themes with specific color palettes, hierarchical layouts, and specialized components.

## Design Specifications

### Color Palette

#### Light Mode
- **Base Colors**: White/Light Gray dominated background
- **Primary Accent**: Vibrant Magenta (#E91E63) for primary actions/highlights
- **Secondary Accent**: Orange-Red (#FF5722) for secondary actions
- **Tertiary**: Deep Blue (#3F51B5) for icons/logos
- **High Contrast**: Ensures accessibility and scannability

#### Dark Mode
- **Base Colors**: Dark backgrounds with light accents
- **Primary**: Light magenta for dark backgrounds
- **Secondary**: Light orange for dark backgrounds  
- **Tertiary**: Light blue for dark backgrounds
- **High Contrast**: Maintains accessibility in dark mode

### Design Principles

1. **High Contrast**: All text and interactive elements meet WCAG accessibility standards
2. **Hierarchical Sections**: Distinct sections separated by ample whitespace
3. **Large Two-Column Action Buttons**: Prominent, easily tappable primary actions
4. **Dense Grids of Circular Icons**: Efficient use of space for payment method icons
5. **Outline-Style Icons**: Simple, scannable iconography
6. **Material 3 Design**: Modern, consistent design language

## Theme System

### AppTheme Class

The `AppTheme` class provides:

```dart
// Light and dark themes
static final ThemeData lightTheme = ThemeData(...);
static final ThemeData darkTheme = ThemeData(...);

// Design tokens and utilities
static List<Color> getPaymentIconColors(BuildContext context);
static Color getExpenseColor(BuildContext context);
static Color getIncomeColor(BuildContext context);
static BoxShadow getCardShadow(BuildContext context, {double elevation = 2});
```

### Color Usage Guidelines

- **Primary**: Main actions, primary buttons, app bar
- **Secondary**: Secondary actions, accent elements
- **Tertiary**: Icons, logos, tertiary actions
- **Error**: Delete actions, error states
- **Surface**: Card backgrounds, dialogs
- **Background**: Main app background

## Design Tokens

### Spacing (AppSpacing)
```dart
static const double xs = 4.0;   // Extra small
static const double sm = 8.0;   // Small
static const double md = 16.0;  // Medium
static const double lg = 24.0;  // Large
static const double xl = 32.0;  // Extra large
static const double xxl = 48.0; // Extra extra large
```

### Border Radius (AppRadius)
```dart
static const double sm = 8.0;   // Small radius
static const double md = 12.0;  // Medium radius
static const double lg = 16.0;  // Large radius
static const double xl = 20.0;  // Extra large radius
static const double full = 50.0; // Full circle
```

### Typography Scale (AppTextStyle)
```dart
static const double headlineLarge = 32.0;
static const double headlineMedium = 28.0;
static const double headlineSmall = 24.0;
static const double titleLarge = 22.0;
static const double titleMedium = 16.0;
static const double titleSmall = 14.0;
static const double bodyLarge = 16.0;
static const double bodyMedium = 14.0;
static const double bodySmall = 12.0;
static const double labelLarge = 14.0;
static const double labelMedium = 12.0;
static const double labelSmall = 10.0;
```

## Specialized Components

### 1. Two-Column Action Buttons

**File**: `lib/core/widgets/two_column_action_buttons.dart`

Large, prominent buttons in a 2-column grid layout with hierarchical spacing.

#### Usage Example
```dart
TwoColumnActionButtons(
  buttons: [
    ActionButtonPresets.expense(onPressed: () => addExpense()),
    ActionButtonPresets.income(onPressed: () => addIncome()),
    ActionButtonPresets.category(onPressed: () => manageCategories()),
    ActionButtonPresets.account(onPressed: () => manageAccounts()),
  ],
  spacing: AppSpacing.md,
)
```

#### Available Presets
- `ActionButtonPresets.expense()` - Red expense button
- `ActionButtonPresets.income()` - Green income button
- `ActionButtonPresets.category()` - Category management
- `ActionButtonPresets.account()` - Account management
- `ActionButtonPresets.stats()` - Statistics view
- `ActionButtonPresets.export()` - Export functionality
- `ActionButtonPresets.settings()` - Settings page
- `ActionButtonPresets.help()` - Help section

### 2. Circular Payment Icon Grid

**File**: `lib/core/widgets/circular_payment_icon_grid.dart`

Dense grid of circular payment method icons with high contrast.

#### Usage Example
```dart
CircularPaymentIconGrid(
  paymentMethods: PaymentMethodPresets.getCommonPaymentMethods(context),
  crossAxisCount: 4,
  spacing: AppSpacing.sm,
  showLabels: false,
  isInteractive: true,
  onIconTap: (config) => selectPaymentMethod(config.id),
)
```

#### Available Presets
- `PaymentMethodPresets.getCommonPaymentMethods()` - 12 common payment methods
- `PaymentMethodPresets.getDigitalWallets()` - 8 digital wallet options
- `PaymentMethodPresets.getBanks()` - 8 major banks
- `PaymentMethodPresets.getCreditCards()` - 6 major credit card types

#### Compact Version
```dart
CompactPaymentIcon(
  config: selectedPaymentMethod,
  size: 32,
  showBorder: true,
)
```

## Implementation Guidelines

### 1. Theme Integration

The themes are already integrated into `lib/main.dart`:

```dart
MaterialApp(
  theme: AppTheme.lightTheme,
  darkTheme: AppTheme.darkTheme,
  themeMode: themeMode, // From ThemeCubit
)
```

### 2. Using Design Tokens

```dart
// Spacing
Padding(
  padding: const EdgeInsets.all(AppSpacing.md),
  child: ...
)

// Border Radius
Container(
  decoration: BoxDecoration(
    borderRadius: BorderRadius.circular(AppRadius.lg),
  ),
)

// Typography
Text(
  'Title',
  style: TextStyle(
    fontSize: AppTextStyle.titleLarge,
    fontWeight: FontWeight.w600,
  ),
)
```

### 3. Component Usage

#### For Action Buttons
```dart
// In your screen widget
TwoColumnActionButtons(
  buttons: [
    ActionButtonPresets.expense(onPressed: _addExpense),
    ActionButtonPresets.income(onPressed: _addIncome),
  ],
)

// Custom button configuration
ActionButtonConfig(
  title: 'Custom Action',
  icon: Icons.custom_icon,
  onPressed: () {},
  backgroundColor: Colors.purple,
)
```

#### For Payment Icons
```dart
// Display payment methods
CircularPaymentIconGrid(
  paymentMethods: PaymentMethodPresets.getDigitalWallets(context),
  crossAxisCount: 4,
  onIconTap: (config) => selectPaymentMethod(config),
)

// In lists/cards
ListTile(
  leading: CompactPaymentIcon(
    config: paymentMethod,
    size: 24,
  ),
  title: Text(paymentMethod.name),
)
```

## Accessibility Features

### High Contrast
- All color combinations meet WCAG AA standards
- Minimum contrast ratio of 4.5:1 for normal text
- Minimum contrast ratio of 3:1 for large text

### Icon Design
- Outline-style icons for clarity
- Sufficient size (minimum 24px)
- Clear visual hierarchy

### Touch Targets
- Minimum touch target size of 44px
- Adequate spacing between interactive elements
- Clear visual feedback for pressed states

## Best Practices

### 1. Color Usage
- Use primary color for main actions
- Use secondary color for supporting actions
- Use tertiary color for icons and decorative elements
- Maintain consistent color meaning across the app

### 2. Spacing
- Use design tokens consistently
- Maintain visual hierarchy with spacing
- Use section spacing for major content blocks
- Use card spacing for related content

### 3. Component Usage
- Use TwoColumnActionButtons for main app actions
- Use CircularPaymentIconGrid for payment method selection
- Use CompactPaymentIcon in lists and detail views
- Maintain consistent button styling

### 4. Dark Mode Considerations
- Ensure sufficient contrast in dark mode
- Test all color combinations in both themes
- Consider reduced brightness for dark mode
- Maintain brand colors while ensuring accessibility

## Migration Guide

### From Old Theme System

1. Replace color references with design tokens
2. Update component styling to use new theme
3. Implement TwoColumnActionButtons for main actions
4. Replace custom payment icons with CircularPaymentIconGrid
5. Update spacing and border radius values

### Common Updates

```dart
// Old
Colors.teal -> AppTheme.lightTheme.colorScheme.primary
16.0 -> AppSpacing.md
BorderRadius.circular(12) -> BorderRadius.circular(AppRadius.md)

// Old button style
ElevatedButton.styleFrom(...) -> Use ActionButtonPresets or theme buttons

// Old icon grid
Custom implementation -> CircularPaymentIconGrid with presets
```

## Testing Checklist

- [ ] Light mode displays correctly
- [ ] Dark mode displays correctly
- [ ] All components are accessible
- [ ] Two-column action buttons work on all screen sizes
- [ ] Payment icon grid is responsive
- [ ] Color contrast meets WCAG standards
- [ ] Touch targets are adequate
- [ ] Theme switching works smoothly
- [ ] All design tokens are used consistently

## Support and Extensions

To extend the design system:

1. Add new colors to the color palette in AppTheme
2. Create new component presets for common use cases
3. Add new design tokens as needed
4. Update documentation with new patterns
5. Test accessibility with new additions

For questions or issues with the design system, refer to the component documentation or create a new component following the established patterns.