import 'package:flutter/material.dart';

class AppTheme {
  // TripRent Brand Palette (matching design screenshot)
  static const Color primary = Color(0xFF1E5AF6); // Electric Royal Blue
  static const Color primaryLight = Color(0xFF3B82F6);
  static const Color primaryDark = Color(0xFF1D4ED8);
  static const Color primaryGradientStart = Color(0xFF1E5AF6);
  static const Color primaryGradientEnd = Color(0xFF0D3EC5);

  // Background & Surfaces (Modern Light Aesthetic)
  static const Color background = Color(0xFFF8FAFC); // Very light cool gray/white
  static const Color surface = Color(0xFFFFFFFF); // Pure white
  static const Color surfaceLight = Color(0xFFF1F5F9); // Light pill background
  static const Color surfaceSubtle = Color(0xFFF8FAFC);

  // Borders & Dividers
  static const Color cardBorder = Color(0xFFE2E8F0); // Subtle soft border
  static const Color cardBorderHover = Color(0xFFCBD5E1);
  static const Color divider = Color(0xFFE2E8F0);

  // Card Colors
  static const Color cardColor = Color(0xFFFFFFFF);
  static const Color bannerBlue = Color(0xFF1A56DB); // Vibrant blue card for categories
  static const Color footerBackground = Color(0xFF0B132B); // Midnight navy footer

  // Accents & Semantics
  static const Color accent = Color(0xFF0284C7);
  static const Color favoriteRed = Color(0xFFEF4444);
  static const Color starGold = Color(0xFFFBBF24);
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color danger = Color(0xFFEF4444);

  // Typography Colors
  static const Color textPrimary = Color(0xFF0F172A); // Charcoal / Deep Navy
  static const Color textSecondary = Color(0xFF475569); // Slate Gray
  static const Color textMuted = Color(0xFF94A3B8); // Light Slate
  static const Color textWhite = Color(0xFFFFFFFF);

  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF1E5AF6), Color(0xFF1D4ED8)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient heroBlueGradient = LinearGradient(
    colors: [Color(0xFF1E5AF6), Color(0xFF0942CD)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient bannerPromoGradient = LinearGradient(
    colors: [Color(0xFF1D4ED8), Color(0xFF1E40AF)],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  // Shadows
  static List<BoxShadow> get cardShadow => [
    BoxShadow(
      color: const Color(0xFF0F172A).withValues(alpha: 0.05),
      blurRadius: 14,
      offset: const Offset(0, 4),
    ),
  ];

  static List<BoxShadow> get hoverShadow => [
    BoxShadow(
      color: const Color(0xFF1E5AF6).withValues(alpha: 0.12),
      blurRadius: 20,
      offset: const Offset(0, 8),
    ),
  ];

  static List<BoxShadow> get floatingShadow => [
    BoxShadow(
      color: const Color(0xFF0F172A).withValues(alpha: 0.08),
      blurRadius: 24,
      offset: const Offset(0, 8),
    ),
  ];

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: background,
      primaryColor: primary,
      colorScheme: const ColorScheme.light(
        primary: primary,
        secondary: primaryLight,
        surface: surface,
        error: danger,
        onPrimary: Colors.white,
        onSurface: textPrimary,
      ),
      cardTheme: CardThemeData(
        color: cardColor,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: cardBorder, width: 1),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: surface,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        centerTitle: false,
        iconTheme: IconThemeData(color: textPrimary),
        titleTextStyle: TextStyle(
          color: textPrimary,
          fontSize: 18,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.3,
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: divider,
        thickness: 1,
      ),
    );
  }

  // Alias for backward compatibility
  static ThemeData get darkTheme => lightTheme;
}
