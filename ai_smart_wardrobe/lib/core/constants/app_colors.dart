import 'package:flutter/material.dart';

/// Color tokens from the Figma design system ("Theme / Light" collection).
///
/// Names mirror the Figma variables (e.g. `color/bg/canvas` -> [bgCanvas]) so
/// a "Theme / Dark" twin can be added later with the same names.
abstract final class AppColors {
  // Backgrounds
  static const Color bgCanvas = Color(0xFFF7F5F2);
  static const Color bgSurface = Color(0xFFFFFFFF);
  static const Color bgSubtle = Color(0xFFF0ECE6);
  static const Color bgMuted = Color(0xFFE8E3DC);
  static const Color bgImage = Color(0xFFF0ECE6);
  static const Color bgInverse = Color(0xFF1C1A18);

  // Text
  static const Color textPrimary = Color(0xFF1C1A18);
  static const Color textSecondary = Color(0xFF6B655F);
  static const Color textTertiary = Color(0xFFA39C94);
  static const Color textAccent = Color(0xFFA3522F);
  static const Color textOnPrimary = Color(0xFFFFFFFF);
  static const Color textOnAccent = Color(0xFFFFFFFF);
  static const Color textInverse = Color(0xFFFFFFFF);

  // Icons
  static const Color iconPrimary = Color(0xFF1C1A18);
  static const Color iconSecondary = Color(0xFF6B655F);
  static const Color iconInverse = Color(0xFFFFFFFF);

  // Borders
  static const Color borderSubtle = Color(0xFFE8E3DC);
  static const Color borderDefault = Color(0xFFDDD7CF);
  static const Color borderStrong = Color(0xFF1C1A18);

  // Actions
  static const Color actionPrimary = Color(0xFF1C1A18);
  static const Color actionSecondary = Color(0xFFF0ECE6);

  // Accent (AI / brand)
  static const Color accentDefault = Color(0xFFC0643F);
  static const Color accentSubtle = Color(0xFFFBF2ED);

  // Status
  static const Color statusSuccess = Color(0xFF5F7552);

  /// Light green behind success badges ("98%", "Background removed"),
  /// matched to the design export (no token pulled yet).
  static const Color statusSuccessSubtle = Color(0xFFE4EBDD);

  /// Not among the tokens read from Figma yet; a warm red that fits the
  /// palette. Replace with `color/status/error` once it is pulled.
  static const Color statusError = Color(0xFFB3402F);

  // Elevation/Medium shadow color (#1C1A17)
  static const Color shadow = Color(0xFF1C1A17);
}
