import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class LightModeColors {
  static const background = Color(0xFFFFFFFF);
  static const surface = Color(0xFFF8FAFC);
  static const surfaceVariant = Color(0xFFE8EDF2);
  static const onBackground = Color(0xFF1C1C1C);
  static const onSurface = Color(0xFF1C1C1C);
  static const primary = Color(0xFF0EA5E9);
  static const onPrimary = Color(0xFFFFFFFF);
  static const secondary = Color(0xFFF59E0B);
  static const onSecondary = Color(0xFFFFFFFF);
  static const success = Color(0xFF10B981);
  static const error = Color(0xFFEF4444);
  static const textSecondary = Color(0xFF64748B);
  static const border = Color(0xFFE8EDF2);
}

class DarkModeColors {
  static const background = Color(0xFF0F1419);
  static const surface = Color(0xFF1E2430);
  static const surfaceVariant = Color(0xFF2A3340);
  static const onBackground = Color(0xFFE0E0E0);
  static const onSurface = Color(0xFFE0E0E0);
  static const primary = Color(0xFF0EA5E9);
  static const onPrimary = Color(0xFFFFFFFF);
  static const secondary = Color(0xFFF59E0B);
  static const onSecondary = Color(0xFF1C1C1C);
  static const success = Color(0xFF10B981);
  static const error = Color(0xFFEF4444);
  static const textSecondary = Color(0xFF94A3B8);
  static const border = Color(0xFF2A3340);
}

ThemeData get lightTheme => ThemeData(
  useMaterial3: true,
  brightness: Brightness.light,
  scaffoldBackgroundColor: LightModeColors.background,
  colorScheme: ColorScheme.light(
    primary: LightModeColors.primary,
    onPrimary: LightModeColors.onPrimary,
    secondary: LightModeColors.secondary,
    onSecondary: LightModeColors.onSecondary,
    surface: LightModeColors.surface,
    onSurface: LightModeColors.onSurface,
    error: LightModeColors.error,
  ),
  appBarTheme: AppBarTheme(
    backgroundColor: LightModeColors.background,
    foregroundColor: LightModeColors.onBackground,
    elevation: 0,
    centerTitle: true,
    titleTextStyle: GoogleFonts.inter(
      fontSize: 18,
      fontWeight: FontWeight.w600,
      color: LightModeColors.onBackground,
    ),
  ),
  cardTheme: CardThemeData(
    color: LightModeColors.surface,
    elevation: 0,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: BorderSide(color: LightModeColors.border, width: 1),
    ),
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: LightModeColors.primary,
      foregroundColor: LightModeColors.onPrimary,
      elevation: 0,
      padding: EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      textStyle: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600),
    ),
  ),
  outlinedButtonTheme: OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      foregroundColor: LightModeColors.primary,
      side: BorderSide(color: LightModeColors.primary, width: 1.5),
      padding: EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      textStyle: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600),
    ),
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: LightModeColors.surface,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: LightModeColors.border, width: 1),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: LightModeColors.border, width: 1),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: LightModeColors.primary, width: 1.5),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: LightModeColors.error, width: 1),
    ),
    contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    labelStyle: GoogleFonts.inter(color: LightModeColors.textSecondary),
    hintStyle: GoogleFonts.inter(color: LightModeColors.textSecondary),
  ),
  textTheme: TextTheme(
    displayLarge: GoogleFonts.inter(fontSize: 32, fontWeight: FontWeight.bold, color: LightModeColors.onBackground),
    displayMedium: GoogleFonts.inter(fontSize: 28, fontWeight: FontWeight.bold, color: LightModeColors.onBackground),
    displaySmall: GoogleFonts.inter(fontSize: 24, fontWeight: FontWeight.w600, color: LightModeColors.onBackground),
    headlineLarge: GoogleFonts.inter(fontSize: 22, fontWeight: FontWeight.w600, color: LightModeColors.onBackground),
    headlineMedium: GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.w600, color: LightModeColors.onBackground),
    headlineSmall: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w600, color: LightModeColors.onBackground),
    titleLarge: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w600, color: LightModeColors.onBackground),
    titleMedium: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600, color: LightModeColors.onBackground),
    titleSmall: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600, color: LightModeColors.onBackground),
    bodyLarge: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.normal, color: LightModeColors.onBackground),
    bodyMedium: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.normal, color: LightModeColors.onBackground),
    bodySmall: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.normal, color: LightModeColors.textSecondary),
    labelLarge: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w500, color: LightModeColors.onBackground),
    labelMedium: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w500, color: LightModeColors.onBackground),
    labelSmall: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w500, color: LightModeColors.textSecondary),
  ),
  iconTheme: IconThemeData(color: LightModeColors.onBackground),
  floatingActionButtonTheme: FloatingActionButtonThemeData(
    backgroundColor: LightModeColors.primary,
    foregroundColor: LightModeColors.onPrimary,
    elevation: 2,
  ),
);

ThemeData get darkTheme => ThemeData(
  useMaterial3: true,
  brightness: Brightness.dark,
  scaffoldBackgroundColor: DarkModeColors.background,
  colorScheme: ColorScheme.dark(
    primary: DarkModeColors.primary,
    onPrimary: DarkModeColors.onPrimary,
    secondary: DarkModeColors.secondary,
    onSecondary: DarkModeColors.onSecondary,
    surface: DarkModeColors.surface,
    onSurface: DarkModeColors.onSurface,
    error: DarkModeColors.error,
  ),
  appBarTheme: AppBarTheme(
    backgroundColor: DarkModeColors.background,
    foregroundColor: DarkModeColors.onBackground,
    elevation: 0,
    centerTitle: true,
    titleTextStyle: GoogleFonts.inter(
      fontSize: 18,
      fontWeight: FontWeight.w600,
      color: DarkModeColors.onBackground,
    ),
  ),
  cardTheme: CardThemeData(
    color: DarkModeColors.surface,
    elevation: 0,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: BorderSide(color: DarkModeColors.border, width: 1),
    ),
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: DarkModeColors.primary,
      foregroundColor: DarkModeColors.onPrimary,
      elevation: 0,
      padding: EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      textStyle: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600),
    ),
  ),
  outlinedButtonTheme: OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      foregroundColor: DarkModeColors.primary,
      side: BorderSide(color: DarkModeColors.primary, width: 1.5),
      padding: EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      textStyle: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600),
    ),
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: DarkModeColors.surface,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: DarkModeColors.border, width: 1),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: DarkModeColors.border, width: 1),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: DarkModeColors.primary, width: 1.5),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: DarkModeColors.error, width: 1),
    ),
    contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    labelStyle: GoogleFonts.inter(color: DarkModeColors.textSecondary),
    hintStyle: GoogleFonts.inter(color: DarkModeColors.textSecondary),
  ),
  textTheme: TextTheme(
    displayLarge: GoogleFonts.inter(fontSize: 32, fontWeight: FontWeight.bold, color: DarkModeColors.onBackground),
    displayMedium: GoogleFonts.inter(fontSize: 28, fontWeight: FontWeight.bold, color: DarkModeColors.onBackground),
    displaySmall: GoogleFonts.inter(fontSize: 24, fontWeight: FontWeight.w600, color: DarkModeColors.onBackground),
    headlineLarge: GoogleFonts.inter(fontSize: 22, fontWeight: FontWeight.w600, color: DarkModeColors.onBackground),
    headlineMedium: GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.w600, color: DarkModeColors.onBackground),
    headlineSmall: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w600, color: DarkModeColors.onBackground),
    titleLarge: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w600, color: DarkModeColors.onBackground),
    titleMedium: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600, color: DarkModeColors.onBackground),
    titleSmall: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600, color: DarkModeColors.onBackground),
    bodyLarge: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.normal, color: DarkModeColors.onBackground),
    bodyMedium: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.normal, color: DarkModeColors.onBackground),
    bodySmall: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.normal, color: DarkModeColors.textSecondary),
    labelLarge: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w500, color: DarkModeColors.onBackground),
    labelMedium: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w500, color: DarkModeColors.onBackground),
    labelSmall: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w500, color: DarkModeColors.textSecondary),
  ),
  iconTheme: IconThemeData(color: DarkModeColors.onBackground),
  floatingActionButtonTheme: FloatingActionButtonThemeData(
    backgroundColor: DarkModeColors.primary,
    foregroundColor: DarkModeColors.onPrimary,
    elevation: 2,
  ),
);
