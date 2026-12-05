import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Color tokens for the minimal white and faint green ShetiVaidya aesthetic.
abstract final class AppColors {
  static const Color background = Color(0xFFFFFFFF);
  static const Color surfaceFaint = Color(0xFFF4FAF5);
  static const Color surfaceMuted = Color(0xFFE5F3E8);
  static const Color surfaceGlow = Color(0xFFEDF7EF);
  static const Color border = Color(0xFF9AC5A4);
  static const Color borderStrong = Color(0xFF6BA67A);

  static const Color primary = Color(0xFF1B6B3A);
  static const Color primaryLight = Color(0xFF2D8650);
  static const Color primarySoft = Color(0xFF479D68);
  static const Color onlineDot = Color(0xFF3FB950);

  static const Color textPrimary = Color(0xFF152017);
  static const Color textSecondary = Color(0xFF5A6D5E);
  static const Color textHint = Color(0xFF8C9E90);

  static const Color warningBg = Color(0xFFFFF7E6);
  static const Color warningText = Color(0xFFB36B00);
  static const Color danger = Color(0xFFC62828);
  static const Color dangerBg = Color(0xFFFFEBEE);

  static const Color videoCanvas = Color(0xFF17281E);
  static const Color videoCanvasLight = Color(0xFF21382A);
  static const Color videoSurface = Color(0xFF2B4535);
}

/// Centralized spacing and corner-radius constants for a soft, rounded minimal UI.
abstract final class AppSpacing {
  static const double xs = 6;
  static const double sm = 10;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
}

abstract final class AppRadii {
  static const double md = 18;
  static const double lg = 24;
  static const double xl = 28;
  static const double pill = 999;
}

/// Application Material 3 theme pairing Noto Sans Devanagari and Plus Jakarta Sans.
abstract final class AppTheme {
  static TextStyle displayFont({
    double? fontSize,
    FontWeight? fontWeight,
    Color? color,
    double? letterSpacing,
    double? height,
  }) {
    return GoogleFonts.plusJakartaSans(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      letterSpacing: letterSpacing,
      height: height,
    );
  }

  static ThemeData get light {
    const colorScheme = ColorScheme.light(
      primary: AppColors.primary,
      onPrimary: Colors.white,
      secondary: AppColors.primarySoft,
      onSecondary: Colors.white,
      surface: AppColors.background,
      onSurface: AppColors.textPrimary,
      surfaceContainerLow: AppColors.surfaceFaint,
      surfaceContainerHighest: AppColors.surfaceMuted,
      outline: AppColors.border,
      error: AppColors.danger,
    );

    final baseTextTheme = GoogleFonts.notoSansDevanagariTextTheme(
      ThemeData.light().textTheme,
    ).apply(
      bodyColor: AppColors.textPrimary,
      displayColor: AppColors.textPrimary,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.background,
      textTheme: baseTextTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: baseTextTheme.titleLarge?.copyWith(
          color: AppColors.textPrimary,
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
      ),
      dividerColor: AppColors.border,
      dividerTheme: const DividerThemeData(
        color: AppColors.border,
        thickness: 1.1,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surfaceFaint,
        hintStyle: const TextStyle(color: AppColors.textHint, fontSize: 14),
        labelStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 14),
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: const BorderSide(color: AppColors.border, width: 1.4),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: const BorderSide(color: AppColors.border, width: 1.4),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: const BorderSide(color: AppColors.primary, width: 2.0),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: const BorderSide(color: AppColors.danger, width: 1.5),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: const BorderSide(color: AppColors.danger, width: 2.0),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.textPrimary,
        contentTextStyle: const TextStyle(color: Colors.white, fontSize: 13),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.background,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.xl),
        ),
      ),
    );
  }
}
