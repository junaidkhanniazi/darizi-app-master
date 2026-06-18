import 'package:flutter/material.dart';

/// Centralized layout constants for the Owner/Shop-side redesign.
///
/// This file deliberately contains NO brand colors — only spacing, corner
/// radii and the single shared card shadow (a black opacity, not a palette
/// color). Keeping these in one place replaces the magic numbers that were
/// scattered across screens so the UI feels consistent.
class AppDimens {
  AppDimens._();

  // Spacing scale
  static const double gap4 = 4;
  static const double gap6 = 6;
  static const double gap8 = 8;
  static const double gap10 = 10;
  static const double gap12 = 12;
  static const double gap16 = 16;
  static const double gap20 = 20;
  static const double gap24 = 24;
  static const double gap32 = 32;
  static const double gap40 = 40;

  /// Default horizontal/vertical padding for screen bodies.
  static const double screenPadding = 16;

  // Corner radii
  static const double radiusSmall = 6;
  static const double radiusInput = 8;
  static const double radiusCard = 12;
  static const double radiusSheet = 16;
  static const double radiusPill = 30;

  // Standardized icon sizes (used app-wide; see Phase 8 icon migration).
  static const double iconSm = 18;
  static const double iconMd = 22;
  static const double iconLg = 28;

  /// The single, soft elevation used by every card/surface in the app.
  /// Uses a black opacity only — introduces no new brand color.
  static final List<BoxShadow> cardShadow = [
    BoxShadow(
      color: Colors.black.withOpacity(0.05),
      blurRadius: 10,
      offset: const Offset(0, 4),
    ),
  ];
}
