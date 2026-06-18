import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:tailor_managment_system/core/assets/colors/color_assets.dart';
import 'package:tailor_managment_system/core/constant/apptheme/apptheme.dart';

/// Centralized text styles so screens stop hand-rolling `TextStyle(fontSize:…)`.
///
/// Every getter is locale-aware: it renders Inter for English and the bundled
/// Nastaliq font for Urdu, mirroring [AppTheme]'s existing text-style getters
/// (it reads the same [AppTheme.isUrdu] flag set by `lightThemeFor`).
class AppTextStyles {
  AppTextStyles._();

  static TextStyle _base({
    required double fontSize,
    FontWeight fontWeight = FontWeight.w400,
    Color color = AppColors.textColor,
    double? height,
  }) {
    if (AppTheme.isUrdu) {
      return TextStyle(
        fontFamily: AppTheme.urduFontFamily,
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
        height: height,
      );
    }
    return GoogleFonts.inter(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: height,
    );
  }

  /// Large screen / section title.
  static TextStyle get title =>
      _base(fontSize: 20, fontWeight: FontWeight.bold);

  /// Card / list-item heading.
  static TextStyle get heading =>
      _base(fontSize: 16, fontWeight: FontWeight.w600);

  /// Standard body text.
  static TextStyle get body => _base(fontSize: 14);

  /// Secondary / muted text.
  static TextStyle get caption =>
      _base(fontSize: 12, color: AppColors.subtitleColor);

  /// Emphasis on a value (amounts, counts).
  static TextStyle get value =>
      _base(fontSize: 18, fontWeight: FontWeight.bold);

  /// Small uppercase-ish label.
  static TextStyle get label =>
      _base(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.subtitleColor);

  /// Convenience to override fields without re-specifying the font.
  static TextStyle custom({
    required double fontSize,
    FontWeight fontWeight = FontWeight.w400,
    Color color = AppColors.textColor,
    double? height,
  }) =>
      _base(
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
        height: height,
      );
}
