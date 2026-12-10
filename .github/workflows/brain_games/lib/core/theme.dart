import 'package:flutter/material.dart';

class AppColors {
  static const Color background = Color(0xFFF8F9FA);
  static const Color surface = Colors.white;
  static const Color border = Color(0xFFE5E7EB);
  static const Color ink = Color(0xFF1F2937);
  static const Color muted = Color(0xFF6B7280);
  static const Color mental = Color(0xFF2563EB); // blue
  static const Color puzzle = Color(0xFF7C3AED); // purple
  static const Color word = Color(0xFF059669); // emerald
  static const Color daily = Color(0xFFF97316); // orange
  static const Color danger = Color(0xFFDC2626);
}

/// Color with the given opacity (0..1) - works on every Flutter version.
Color tint(Color c, double opacity) => c.withAlpha((opacity * 255).round());

Color categoryColor(String id) {
  switch (id) {
    case 'puzzle':
      return AppColors.puzzle;
    case 'word':
      return AppColors.word;
    case 'daily':
      return AppColors.daily;
    default:
      return AppColors.mental;
  }
}

ThemeData buildTheme() {
  final radius = RoundedRectangleBorder(borderRadius: BorderRadius.circular(14));
  return ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.mental,
      brightness: Brightness.light,
    ),
    scaffoldBackgroundColor: AppColors.background,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.background,
      foregroundColor: AppColors.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      titleTextStyle: TextStyle(
        color: AppColors.ink,
        fontSize: 20,
        fontWeight: FontWeight.w700,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(0, 48),
        shape: radius,
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, 44),
        shape: radius,
        side: const BorderSide(color: AppColors.border),
        foregroundColor: AppColors.ink,
      ),
    ),
  );
}
