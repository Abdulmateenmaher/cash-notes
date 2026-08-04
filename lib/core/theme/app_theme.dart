import 'package:flutter/material.dart';
import 'dart:ui';

/// Comprehensive 3D Design System for Cash Notes App
///
/// Enhanced Design Features:
/// - Advanced 3D shadows with multiple layers
/// - Glass morphism effects
/// - Modern gradients and color transitions
/// - Depth-based elevation system
/// - Interactive 3D button effects
/// - Premium visual hierarchy
///
/// Color Palette Specifications:
/// - Light Mode: White/Light Gray base, Magenta/Orange-Red accents, Deep Blue/Purple for icons/logos
/// - Dark Mode: Dark base with light accents, maintaining high contrast
///
/// Design Principles:
/// - High contrast for accessibility
/// - Hierarchical sections with ample whitespace
/// - Large, two-column action buttons
/// - Dense grids of circular payment icons
/// - Simple, outline-style icons for scannability

class AppTheme {
  // ===== ENHANCED 3D DESIGN TOKENS =====
  
  // Light Mode Color Palette - Premium & High Contrast
  static const Color _lightBackground = Color(0xFFFAFAFA); // Very light gray
  static const Color _lightSurface = Color(0xFFFFFFFF); // Pure white
  static const Color _lightSurfaceVariant = Color(0xFFF3F4F6); // Light gray
  static const Color _lightPrimary = Color(0xFF2563EB); // Bright professional blue (better contrast)
  static const Color _lightPrimaryContainer = Color(0xFFDBEAFE); // Light blue tint
  static const Color _lightOnPrimary = Color(0xFFFFFFFF); // White text on blue
  static const Color _lightOnPrimaryContainer = Color(0xFF1E3A8A); // Dark blue text
  static const Color _lightSecondary = Color(0xFF059669); // Bright teal (better contrast)
  static const Color _lightSecondaryContainer = Color(0xFFD1FAE5); // Light teal tint
  static const Color _lightOnSecondary = Color(0xFFFFFFFF); // White text on teal
  static const Color _lightOnSecondaryContainer = Color(0xFF064E3B); // Dark teal text
  static const Color _lightTertiary = Color(0xFFDC2626); // Professional red (for visibility)
  static const Color _lightTertiaryContainer = Color(0xFFFEE2E2); // Light red tint
  static const Color _lightOnTertiary = Color(0xFFFFFFFF); // White text on red
  static const Color _lightOnTertiaryContainer = Color(0xFF7F1D1D); // Dark red text
  static const Color _lightError = Color(0xFFDC2626);
  static const Color _lightErrorContainer = Color(0xFFFEE2E2);
  static const Color _lightOnError = Color(0xFFFFFFFF);
  static const Color _lightOnErrorContainer = Color(0xFF7F1D1D);
  static const Color _lightOutline = Color(0xFF9CA3AF); // Lighter outline for better visibility
  static const Color _lightOnSurface = Color(0xFF111827); // Darker text for better contrast
  static const Color _lightOnSurfaceVariant = Color(0xFF374151); // Darker variant text
  static const Color _lightShadow = Color(0xFF000000);
  static const Color _lightInverseSurface = Color(0xFF374151);
  static const Color _lightInverseOnSurface = Color(0xFFF9FAFB);
  static const Color _lightInversePrimary = Color(0xFFBFDBFE);

  // Dark Mode Color Palette - Premium & Sophisticated
  static const Color _darkBackground = Color(0xFF0F172A); // Rich dark slate
  static const Color _darkSurface = Color(0xFF1E293B); // Dark surface
  static const Color _darkSurfaceVariant = Color(0xFF334155); // Lighter dark surface
  static const Color _darkPrimary = Color(0xFF93C5FD); // Light blue for dark mode
  static const Color _darkPrimaryContainer = Color(0xFF1E3A8A); // Dark blue container
  static const Color _darkOnPrimary = Color(0xFF1E3A8A); // Dark blue text
  static const Color _darkOnPrimaryContainer = Color(0xFFDBEAFE); // Light blue text
  static const Color _darkSecondary = Color(0xFF5EEAD4); // Light teal for dark mode
  static const Color _darkSecondaryContainer = Color(0xFF134E4A); // Dark teal container
  static const Color _darkOnSecondary = Color(0xFF134E4A); // Dark teal text
  static const Color _darkOnSecondaryContainer = Color(0xFFCCFBF1); // Light teal text
  static const Color _darkTertiary = Color(0xFFFDBA74); // Light amber for dark mode
  static const Color _darkTertiaryContainer = Color(0xFF451A03); // Dark amber container
  static const Color _darkOnTertiary = Color(0xFF451A03); // Dark amber text
  static const Color _darkOnTertiaryContainer = Color(0xFFFED7AA); // Light amber text
  static const Color _darkError = Color(0xFFF87171);
  static const Color _darkErrorContainer = Color(0xFF7F1D1D);
  static const Color _darkOnError = Color(0xFF7F1D1D);
  static const Color _darkOnErrorContainer = Color(0xFFFEE2E2);
  static const Color _darkOutline = Color(0xFF64748B);
  static const Color _darkOnSurface = Color(0xFFF1F5F9);
  static const Color _darkOnSurfaceVariant = Color(0xFFCBD5E1);
  static const Color _darkShadow = Color(0xFF000000);
  static const Color _darkInverseSurface = Color(0xFFF1F5F9);
  static const Color _darkInverseOnSurface = Color(0xFF1E293B);
  static const Color _darkInversePrimary = Color(0xFF1E40AF);

  // ===== 3D ENHANCED GRADIENTS =====
  
  /// Premium gradient combinations for various UI elements
  static LinearGradient get primaryGradient => const LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF2563EB),
      Color(0xFF3B82F6),
      Color(0xFF60A5FA),
    ],
    stops: [0.0, 0.5, 1.0],
  );

  static LinearGradient get secondaryGradient => const LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF059669),
      Color(0xFF10B981),
      Color(0xFF34D399),
    ],
    stops: [0.0, 0.5, 1.0],
  );

  static LinearGradient get successGradient => const LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF10B981),
      Color(0xFF34D399),
      Color(0xFF6EE7B7),
    ],
    stops: [0.0, 0.5, 1.0],
  );

  static LinearGradient get errorGradient => const LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFFDC2626),
      Color(0xFFEF4444),
      Color(0xFFF87171),
    ],
    stops: [0.0, 0.5, 1.0],
  );

  static LinearGradient get darkBackgroundGradient => const LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFF0F172A),
      Color(0xFF1E293B),
      Color(0xFF334155),
    ],
    stops: [0.0, 0.7, 1.0],
  );

  static LinearGradient get lightBackgroundGradient => const LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFFFAFAFA),
      Color(0xFFF8FAFC),
      Color(0xFFF1F5F9),
    ],
    stops: [0.0, 0.7, 1.0],
  );

  // ===== ENHANCED 3D SHADOW SYSTEMS =====

  /// Multi-layered shadow system for premium 3D depth
  static List<BoxShadow> getPremiumShadow(BuildContext context, {double intensity = 1.0}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final baseOpacity = isDark ? 0.4 : 0.15;
    
    return [
      // Main shadow - deepest layer
      BoxShadow(
        color: (isDark ? Colors.black : const Color(0xFF000000)).withOpacity(baseOpacity * 1.5 * intensity),
        blurRadius: 24 * intensity,
        offset: Offset(0, 12 * intensity),
        spreadRadius: 0,
      ),
      // Mid shadow - for enhanced depth
      BoxShadow(
        color: (isDark ? Colors.black : const Color(0xFF000000)).withOpacity(baseOpacity * 1.2 * intensity),
        blurRadius: 16 * intensity,
        offset: Offset(0, 8 * intensity),
        spreadRadius: -2 * intensity,
      ),
      // Surface shadow - creates lifting effect
      BoxShadow(
        color: (isDark ? Colors.white : const Color(0xFF000000)).withOpacity(isDark ? 0.08 : 0.06 * intensity),
        blurRadius: 8 * intensity,
        offset: Offset(0, -4 * intensity),
        spreadRadius: 2 * intensity,
      ),
      // Inner shadow - for pressed/inset effect
      BoxShadow(
        color: (isDark ? Colors.white : Colors.black).withOpacity(isDark ? 0.12 : 0.04 * intensity),
        blurRadius: 4 * intensity,
        offset: Offset(0, 2 * intensity),
        spreadRadius: -1 * intensity,
      ),
    ];
  }

  /// Enhanced Glass morphism shadow system with better dark mode visibility
  static List<BoxShadow> getGlassShadow(BuildContext context, {double intensity = 1.0}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return [
      // Main depth shadow - enhanced for dark mode
      BoxShadow(
        color: (isDark ? Colors.black : Colors.white).withOpacity(isDark ? 0.3 : 0.08 * intensity),
        blurRadius: 24 * intensity,
        offset: Offset(0, 12 * intensity),
        spreadRadius: 0,
      ),
      // Mid-layer shadow for enhanced depth
      BoxShadow(
        color: (isDark ? Colors.black : Colors.white).withOpacity(isDark ? 0.2 : 0.05 * intensity),
        blurRadius: 16 * intensity,
        offset: Offset(0, 8 * intensity),
        spreadRadius: -2 * intensity,
      ),
      // Surface lift shadow
      BoxShadow(
        color: (isDark ? Colors.white : Colors.black).withOpacity(isDark ? 0.15 : 0.06 * intensity),
        blurRadius: 8 * intensity,
        offset: Offset(0, -4 * intensity),
        spreadRadius: 2 * intensity,
      ),
      // Inner highlight for premium feel
      BoxShadow(
        color: (isDark ? Colors.white : Colors.black).withOpacity(isDark ? 0.08 : 0.03 * intensity),
        blurRadius: 4 * intensity,
        offset: Offset(0, 2 * intensity),
        spreadRadius: -1 * intensity,
      ),
    ];
  }

  /// Button press shadow effect
  static List<BoxShadow> getPressedShadow(BuildContext context, {double intensity = 1.0}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return [
      BoxShadow(
        color: (isDark ? Colors.black : const Color(0xFF000000)).withOpacity(isDark ? 0.6 : 0.3 * intensity),
        blurRadius: 8 * intensity,
        offset: Offset(0, 2 * intensity),
        spreadRadius: 0,
      ),
    ];
  }

  // ===== GLASS MORPHISM UTILITIES =====

  /// Create glass morphism background
  static BoxDecoration getGlassDecoration(BuildContext context, {
    double borderRadius = 20,
    double blur = 20,
    Color? tint,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final baseTint = tint ?? (isDark 
        ? Theme.of(context).colorScheme.surface.withOpacity(0.1)
        : Colors.white.withOpacity(0.1));
    
    return BoxDecoration(
      borderRadius: BorderRadius.circular(borderRadius),
      color: baseTint,
      border: Border.all(
        color: (isDark ? Colors.white : Colors.black).withOpacity(isDark ? 0.2 : 0.1),
        width: 1,
      ),
      boxShadow: getGlassShadow(context),
    );
  }

  /// Create premium card decoration
  static BoxDecoration getPremiumCardDecoration(BuildContext context, {
    double borderRadius = 20,
    double elevation = 8,
    Color? backgroundColor,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return BoxDecoration(
      borderRadius: BorderRadius.circular(borderRadius),
      color: backgroundColor ?? (isDark 
          ? Theme.of(context).colorScheme.surface.withOpacity(0.9)
          : Theme.of(context).colorScheme.surface.withOpacity(0.95)),
      boxShadow: getPremiumShadow(context, intensity: elevation / 8.0),
      border: Border.all(
        color: (isDark ? Colors.white : Colors.black).withOpacity(isDark ? 0.1 : 0.05),
        width: 1,
      ),
    );
  }

  // ===== LIGHT THEME =====
  static final ThemeData lightTheme = ThemeData(
    brightness: Brightness.light,
    useMaterial3: true,
    
    // Color Scheme
    colorScheme: const ColorScheme(
      brightness: Brightness.light,
      primary: _lightPrimary,
      onPrimary: _lightOnPrimary,
      primaryContainer: _lightPrimaryContainer,
      onPrimaryContainer: _lightOnPrimaryContainer,
      secondary: _lightSecondary,
      onSecondary: _lightOnSecondary,
      secondaryContainer: _lightSecondaryContainer,
      onSecondaryContainer: _lightOnSecondaryContainer,
      tertiary: _lightTertiary,
      onTertiary: _lightOnTertiary,
      tertiaryContainer: _lightTertiaryContainer,
      onTertiaryContainer: _lightOnTertiaryContainer,
      error: _lightError,
      onError: _lightOnError,
      errorContainer: _lightErrorContainer,
      onErrorContainer: _lightOnErrorContainer,
      surface: _lightSurface,
      onSurface: _lightOnSurface,
      surfaceContainerHighest: _lightSurfaceVariant,
      onSurfaceVariant: _lightOnSurfaceVariant,
      outline: _lightOutline,
      shadow: _lightShadow,
      inverseSurface: _lightInverseSurface,
      onInverseSurface: _lightInverseOnSurface,
      inversePrimary: _lightInversePrimary,
    ),

    // Enhanced App Bar Theme with 3D effects
    appBarTheme: const AppBarTheme(
      centerTitle: true,
      scrolledUnderElevation: 0,
      backgroundColor: Colors.transparent,
      elevation: 0,
      foregroundColor: _lightOnSurface,
      titleTextStyle: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        color: _lightOnSurface,
        letterSpacing: 0.5,
      ),
      shadowColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(20),
          bottomRight: Radius.circular(20),
        ),
      ),
    ),

    // Enhanced Card Theme with premium 3D effects
    cardTheme: CardThemeData(
      elevation: 0,
      shadowColor: Colors.transparent,
      color: _lightSurface.withOpacity(0.95),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: Colors.black.withOpacity(0.05),
          width: 1,
        ),
      ),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    ),

    // Enhanced Elevated Button Theme with 3D effects
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: _lightPrimary,
        foregroundColor: _lightOnPrimary,
        elevation: 8,
        shadowColor: _lightShadow.withOpacity(0.3),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        textStyle: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
        ),
        overlayColor: Colors.white.withOpacity(0.1),
      ),
    ),

    // Enhanced Outlined Button Theme
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: _lightPrimary,
        side: BorderSide(color: _lightPrimary.withOpacity(0.8), width: 1.5),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        textStyle: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
        ),
        overlayColor: _lightPrimary.withOpacity(0.1),
      ),
    ),

    // Enhanced Text Button Theme
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: _lightPrimary,
        textStyle: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
        ),
        overlayColor: _lightPrimary.withOpacity(0.1),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    ),

    // Enhanced Input Decoration Theme
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: _lightSurfaceVariant.withOpacity(0.8),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: _lightOutline.withOpacity(0.3), width: 1),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: _lightOutline.withOpacity(0.3), width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: _lightPrimary, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: _lightError, width: 1),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      hintStyle: TextStyle(color: _lightOnSurfaceVariant.withOpacity(0.6)),
    ),

    // Enhanced Floating Action Button Theme
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: _lightPrimary,
      foregroundColor: _lightOnPrimary,
      elevation: 12,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      extendedTextStyle: const TextStyle(
        fontWeight: FontWeight.w600,
        letterSpacing: 0.5,
      ),
    ),

    // Enhanced Icon Theme
    iconTheme: const IconThemeData(
      color: _lightOnSurfaceVariant,
      size: 24,
      opacity: 0.8,
    ),

    // Enhanced Divider Theme
    dividerTheme: DividerThemeData(
      color: _lightOutline.withOpacity(0.2),
      thickness: 1,
      space: 1,
    ),

    // Enhanced List Tile Theme
    listTileTheme: const ListTileThemeData(
      contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      titleTextStyle: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: _lightOnSurface,
        letterSpacing: 0.2,
      ),
      subtitleTextStyle: TextStyle(
        fontSize: 14,
        color: _lightOnSurfaceVariant,
        fontWeight: FontWeight.w400,
      ),
    ),

    // Enhanced Chip Theme
    chipTheme: ChipThemeData(
      backgroundColor: _lightSurfaceVariant.withOpacity(0.8),
      selectedColor: _lightPrimaryContainer.withOpacity(0.6),
      labelStyle: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: _lightOnSurface,
        letterSpacing: 0.2,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
    ),

    visualDensity: VisualDensity.adaptivePlatformDensity,
  );

  // ===== DARK THEME =====
  static final ThemeData darkTheme = ThemeData(
    brightness: Brightness.dark,
    useMaterial3: true,
    
    // Color Scheme
    colorScheme: const ColorScheme(
      brightness: Brightness.dark,
      primary: _darkPrimary,
      onPrimary: _darkOnPrimary,
      primaryContainer: _darkPrimaryContainer,
      onPrimaryContainer: _darkOnPrimaryContainer,
      secondary: _darkSecondary,
      onSecondary: _darkOnSecondary,
      secondaryContainer: _darkSecondaryContainer,
      onSecondaryContainer: _darkOnSecondaryContainer,
      tertiary: _darkTertiary,
      onTertiary: _darkOnTertiary,
      tertiaryContainer: _darkTertiaryContainer,
      onTertiaryContainer: _darkOnTertiaryContainer,
      error: _darkError,
      onError: _darkOnError,
      errorContainer: _darkErrorContainer,
      onErrorContainer: _darkOnErrorContainer,
      surface: _darkSurface,
      onSurface: _darkOnSurface,
      surfaceContainerHighest: _darkSurfaceVariant,
      onSurfaceVariant: _darkOnSurfaceVariant,
      outline: _darkOutline,
      shadow: _darkShadow,
      inverseSurface: _darkInverseSurface,
      onInverseSurface: _darkInverseOnSurface,
      inversePrimary: _darkInversePrimary,
    ),

    // Enhanced App Bar Theme with 3D effects (Dark Mode)
    appBarTheme: const AppBarTheme(
      centerTitle: true,
      scrolledUnderElevation: 0,
      backgroundColor: Colors.transparent,
      elevation: 0,
      foregroundColor: _darkOnSurface,
      titleTextStyle: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        color: _darkOnSurface,
        letterSpacing: 0.5,
      ),
      shadowColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(20),
          bottomRight: Radius.circular(20),
        ),
      ),
    ),

    // Enhanced Card Theme with premium 3D effects (Dark Mode)
    cardTheme: CardThemeData(
      elevation: 0,
      shadowColor: Colors.transparent,
      color: _darkSurface.withOpacity(0.9),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: Colors.white.withOpacity(0.1),
          width: 1,
        ),
      ),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    ),

    // Enhanced Elevated Button Theme with 3D effects (Dark Mode)
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: _darkPrimary,
        foregroundColor: _darkOnPrimary,
        elevation: 12,
        shadowColor: _darkShadow.withOpacity(0.5),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        textStyle: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
        ),
        overlayColor: Colors.white.withOpacity(0.1),
      ),
    ),

    // Enhanced Outlined Button Theme
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: _darkPrimary,
        side: BorderSide(color: _darkPrimary.withOpacity(0.8), width: 1.5),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        textStyle: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
        ),
        overlayColor: _darkPrimary.withOpacity(0.2),
      ),
    ),

    // Enhanced Text Button Theme
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: _darkPrimary,
        textStyle: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
        ),
        overlayColor: _darkPrimary.withOpacity(0.2),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    ),

    // Enhanced Input Decoration Theme
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: _darkSurfaceVariant.withOpacity(0.6),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: _darkOutline.withOpacity(0.3), width: 1),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: _darkOutline.withOpacity(0.3), width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: _darkPrimary, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: _darkError, width: 1),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      hintStyle: TextStyle(color: _darkOnSurfaceVariant.withOpacity(0.6)),
    ),

    // Enhanced Floating Action Button Theme
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: _darkPrimary,
      foregroundColor: _darkOnPrimary,
      elevation: 16,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      extendedTextStyle: const TextStyle(
        fontWeight: FontWeight.w600,
        letterSpacing: 0.5,
      ),
    ),

    // Enhanced Icon Theme
    iconTheme: const IconThemeData(
      color: _darkOnSurfaceVariant,
      size: 24,
      opacity: 0.9,
    ),

    // Enhanced Divider Theme
    dividerTheme: DividerThemeData(
      color: _darkOutline.withOpacity(0.2),
      thickness: 1,
      space: 1,
    ),

    // Enhanced List Tile Theme
    listTileTheme: const ListTileThemeData(
      contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      titleTextStyle: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: _darkOnSurface,
        letterSpacing: 0.2,
      ),
      subtitleTextStyle: TextStyle(
        fontSize: 14,
        color: _darkOnSurfaceVariant,
        fontWeight: FontWeight.w400,
      ),
    ),

    // Enhanced Chip Theme
    chipTheme: ChipThemeData(
      backgroundColor: _darkSurfaceVariant.withOpacity(0.8),
      selectedColor: _darkPrimaryContainer.withOpacity(0.6),
      labelStyle: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: _darkOnSurface,
        letterSpacing: 0.2,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
    ),

    visualDensity: VisualDensity.adaptivePlatformDensity,
  );

  // ===== ENHANCED THEME EXTENSIONS =====

  /// Get payment icon colors for circular payment grids - High Contrast & Visible
  static List<Color> getPaymentIconColors(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return [
      colorScheme.primary,
      colorScheme.secondary,
      colorScheme.tertiary,
      colorScheme.primaryContainer,
      colorScheme.secondaryContainer,
      colorScheme.tertiaryContainer,
      const Color(0xFF3B82F6), // Bright blue (high contrast)
      const Color(0xFF10B981), // Bright emerald (high contrast)
      const Color(0xFF8B5CF6), // Bright purple (high contrast)
      const Color(0xFFF59E0B), // Bright amber (high contrast)
      const Color(0xFF06B6D4), // Bright cyan (high contrast)
      const Color(0xFFEC4899), // Bright pink (high contrast)
    ];
  }

  /// Get expense/income indicator colors - High Contrast & Visible
  static Color getExpenseColor(BuildContext context) =>
      const Color(0xFFEF4444); // Bright red (high visibility)
      
  static Color getIncomeColor(BuildContext context) =>
      const Color(0xFF10B981); // Bright emerald (high visibility)

  /// Get enhanced 3D card elevation and shadow based on theme
  static List<BoxShadow> getCardShadow(BuildContext context, {double elevation = 4}) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return [
      // Main shadow
      BoxShadow(
        color: (isDark ? Colors.black : colorScheme.shadow).withOpacity(isDark ? 0.4 : 0.15),
        blurRadius: elevation * 2,
        offset: Offset(0, elevation),
        spreadRadius: 0,
      ),
      // Subtle inner shadow for depth
      BoxShadow(
        color: (isDark ? Colors.white : Colors.black).withOpacity(isDark ? 0.1 : 0.05),
        blurRadius: elevation,
        offset: Offset(0, -elevation * 0.5),
        spreadRadius: -elevation * 0.5,
      ),
    ];
  }

  /// Get glass morphism effect for modern UI elements
  static Decoration getGlassEffect(BuildContext context, {
    double borderRadius = 20,
    double opacity = 0.1,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final tintColor = isDark 
        ? Colors.white.withOpacity(opacity)
        : Colors.white.withOpacity(opacity * 0.8);
    
    return BoxDecoration(
      borderRadius: BorderRadius.circular(borderRadius),
      color: tintColor,
      border: Border.all(
        color: (isDark ? Colors.white : Colors.black).withOpacity(opacity * 1.5),
        width: 1,
      ),
      boxShadow: getGlassShadow(context),
    );
  }

  /// Get premium gradient background for hero sections
  static Decoration getHeroGradient(BuildContext context, {
    double borderRadius = 24,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return BoxDecoration(
      borderRadius: BorderRadius.circular(borderRadius),
      gradient: isDark ? darkBackgroundGradient : lightBackgroundGradient,
      boxShadow: getPremiumShadow(context, intensity: 1.5),
    );
  }

  /// Get enhanced 3D button decoration
  static BoxDecoration get3DButtonDecoration(BuildContext context, {
    Color? backgroundColor,
    bool isPressed = false,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    final bgColor = backgroundColor ?? colorScheme.primary;
    
    return BoxDecoration(
      borderRadius: BorderRadius.circular(16),
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          bgColor,
          bgColor.withOpacity(0.9),
        ],
      ),
      boxShadow: isPressed 
          ? getPressedShadow(context)
          : getPremiumShadow(context, intensity: 1.0),
      border: Border.all(
        color: Colors.white.withOpacity(0.1),
        width: 1,
      ),
    );
  }

  /// Get hierarchical spacing constants
  static EdgeInsets get sectionPadding => const EdgeInsets.symmetric(vertical: 24.0);
  static EdgeInsets get cardPadding => const EdgeInsets.all(20.0);
  static EdgeInsets get buttonPadding => const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0);
  
  /// Get border radius constants
  static double get radiusSm => 8.0;
  static double get radiusMd => 12.0;
  static double get radiusLg => 16.0;
  static double get radiusXl => 20.0;
  static double get radiusXxl => 24.0;
  static double get radiusFull => 50.0;
  
  /// Get spacing constants
  static double get spacingXs => 4.0;
  static double get spacingSm => 8.0;
  static double get spacingMd => 16.0;
  static double get spacingLg => 24.0;
  static double get spacingXl => 32.0;
  static double get spacingXxl => 48.0;

  /// Animation durations for smooth 3D transitions
  static Duration get fastAnimation => const Duration(milliseconds: 200);
  static Duration get normalAnimation => const Duration(milliseconds: 300);
  static Duration get slowAnimation => const Duration(milliseconds: 500);
}

/// Design spacing constants with 3D enhancements
class AppSpacing {
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 16.0;
  static const double lg = 24.0;
  static const double xl = 32.0;
  static const double xxl = 48.0;
  
  static const EdgeInsets sectionPadding = EdgeInsets.symmetric(vertical: lg);
  static const EdgeInsets cardPadding = EdgeInsets.all(md);
  static const EdgeInsets buttonPadding = EdgeInsets.symmetric(horizontal: lg, vertical: md);
}

/// Design border radius constants with 3D enhancements
class AppRadius {
  static const double sm = 8.0;
  static const double md = 12.0;
  static const double lg = 16.0;
  static const double xl = 20.0;
  static const double xxl = 24.0;
  static const double full = 50.0;
}

/// Design typography scale with enhanced readability
class AppTextStyle {
  static const double headlineLarge = 32.0;
  static const double headlineMedium = 28.0;
  static const double headlineSmall = 24.0;
  static const double titleLarge = 22.0;
  static const double titleMedium = 18.0;
  static const double titleSmall = 16.0;
  static const double bodyLarge = 16.0;
  static const double bodyMedium = 14.0;
  static const double bodySmall = 12.0;
  static const double labelLarge = 14.0;
  static const double labelMedium = 12.0;
  static const double labelSmall = 10.0;
}
