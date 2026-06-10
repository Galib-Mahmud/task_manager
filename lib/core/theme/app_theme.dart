// lib/core/theme/app_theme.dart

import 'package:flutter/material.dart';

class AppTheme {
  // Glassmorphism palette
  static const Color primary = Color(0xFF6C63FF);
  static const Color secondary = Color(0xFF03DAC6);
  static const Color bgDark = Color(0xFF0F0E1A);
  static const Color bgCard = Color(0x22FFFFFF);
  static const Color bgCardBorder = Color(0x33FFFFFF);
  static const Color textPrimary = Color(0xFFF5F5FF);
  static const Color textSecondary = Color(0xAAF5F5FF);
  static const Color success = Color(0xFF4CAF50);
  static const Color danger = Color(0xFFEF5350);
  static const Color gradient1 = Color(0xFF6C63FF);
  static const Color gradient2 = Color(0xFFFF6584);

  static ThemeData get darkTheme => ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: bgDark,
    colorScheme: const ColorScheme.dark(
      primary: primary,
      secondary: secondary,
      surface: bgCard,
    ),
    fontFamily: 'Roboto',
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        color: textPrimary,
        fontSize: 22,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.5,
      ),
      iconTheme: IconThemeData(color: textPrimary),
    ),
    textTheme: const TextTheme(
      headlineMedium: TextStyle(
          color: textPrimary, fontSize: 24, fontWeight: FontWeight.bold),
      bodyLarge:
      TextStyle(color: textPrimary, fontSize: 16),
      bodyMedium:
      TextStyle(color: textSecondary, fontSize: 14),
      labelLarge: TextStyle(
          color: textPrimary, fontSize: 14, fontWeight: FontWeight.w600),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: const Color(0xFF1E1B2E),
      contentTextStyle:
      const TextStyle(color: textPrimary),
      shape:
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      behavior: SnackBarBehavior.floating,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: bgCard,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: bgCardBorder),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: bgCardBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: primary, width: 1.5),
      ),
      labelStyle: const TextStyle(color: textSecondary),
      hintStyle: const TextStyle(color: textSecondary),
    ),
  );
}