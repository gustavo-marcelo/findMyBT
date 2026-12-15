import 'package:flutter/material.dart';

class AppColors {
  static const bg = Color(0xFF05070B);
  static const bg2 = Color(0xFF0B1018);
  static const panel = Color(0xFF0E1622);
  static const panelAlt = Color(0xFF121C2B);
  static const neonCyan = Color(0xFF00F5FF);
  static const neonMagenta = Color(0xFFFF2BD6);
  static const neonLime = Color(0xFFB8FF3C);
  static const text = Color(0xFFE6F7FF);
  static const muted = Color(0xFF8AA3B5);
  static const danger = Color(0xFFFF4D6D);
  static const warning = Color(0xFFFFC857);
  static const grid = Color(0xFF1D2A3A);
}

ThemeData buildAppTheme() {
  final base = ThemeData.dark(useMaterial3: true);
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.neonCyan,
    brightness: Brightness.dark,
    surface: AppColors.panel,
  ).copyWith(
    primary: AppColors.neonCyan,
    secondary: AppColors.neonMagenta,
    tertiary: AppColors.neonLime,
    surface: AppColors.panel,
    onSurface: AppColors.text,
    error: AppColors.danger,
  );

  return base.copyWith(
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.bg,
    canvasColor: AppColors.bg,
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        color: AppColors.text,
        fontSize: 20,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.1,
      ),
    ),
    cardTheme: CardThemeData(
      color: AppColors.panel.withValues(alpha: 0.92),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: AppColors.neonCyan.withValues(alpha: 0.18)),
      ),
      margin: EdgeInsets.zero,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.neonCyan.withValues(alpha: 0.14),
        foregroundColor: AppColors.neonCyan,
        side: BorderSide(color: AppColors.neonCyan.withValues(alpha: 0.7)),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: const TextStyle(fontWeight: FontWeight.w700, letterSpacing: 0.8),
      ),
    ),
    chipTheme: base.chipTheme.copyWith(
      backgroundColor: AppColors.panelAlt,
      side: BorderSide(color: AppColors.neonCyan.withValues(alpha: 0.2)),
      labelStyle: const TextStyle(color: AppColors.text, fontSize: 12),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
    ),
    dividerTheme: DividerThemeData(
      color: AppColors.grid.withValues(alpha: 0.8),
      thickness: 1,
    ),
    textTheme: base.textTheme.copyWith(
      headlineSmall: const TextStyle(
        color: AppColors.text,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.0,
      ),
      titleMedium: const TextStyle(
        color: AppColors.text,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.4,
      ),
      bodyMedium: const TextStyle(color: AppColors.text),
      bodySmall: const TextStyle(color: AppColors.muted),
      labelLarge: const TextStyle(
        color: AppColors.neonCyan,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.6,
      ),
    ),
  );
}
