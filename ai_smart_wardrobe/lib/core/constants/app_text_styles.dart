import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// Typography tokens from the Figma design system.
///
/// Display styles use Instrument Serif, everything else DM Sans.
/// `height` is Figma line-height divided by font size.
abstract final class AppTextStyles {
  static TextStyle _serif(double size, double lineHeight, double tracking) =>
      GoogleFonts.instrumentSerif(
        fontSize: size,
        height: lineHeight / size,
        letterSpacing: tracking,
        fontWeight: FontWeight.w400,
        color: AppColors.textPrimary,
      );

  static TextStyle _sans(
    double size,
    double lineHeight,
    double tracking,
    FontWeight weight,
  ) =>
      GoogleFonts.dmSans(
        fontSize: size,
        height: lineHeight / size,
        letterSpacing: tracking,
        fontWeight: weight,
        color: AppColors.textPrimary,
      );

  // Brand wordmark ("Wardrop")
  static TextStyle get wordmarkLarge => _serif(56, 56, -1.12);
  static TextStyle get wordmarkSmall => _serif(32, 32, -0.64);

  // Display
  static TextStyle get displayLarge => _serif(44, 48, -1);
  static TextStyle get displayMedium => _serif(34, 40, -0.5);

  // Title
  static TextStyle get titleLarge => _sans(22, 28, -0.4, FontWeight.w600);
  static TextStyle get titleMedium => _sans(18, 24, -0.3, FontWeight.w600);
  static TextStyle get titleSmall => _sans(16, 22, -0.2, FontWeight.w600);

  // Body
  static TextStyle get bodyLarge => _sans(17, 26, -0.2, FontWeight.w400);
  static TextStyle get bodyMedium => _sans(15, 22, -0.1, FontWeight.w400);
  static TextStyle get bodySmall => _sans(13, 18, 0, FontWeight.w400);

  // Label
  static TextStyle get labelLarge => _sans(16, 20, -0.1, FontWeight.w600);
  static TextStyle get labelMedium => _sans(14, 18, 0, FontWeight.w500);
  static TextStyle get labelSmall => _sans(12, 16, 0.1, FontWeight.w500);

  // Misc
  static TextStyle get caption => _sans(12, 16, 0.1, FontWeight.w400);
  static TextStyle get overline => _sans(11, 14, 1.2, FontWeight.w600);
}
