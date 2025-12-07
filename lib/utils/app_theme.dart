import 'package:flutter/material.dart';

class AppTheme {
  // Classic Light Color Theme
  
  // Primary Colors (Premium Modern Gradient)
  static const Color primaryColor = Color(0xFF2193F3); // Light Blue
  static const Color secondaryColor = Color(0xFF0969DA); // Dark Blue
  static const Color accentColor = Color(0xFF7ED321); // Green for highlights
  
  // Background & Surface
  static const Color backgroundColor = Color(0xFF2193F3); // Gradient start (for compatibility)
  static const Color creamBackground = Color(0xFF2193F3); // Gradient start (for compatibility)
  static const Color white = Color(0xFFFFFFFF); // White
  
  // Text Colors
  static const Color textPrimary = Color(0xFF1A1A1A); // Dark grey
  static const Color textSecondary = Color(0xFF6F6F6F); // Medium grey
  static const Color textOnMaroon = Color(0xFFFFFFFF); // White on primary
  static const Color textOnGold = Color(0xFFFFFFFF); // White on secondary
  
  // Legacy compatibility
  static const Color deepMaroon = primaryColor;
  static const Color royalMaroon = secondaryColor;
  static const Color burgundyGoldTint = secondaryColor;
  static const Color pureGold = secondaryColor;
  
  // Premium Modern Gradient Colors
  static const Color gradientStart = Color(0xFF2193F3); // Light Blue
  static const Color gradientEnd = Color(0xFF0969DA); // Dark Blue
  
  // Global Header Gradient (Premium Modern)
  static LinearGradient globalHeaderGradient = const LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFF2193F3), // Light Blue
      Color(0xFF0969DA), // Dark Blue
    ],
  );
  
  // Button Gradient (Premium Modern)
  static LinearGradient goldGradient = const LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [
      Color(0xFF2193F3), // Light Blue
      Color(0xFF0969DA), // Dark Blue
    ],
  );
  
  // Button Gradient (alias)
  static LinearGradient buttonGradient = const LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [
      Color(0xFF2193F3), // Light Blue
      Color(0xFF0969DA), // Dark Blue
    ],
  );
  
  // Gold Gradient Vertical (Premium Modern)
  static LinearGradient goldGradientVertical = const LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFF2193F3), // Light Blue
      Color(0xFF0969DA), // Dark Blue
    ],
  );
  
  // Maroon Gradient (Premium Modern)
  static LinearGradient maroonGradient = const LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF2193F3), // Light Blue
      Color(0xFF0969DA), // Dark Blue
    ],
  );
  
  // Background Gradient (Premium Modern)
  static LinearGradient backgroundGradient = const LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFF2193F3), // Light Blue
      Color(0xFF0969DA), // Dark Blue
    ],
  );
  
  // Radius Constants
  static const double btnRadius = 18.0; // Button radius
  static const double cardRadius = 16.0; // Card radius
  static const double headerRadius = 22.0; // Major header radius
  
  // Shadows (lighter for Classic Light theme)
  static List<BoxShadow> goldShadow = [
    BoxShadow(
      color: Colors.black.withOpacity(0.08),
      blurRadius: 8,
      offset: const Offset(0, 2),
    ),
  ];
  
  static List<BoxShadow> maroonShadow = [
    BoxShadow(
      color: Colors.black.withOpacity(0.08),
      blurRadius: 8,
      offset: const Offset(0, 2),
    ),
  ];
  
  static List<BoxShadow> cardShadow = [
    BoxShadow(
      color: Colors.black12,
      blurRadius: 8,
      offset: const Offset(0, 2),
    ),
  ];
  
  // Legacy compatibility aliases
  static const Color primaryMaroon = deepMaroon;
  static const Color primaryMaroonDark = deepMaroon;
  static const Color accentGold = pureGold;
  static const Color goldHighlight = burgundyGoldTint;
  static const Color bgCream = creamBackground;
  static const Color cardWhite = white;
  static const Color primaryText = textPrimary;
  static const Color bodyText = textSecondary;
  static const Color dividerColor = Color(0xFFE5E5E5);
  
  // Legacy gradients (mapped to new theme)
  static LinearGradient primaryGradient = globalHeaderGradient;
  static LinearGradient primaryGradientVertical = globalHeaderGradient;
  static LinearGradient goldToDeepGoldGradient = goldGradient;
  static LinearGradient redToGoldGradient = goldGradient;
  static const Color premiumBackground = creamBackground;
  static const Color cardBackground = creamBackground;
  static const Color accentGold1 = pureGold;
  static const Color accentGold2 = burgundyGoldTint;
  static const Color accentGold3 = burgundyGoldTint;
  static List<BoxShadow> premiumShadow = goldShadow;
  static List<BoxShadow> subtleShadow = cardShadow;
  
  // Get Theme Data
  static ThemeData getTheme() {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.light(
        primary: primaryColor,
        secondary: secondaryColor,
        surface: white,
        onPrimary: textPrimary,
        onSecondary: textPrimary,
        onSurface: Color(0xFF2D2D2D),
      ),
      scaffoldBackgroundColor: creamBackground,
      cardTheme: CardThemeData(
        elevation: 2,
        shadowColor: deepMaroon.withOpacity(0.15),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(cardRadius),
        ),
        color: white,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(cardRadius),
          borderSide: BorderSide(color: primaryColor, width: 1.2),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(cardRadius),
          borderSide: BorderSide(color: Colors.grey.shade300, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(cardRadius),
          borderSide: BorderSide(color: primaryColor, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        labelStyle: TextStyle(
          color: textPrimary.withOpacity(0.7),
          fontSize: 14,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          elevation: 0,
          shadowColor: Colors.transparent,
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: primaryColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(btnRadius),
          ),
        ),
      ),
      appBarTheme: AppBarTheme(
        elevation: 0,
        centerTitle: true,
        backgroundColor: Colors.transparent,
        foregroundColor: Color(0xFF2D2D2D),
        titleTextStyle: const TextStyle(
          color: Color(0xFF2D2D2D),
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
      ),
      dividerTheme: DividerThemeData(
        color: dividerColor,
        thickness: 1,
        space: 1,
      ),
    );
  }
}
