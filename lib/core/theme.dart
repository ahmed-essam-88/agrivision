import 'package:flutter/material.dart';

class AppColors {
  static const forest = Color(0xFF0A3D26);
  static const green = Color(0xFF2E8B3A);
  static const fresh = Color(0xFF7CC242);
  static const lime = Color(0xFFA3E635);
  static const soft = Color(0xFFF6FAF1);
  static const beige = Color(0xFFEFE6D2);
  static const earth = Color(0xFF8A6A45);
  static const clay = Color(0xFFC0773A);
  static const warn = Color(0xFFD98B1E);
  static const danger = Color(0xFFC0392B);
  static const info = Color(0xFF2B7BB9);
}

ThemeData buildTheme(Brightness b) {
  final dark = b == Brightness.dark;
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.green,
    brightness: b,
    primary: dark ? AppColors.fresh : AppColors.forest,
    secondary: AppColors.earth,
    surface: dark ? const Color(0xFF111A14) : AppColors.soft,
  );
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    fontFamily: 'Tajawal',
    scaffoldBackgroundColor: dark ? const Color(0xFF0C130E) : AppColors.soft,
  );
  return base.copyWith(
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      foregroundColor: dark ? Colors.white : AppColors.forest,
      titleTextStyle: TextStyle(
          fontFamily: 'Tajawal',
          fontWeight: FontWeight.w800,
          fontSize: 20,
          color: dark ? Colors.white : AppColors.forest),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: dark ? const Color(0xFF16221A) : Colors.white,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(
              color: dark ? const Color(0xFF223027) : const Color(0xFFE3EBD9))),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: dark ? const Color(0xFF16221A) : Colors.white,
      border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.grey.shade400)),
      enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(
              color: dark ? const Color(0xFF2C3D32) : const Color(0xFFD5DFC8))),
    ),
    filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
            backgroundColor: dark ? AppColors.fresh : AppColors.forest,
            foregroundColor: dark ? AppColors.forest : Colors.white,
            minimumSize: const Size(64, 50),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            textStyle: const TextStyle(
                fontFamily: 'Tajawal', fontWeight: FontWeight.w700, fontSize: 16))),
    outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
            minimumSize: const Size(64, 50),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            textStyle: const TextStyle(
                fontFamily: 'Tajawal', fontWeight: FontWeight.w700, fontSize: 15))),
    navigationBarTheme: NavigationBarThemeData(
      height: 68,
      backgroundColor: dark ? const Color(0xFF111A14) : Colors.white,
      indicatorColor: dark ? const Color(0xFF244B2D) : const Color(0xFFD9EEC8),
      labelTextStyle: WidgetStateProperty.all(const TextStyle(
          fontFamily: 'Tajawal', fontWeight: FontWeight.w700, fontSize: 12)),
    ),
    chipTheme: base.chipTheme.copyWith(
        labelStyle: const TextStyle(fontFamily: 'Tajawal', fontWeight: FontWeight.w500),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
  );
}
