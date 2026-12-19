import 'package:flutter/material.dart';

import 'package:nutriverse/core/theme/app_colors.dart';

class AppTheme {
  AppTheme._();

  // ============================================================
  // LIGHT THEME
  // ============================================================

  static ThemeData get lightTheme {
    return _buildTheme(Brightness.light);
  }

  // ============================================================
  // DARK THEME
  // ============================================================

  static ThemeData get darkTheme {
    return _buildTheme(Brightness.dark);
  }

  // ============================================================
  // THEME BUILDER
  // ============================================================

  static ThemeData _buildTheme(Brightness brightness) {
    final bool isDark = brightness == Brightness.dark;

    final Color background =
        isDark ? const Color(0xFF17200F) : Citrus.cream;

    final Color surface =
        isDark ? const Color(0xFF202A17) : Citrus.white;

    final Color text =
        isDark ? Citrus.cream : Citrus.ink;

    final Color secondaryText =
        isDark ? const Color(0xFFB9B9AE) : Citrus.secondaryText;

    final Color border =
        isDark ? const Color(0xFF39422F) : Citrus.border;

    return ThemeData(
      useMaterial3: true,

      // ========================================================
      // GENERAL
      // ========================================================

      brightness: brightness,
      scaffoldBackgroundColor: background,
      primaryColor: Citrus.forest,

      colorScheme: ColorScheme(
        brightness: brightness,

        primary: Citrus.forest,
        onPrimary: Citrus.white,

        secondary: Citrus.tangerine,
        onSecondary: Citrus.white,

        tertiary: Citrus.lemon,
        onTertiary: Citrus.ink,

        error: Citrus.bloodOrange,
        onError: Citrus.white,

        surface: surface,
        onSurface: text,

        surfaceContainerHighest:
            isDark ? const Color(0xFF303A26) : Citrus.lightGreen,

        onSurfaceVariant: secondaryText,

        outline: border,
        outlineVariant: border,

        inverseSurface: text,
        onInverseSurface: background,
        inversePrimary: Citrus.sage,

        scrim: Colors.black54,
      ),

      // ========================================================
      // TYPOGRAPHY
      // ========================================================

      fontFamily: 'Inter',

      textTheme: TextTheme(
        bodyLarge: TextStyle(
          color: text,
        ),
        bodyMedium: TextStyle(
          color: text,
        ),
        bodySmall: TextStyle(
          color: secondaryText,
        ),
        titleLarge: TextStyle(
          color: text,
          fontWeight: FontWeight.w800,
        ),
        titleMedium: TextStyle(
          color: text,
          fontWeight: FontWeight.w700,
        ),
        titleSmall: TextStyle(
          color: text,
          fontWeight: FontWeight.w700,
        ),
        headlineLarge: TextStyle(
          color: text,
          fontWeight: FontWeight.w900,
        ),
        headlineMedium: TextStyle(
          color: text,
          fontWeight: FontWeight.w900,
        ),
        headlineSmall: TextStyle(
          color: text,
          fontWeight: FontWeight.w800,
        ),
      ),

      // ========================================================
      // APP BAR
      // ========================================================

      appBarTheme: AppBarTheme(
        backgroundColor: background,
        foregroundColor: text,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),

      // ========================================================
      // ELEVATED BUTTONS
      // ========================================================

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: Citrus.forest,
          foregroundColor: Citrus.white,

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

      // ========================================================
      // FILLED BUTTONS
      // ========================================================

      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: Citrus.forest,
          foregroundColor: Citrus.white,

          minimumSize: const Size(0, 50),

          padding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 14,
          ),

          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),

      // ========================================================
      // OUTLINED BUTTONS
      // ========================================================

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: Citrus.forest,

          side: const BorderSide(
            color: Citrus.forest,
            width: 1.5,
          ),

          minimumSize: const Size(0, 50),

          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),

      // ========================================================
      // TEXT BUTTONS
      // ========================================================

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: Citrus.forest,
        ),
      ),

      // ========================================================
      // CARDS
      // ========================================================

      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        margin: EdgeInsets.zero,

        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: border,
          ),
        ),
      ),

      // ========================================================
      // INPUT FIELDS
      // ========================================================

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,

        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 15,
        ),

        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: border,
          ),
        ),

        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: border,
          ),
        ),

        focusedBorder: const OutlineInputBorder(
          borderRadius: BorderRadius.all(
            Radius.circular(12),
          ),
          borderSide: BorderSide(
            color: Citrus.forest,
            width: 2,
          ),
        ),

        hintStyle: TextStyle(
          color: secondaryText,
        ),
      ),

      // ========================================================
      // DIVIDERS
      // ========================================================

      dividerTheme: DividerThemeData(
        color: border,
        thickness: 1,
      ),

      // ========================================================
      // PROGRESS INDICATORS
      // ========================================================

      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: Citrus.forest,
      ),

      // ========================================================
      // ICONS
      // ========================================================

      iconTheme: const IconThemeData(
        color: Citrus.forest,
      ),

      // ========================================================
      // CHECKBOX
      // ========================================================

      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith<Color?>(
          (states) {
            if (states.contains(WidgetState.selected)) {
              return Citrus.forest;
            }

            return null;
          },
        ),
      ),

      // ========================================================
      // SWITCH
      // ========================================================

      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith<Color?>(
          (states) {
            if (states.contains(WidgetState.selected)) {
              return Citrus.forest;
            }

            return null;
          },
        ),
        trackColor: WidgetStateProperty.resolveWith<Color?>(
          (states) {
            if (states.contains(WidgetState.selected)) {
              return Citrus.lightGreen;
            }

            return null;
          },
        ),
      ),
    );
  }
}


/// Global theme builder used by main.dart.
///
/// Keeping this function means existing code such as
/// buildTheme(Brightness.light) continues to work.
ThemeData buildTheme(Brightness brightness) {
  return brightness == Brightness.light
      ? AppTheme.lightTheme
      : AppTheme.darkTheme;
}