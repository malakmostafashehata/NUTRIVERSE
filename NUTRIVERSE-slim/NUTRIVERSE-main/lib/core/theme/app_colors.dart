import 'package:flutter/material.dart';

/// NUTRIVERSE Citrus color system.
///
/// This is the single source of truth for the application's colors.
class Citrus {
  Citrus._();

  // ============================================================
  // BRAND COLORS
  // ============================================================

  static const Color forest = Color(0xFF396C03);
  static const Color sage = Color(0xFFD8D92E);
  static const Color cream = Color(0xFFF8F7F2);

  static const Color tangerine = Color(0xFFFF8B00);
  /// The ONE orange of the app. `bloodOrange` is kept only as an alias so
  /// old code keeps compiling - it is exactly the same color as `tangerine`.
  static const Color orange = tangerine;
  static const Color bloodOrange = tangerine;
  static const Color lemon = Color(0xFFFFD900);

  // ============================================================
  // TEXT
  // ============================================================

  static const Color ink = Color(0xFF252525);
  static const Color secondaryText = Color(0xFF6B6B6B);

  // ============================================================
  // BASIC
  // ============================================================

  static const Color white = Color(0xFFFFFFFF);
  static const Color border = Color(0xFFE5E4DC);

  // ============================================================
  // LIGHT BACKGROUNDS
  // ============================================================

  static const Color lightGreen = Color(0xFFEAF3DF);
  static const Color lightOrange = Color(0xFFFFE9DD);
  static const Color lightYellow = Color(0xFFFFF8CC);

  // ============================================================
  // SEMANTIC ALIASES
  // ============================================================

  static const Color leaf = forest;
  static const Color deepLeaf = forest;
  static const Color lime = sage;
}


/// Backwards-compatible color class.
///
/// Existing files that still use AppColors will continue to work.
/// New Citrus-based screens should use Citrus directly.
class AppColors {
  AppColors._();

  static const Color forest = Citrus.forest;
  static const Color sage = Citrus.sage;
  static const Color cream = Citrus.cream;
  static const Color peach = Citrus.tangerine;
  static const Color orange = Citrus.tangerine;
  static const Color yellow = Citrus.lemon;

  static const Color darkText = Citrus.ink;
  static const Color secondaryText = Citrus.secondaryText;

  static const Color white = Citrus.white;
  static const Color border = Citrus.border;

  static const Color lightGreen = Citrus.lightGreen;
  static const Color lightOrange = Citrus.lightOrange;
  static const Color lightYellow = Citrus.lightYellow;
}