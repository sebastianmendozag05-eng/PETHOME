import 'package:flutter/material.dart';

class AppColors {
  static const Color primario = Color(0xFF8D5524);
  static const Color primarioClaro = Color(0xFFF1E6D6);
  static const Color acento = Color(0xFFD7263D);
  static const Color textoPrincipal = Color(0xFF2B1B14);
  static const Color textoSecundario = Color(0xFF6D5A4E);
  static const Color fondo = Color(0xFFFBF7F0);
}

class AppSpacing {
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 16.0;
  static const double lg = 24.0;
  static const double xl = 32.0;
}

OutlineInputBorder _borde(Color color, {double ancho = 1}) {
  return OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: BorderSide(color: color, width: ancho),
  );
}

ThemeData buildPethomeTheme() {
  return ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: AppColors.fondo,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.primario,
      primary: AppColors.primario,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.primario,
      foregroundColor: Colors.white,
      elevation: 0,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: _borde(const Color(0xFFD9CBB8)),
      enabledBorder: _borde(const Color(0xFFD9CBB8)),
      focusedBorder: _borde(AppColors.primario, ancho: 2),
      errorBorder: _borde(AppColors.acento),
      focusedErrorBorder: _borde(AppColors.acento, ancho: 2),
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 1,
      shadowColor: Colors.black26,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    chipTheme: const ChipThemeData(
      backgroundColor: AppColors.primarioClaro,
      side: BorderSide.none,
      shape: StadiumBorder(),
      labelStyle: TextStyle(color: AppColors.textoPrincipal),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    textTheme: const TextTheme(
      titleLarge: TextStyle(
        color: AppColors.textoPrincipal,
        fontSize: 24,
        fontWeight: FontWeight.bold,
      ),
      bodyMedium: TextStyle(fontSize: 14, color: AppColors.textoSecundario),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(56),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primario,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
  );
}
