import 'package:flutter/material.dart';

class Citrus {
  static const bloodOrange = Color(0xFFFF4A01);
  static const tangerine = Color(0xFFFF8B00);
  static const leaf = Color(0xFF396C03);
  static const lime = Color(0xFFD8D92E);
  static const lemon = Color(0xFFFFD900);
  static const deepLeaf = Color(0xFF173319);
  static const ink = Color(0xFF14220C);
}

ThemeData buildTheme(Brightness b) {
  final dark = b == Brightness.dark;
  final bg = dark ? const Color(0xFF09130A) : const Color(0xFFF5F7EE);
  final card = dark ? const Color(0xFF122214) : Colors.white;
  final soft = dark ? const Color(0xFF1C301D) : const Color(0xFFECF1DC);
  final line = dark ? const Color(0xFF263D27) : const Color(0xFFE2E8D0);
  final scheme = ColorScheme.fromSeed(seedColor: Citrus.leaf, brightness: b).copyWith(
    primary: dark ? Citrus.lime : Citrus.leaf,
    onPrimary: dark ? Citrus.ink : Colors.white,
    secondary: Citrus.tangerine,
    surface: card,
    surfaceContainerHighest: soft,
    outlineVariant: line,
  );
  RoundedRectangleBorder round(double r, [BorderSide side = BorderSide.none]) =>
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(r), side: side);
  OutlineInputBorder field(Color c, [double w = 1]) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: c, width: w));
  const label = TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5);
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: bg,
    appBarTheme: AppBarTheme(
      backgroundColor: bg,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: TextStyle(color: scheme.onSurface, fontSize: 24, fontWeight: FontWeight.w900, letterSpacing: -0.5),
    ),
    cardTheme: CardThemeData(color: card, elevation: 0, shape: round(24, BorderSide(color: line))),
    filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
            backgroundColor: Citrus.tangerine, foregroundColor: Citrus.ink, minimumSize: const Size(64, 50), textStyle: label, shape: round(16))),
    outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(minimumSize: const Size(64, 50), textStyle: label, side: BorderSide(color: line), shape: round(16))),
    textButtonTheme: TextButtonThemeData(style: TextButton.styleFrom(textStyle: label)),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: soft,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: field(line),
      enabledBorder: field(line),
      focusedBorder: field(scheme.primary, 2),
    ),
    chipTheme: ChipThemeData(backgroundColor: card, side: BorderSide(color: line), shape: const StadiumBorder()),
    navigationBarTheme: NavigationBarThemeData(
        height: 68, backgroundColor: card, elevation: 0, indicatorColor: scheme.primary.withAlpha(45)),
    snackBarTheme: SnackBarThemeData(behavior: SnackBarBehavior.floating, shape: round(16)),
    bottomSheetTheme: BottomSheetThemeData(backgroundColor: card, showDragHandle: false, shape: round(28)),
    dialogTheme: DialogThemeData(backgroundColor: card, shape: round(28)),
    dividerTheme: DividerThemeData(color: line),
  );
}
