import 'package:flutter/material.dart';

/// Single source of truth for every color in the app.
///
/// Rules:
/// * Screens/widgets must NEVER hardcode `Color(0xFF…)` or `Colors.green` etc.
///   Pull from here instead so the brand stays consistent and themable.
/// * Brand primary is [primaryColor] (#1A73E8). Semantic state colors
///   (success/warning/error/info) and the order-status palette below are the
///   only sanctioned non-primary colors.
class AppColors {
  AppColors._();

  // ── Brand ──────────────────────────────────────────────────────────────────
  static const Color primaryColor = Color(0xFF1A73E8);
  static const Color primaryDark = Color(0xFF1558B0);
  static const Color primaryLight = Color(0xFF2196F3);

  /// Soft primary tint used for badge/icon backgrounds (primary @ ~12%).
  static const Color primarySurface = Color(0xFFE8F1FE);

  // ── Surfaces & text ────────────────────────────────────────────────────────
  static const Color backgroundColor = Colors.white;

  /// App scaffold background for list/dashboard screens (subtle off-white).
  static const Color scaffoldBackground = Color(0xFFF7F8FC);
  static const Color cardColor = Color.fromARGB(255, 248, 244, 244);
  static const Color surface = Colors.white;
  static const Color border = Color(0xFFE5E7EB);
  static const Color divider = Color(0xFFEEF0F4);

  static const Color textColor = Color(0xFF1F1F1F);
  static const Color subtitleColor = Color(0xFF6B7280);
  static const Color mutedColor = Color(0xFF9CA3AF);

  // ── Semantic state colors ───────────────────────────────────────────────────
  /// Success / paid.
  static const Color successColor = Color(0xFF34D399);
  static const Color successDark = Color(0xFF1D9E75);
  static const Color successSurface = Color(0xFFE8F5E9);

  /// Warning / amount due.
  static const Color warningColor = Color(0xFFE65100);
  static const Color warningSurface = Color(0xFFFFF3E0);

  /// Error / past due / destructive.
  static const Color errorColor = Color(0xFFEF4444);
  static const Color errorSurface = Color(0xFFFDECEC);

  /// Informational.
  static const Color infoColor = Color(0xFF2196F3);
  static const Color infoSurface = Color(0xFFE3F2FD);

  /// Violet accent used in analytics charts/metrics.
  static const Color accentViolet = Color(0xFF8B5CF6);

  // ── Order status palette ────────────────────────────────────────────────────
  // Used by dashboard summary strip, order cards and analytics so a given
  // status reads the same color everywhere.
  static const Color statusPending = Color(0xFF2196F3); // blue
  static const Color statusInProgress = Color(0xFFF59E0B); // amber
  static const Color statusReady = Color(0xFF9C27B0); // purple
  static const Color statusCompleted = Color(0xFF34D399); // green
  static const Color statusPastDue = Color(0xFFEF4444); // red
  static const Color statusToday = Color(0xFF34D399); // emerald

  // ── Invoice / PDF ───────────────────────────────────────────────────────────
  /// Invoice header/accent now follows the brand primary (was teal #0F766E).
  static const Color invoiceColor = primaryColor;

  /// WhatsApp's own brand green — the one sanctioned non-brand color, reserved
  /// strictly for "Share on WhatsApp" affordances so the action is recognizable.
  static const Color whatsappGreen = Color(0xFF25D366);

  // ── Charts (analytics) ──────────────────────────────────────────────────────
  /// Ordered palette for multi-series charts. Index into it for consistency.
  static const List<Color> chartPalette = <Color>[
    primaryColor,
    successColor,
    Color(0xFFF59E0B),
    Color(0xFF8B5CF6),
    Color(0xFFEF4444),
    Color(0xFF2196F3),
    Color(0xFF9CA3AF),
  ];
}
