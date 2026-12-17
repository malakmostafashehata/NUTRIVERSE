import 'package:flutter/material.dart';

import 'app_colors.dart';

class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,

      // ==========================================
      // GENERAL
      // ==========================================

      scaffoldBackgroundColor: AppColors.cream,

      primaryColor: AppColors.forest,

      colorScheme: const ColorScheme(
        brightness: Brightness.light,

        primary: AppColors.forest,
        onPrimary: AppColors.white,

        secondary: AppColors.peach,
        onSecondary: AppColors.white,

        error: AppColors.orange,
        onError: AppColors.white,

        surface: AppColors.white,
        onSurface: AppColors.darkText,
      ),

      // ==========================================
      // TYPOGRAPHY
      // ==========================================

      fontFamily: 'Inter',

      // ==========================================
      // APP BAR
      // ==========================================

      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.cream,
        foregroundColor: AppColors.darkText,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),

      // ==========================================
      // ELEVATED BUTTONS
      // ==========================================

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.forest,
          foregroundColor: AppColors.white,

          minimumSize: const Size(0, 50),

          padding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 14,
          ),

          elevation: 0,

          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),

      // ==========================================
      // OUTLINED BUTTONS
      // ==========================================

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.forest,

          side: const BorderSide(
            color: AppColors.forest,
            width: 1.5,
          ),

          minimumSize: const Size(0, 50),

          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),

      // ==========================================
      // TEXT BUTTONS
      // ==========================================

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.forest,
        ),
      ),

      // ==========================================
      // CARDS
      // ==========================================

      cardTheme: CardThemeData(
        color: AppColors.white,
        elevation: 0,
        margin: EdgeInsets.zero,

        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(
            color: AppColors.border,
          ),
        ),
      ),

      // ==========================================
      // INPUT FIELDS
      // ==========================================

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.white,

        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 15,
        ),

        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: AppColors.border,
          ),
        ),

        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: AppColors.border,
          ),
        ),

        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: AppColors.forest,
            width: 2,
          ),
        ),

        hintStyle: const TextStyle(
          color: AppColors.secondaryText,
        ),
      ),

      // ==========================================
      // DIVIDERS
      // ==========================================

      dividerTheme: const DividerThemeData(
        color: AppColors.border,
        thickness: 1,
      ),

      // ==========================================
      // PROGRESS INDICATORS
      // ==========================================

      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.forest,
      ),

      // ==========================================
      // ICONS
      // ==========================================

      iconTheme: const IconThemeData(
        color: AppColors.forest,
      ),
    );
  }
}