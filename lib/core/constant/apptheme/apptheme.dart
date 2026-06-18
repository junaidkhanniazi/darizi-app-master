import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:tailor_managment_system/core/assets/colors/color_assets.dart';

class AppTheme {
  // Colors — re-exported from [AppColors] (the single source of truth) so the
  // older `AppTheme.primaryColor` call sites keep working without duplicating
  // the hex values.
  static const Color primaryColor = AppColors.primaryColor;
  static const Color backgroundColor = AppColors.backgroundColor;
  static const Color textColor = AppColors.textColor;
  static const Color subtitleColor = AppColors.subtitleColor;
  static const Color successColor = AppColors.successColor;

  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      AppColors.primaryColor,
      AppColors.primaryLight,
    ],
  );

  /// Urdu font family (bundled TTF). Set by [lightThemeFor] on each build so the
  /// AppTheme.* text-style getters render Nastaliq when the locale is Urdu.
  static const String urduFontFamily = 'NotoNastaliqUrdu';
  static bool _isUrdu = false;
  static bool get isUrdu => _isUrdu;

  // Text Styles (locale-aware: Inter for English, Nastaliq for Urdu)
  static TextStyle get headingStyle => _isUrdu
      ? const TextStyle(
          fontFamily: urduFontFamily,
          fontSize: 24,
          fontWeight: FontWeight.bold,
          color: textColor,
        )
      : GoogleFonts.inter(
          fontSize: 24,
          fontWeight: FontWeight.bold,
          color: textColor,
        );

  static TextStyle get subtitleStyle => _isUrdu
      ? const TextStyle(
          fontFamily: urduFontFamily,
          fontSize: 14,
          color: subtitleColor,
          fontWeight: FontWeight.w400,
        )
      : GoogleFonts.inter(
          fontSize: 14,
          color: subtitleColor,
          fontWeight: FontWeight.w400,
        );

  static TextStyle get buttonTextStyle => _isUrdu
      ? const TextStyle(
          fontFamily: urduFontFamily,
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        )
      : GoogleFonts.inter(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        );

  /// Locale-aware theme. Call this from MaterialApp(`theme:`) with the active
  /// locale so Urdu renders with the Nastaliq font everywhere.
  static ThemeData lightThemeFor(Locale? locale) {
    _isUrdu = locale?.languageCode == 'ur';
    final base = lightTheme;
    if (_isUrdu) {
      return base.copyWith(
        textTheme: base.textTheme
            .apply(fontFamily: urduFontFamily, bodyColor: textColor),
        primaryTextTheme:
            base.primaryTextTheme.apply(fontFamily: urduFontFamily),
      );
    }
    return base;
  }

  // Theme Data
  static ThemeData get lightTheme {
    return ThemeData(
      primaryColor: primaryColor,
      scaffoldBackgroundColor: backgroundColor,
      textTheme: GoogleFonts.interTextTheme(),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: 24,
            vertical: 16,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),  
          borderSide: const BorderSide(color: primaryColor),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Colors.red),
        ),
        contentPadding: const EdgeInsets.all(16),
      ),
    );
  }
}
