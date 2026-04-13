import 'package:flutter/material.dart';

class AppColors {
  // Backgrounds
  static const bg    = Color(0xFF050508);
  static const s1    = Color(0xFF0A0A12);
  static const s2    = Color(0xFF10101E);
  static const s3    = Color(0xFF16162A);
  static const dim   = Color(0xFF1E1E35);

  // Borders
  static const border = Color(0x12FFFFFF);

  // Brand
  static const accent  = Color(0xFF6C63FF);
  static const accent2 = Color(0xFF9D97FF);

  // Semantic
  static const gold    = Color(0xFFF0B429);
  static const gold2   = Color(0xFFFFD166);
  static const green   = Color(0xFF06D6A0);
  static const red     = Color(0xFFEF476F);
  static const blue    = Color(0xFF4ECDC4);

  // Text
  static const textPrimary = Color(0xFFF0EEF8);
  static const textMuted   = Color(0xFF6B6B8A);
  static const textDim     = Color(0xFF3A3A5C);
}

class AppTheme {
  static ThemeData get dark => ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: AppColors.bg,
    colorScheme: const ColorScheme.dark(
      primary:    AppColors.accent,
      secondary:  AppColors.gold,
      surface:    AppColors.s1,
      error:      AppColors.red,
    ),

    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.s1,
      elevation: 0,
      centerTitle: true,
      iconTheme: IconThemeData(color: AppColors.textMuted),
      titleTextStyle: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w800,
        color: AppColors.textPrimary,
      ),
    ),

    cardTheme: CardThemeData(
      color: AppColors.s1,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.border),
      ),
    ),

    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.s2,
      hintStyle: const TextStyle(color: AppColors.textMuted, fontSize: 13),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.accent, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.red),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    ),

    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.accent,
        foregroundColor: Colors.white,
        disabledBackgroundColor: AppColors.s3,
        disabledForegroundColor: AppColors.textMuted,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
        textStyle: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w800,
        ),
        elevation: 0,
      ),
    ),

    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.accent2,
        side: const BorderSide(color: AppColors.border),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
      ),
    ),

    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(
        foregroundColor: AppColors.textMuted,
      ),
    ),

    dividerTheme: const DividerThemeData(
      color: AppColors.border,
      thickness: 1,
      space: 1,
    ),

    snackBarTheme: SnackBarThemeData(
      backgroundColor: AppColors.s2,
      contentTextStyle: const TextStyle(color: AppColors.textPrimary),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      behavior: SnackBarBehavior.floating,
    ),

    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: AppColors.accent,
      linearTrackColor: AppColors.s3,
    ),

    chipTheme: ChipThemeData(
      backgroundColor: AppColors.s2,
      labelStyle: const TextStyle(color: AppColors.textPrimary, fontSize: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(99),
        side: const BorderSide(color: AppColors.border),
      ),
    ),

    textTheme: const TextTheme(
      displayLarge:  TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w900),
      displayMedium: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w800),
      headlineLarge: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w800),
      headlineMedium:TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w700),
      titleLarge:    TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w700),
      titleMedium:   TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w600),
      bodyLarge:     TextStyle(color: AppColors.textPrimary),
      bodyMedium:    TextStyle(color: AppColors.textMuted),
      labelSmall:    TextStyle(color: AppColors.textDim, letterSpacing: 1.2),
    ),
  );
}
