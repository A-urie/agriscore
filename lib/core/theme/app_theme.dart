import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  // Couleurs principales AgriScore
  static const Color vertForet = Color(0xFF2D6A4F);
  static const Color vertCroissance = Color(0xFF52B788);
  static const Color or = Color(0xFFD4A017);

  // Couleurs fonctionnelles
  static const Color blanc = Color(0xFFFFFFFF);
  static const Color grisClaire = Color(0xFFF5F5F5);
  static const Color grisFonce = Color(0xFF333333);
  static const Color rouge = Color(0xFFE63946);
  static const Color orange = Color(0xFFFF9F1C);

  // Alias charte graphique (compatibilité)
  static const Color primary = vertForet;
  static const Color secondary = vertCroissance;
  static const Color accent = or;
  static const Color background = Color(0xFFF8F9FA);
  static const Color surface = blanc;
  static const Color error = rouge;

  static const Color textPrimary = Color(0xFF1B1B1B);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color textLight = blanc;

  // Score colors
  static const Color scoreLow = rouge;
  static const Color scoreMedium = orange;
  static const Color scoreHigh = vertForet;
}

class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      primaryColor: AppColors.vertForet,
      scaffoldBackgroundColor: AppColors.grisClaire,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.vertForet,
        primary: AppColors.vertForet,
        secondary: AppColors.vertCroissance,
        tertiary: AppColors.or,
      ),
      textTheme: GoogleFonts.poppinsTextTheme(),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.vertForet,
        foregroundColor: AppColors.blanc,
        elevation: 0,
        titleTextStyle: GoogleFonts.poppins(
          color: AppColors.blanc,
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.vertForet,
          foregroundColor: AppColors.blanc,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.blanc,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.vertCroissance),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.vertForet, width: 2),
        ),
      ),
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      primaryColor: AppColors.vertCroissance,
      scaffoldBackgroundColor: const Color(0xFF121212),
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.vertForet,
        primary: AppColors.vertCroissance,
        secondary: AppColors.vertForet,
        tertiary: AppColors.or,
        brightness: Brightness.dark,
      ),
      textTheme: GoogleFonts.poppinsTextTheme(ThemeData.dark().textTheme),
      appBarTheme: AppBarTheme(
        backgroundColor: const Color(0xFF1B1B1B),
        foregroundColor: AppColors.blanc,
        elevation: 0,
        titleTextStyle: GoogleFonts.poppins(
          color: AppColors.blanc,
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.vertCroissance,
          foregroundColor: AppColors.blanc,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF1E1E1E),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.vertCroissance),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.vertForet, width: 2),
        ),
      ),
    );
  }
}