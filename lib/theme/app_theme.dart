import 'package:flutter/material.dart';

class AppColors {
  static const Color primaryBlue = Color(0xFF1B68D1);
  static const Color darkBlue = Color(0xFF0D3B7A);
  static const Color headerBlue = Color(0xFF2962C7);
  static const Color lightBlue = Color(0xFFE8F0FE);
  static const Color skyBlue = Color(0xFF87CEEB);
  static const Color backgroundLight = Color(0xFFF0F4FA);
  static const Color backgroundWhite = Color(0xFFFAFBFD);
  static const Color white = Colors.white;
  static const Color black = Color(0xFF1A1A1A);
  static const Color grey600 = Color(0xFF6B7280);
  static const Color grey400 = Color(0xFF9CA3AF);
  static const Color grey200 = Color(0xFFE5E7EB);
  static const Color grey100 = Color(0xFFF3F4F6);
  static const Color borderColor = Color(0xFFD1D5DB);
  static const Color chipBackground = Color(0xFFDDE8F8);
  static const Color chipBorder = Color(0xFFB0C9F0);

  // Status colors
  static const Color statusCompleted = Color(0xFF10B981);
  static const Color statusDrafted = Color(0xFFF59E0B);
  static const Color statusFailed = Color(0xFFEF4444);

  // Toggle colors
  static const Color toggleActive = primaryBlue;
  static const Color toggleInactive = Color(0xFFE5E7EB);
  static const Color toggleActiveText = white;
  static const Color toggleInactiveText = Color(0xFF374151);

  // Tab colors
  static const Color tabActive = primaryBlue;
  static const Color tabInactive = Color(0xFFE8ECF1);
  static const Color tabActiveText = white;
  static const Color tabInactiveText = Color(0xFF374151);

  // Button colors
  static const Color submitButton = primaryBlue;
  static const Color draftButton = Color(0xFF9CA3AF);
  static const Color editIcon = Color(0xFF6366F1);
  static const Color deleteIcon = Color(0xFFEF4444);
}

class AppTheme {
  static ThemeData get theme {
    return ThemeData(
      useMaterial3: true,
      fontFamily: 'Inter',
      scaffoldBackgroundColor: AppColors.backgroundLight,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primaryBlue,
        primary: AppColors.primaryBlue,
        surface: AppColors.backgroundLight,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.white,
        foregroundColor: AppColors.black,
        elevation: 0,
      ),
      cardTheme: CardThemeData(
        color: AppColors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: const BorderSide(color: AppColors.grey200),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.borderColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.primaryBlue, width: 2),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      dataTableTheme: const DataTableThemeData(
        headingTextStyle: TextStyle(
          color: AppColors.primaryBlue,
          fontWeight: FontWeight.w600,
          fontSize: 14,
        ),
        dataTextStyle: TextStyle(
          color: AppColors.black,
          fontSize: 13,
        ),
      ),
    );
  }
}
