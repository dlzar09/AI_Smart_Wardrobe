import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Spacing scale (Figma `space/*`).
abstract final class AppSpacing {
  static const double s0 = 0;
  static const double s2 = 2;
  static const double s4 = 4;
  static const double s6 = 6;
  static const double s8 = 8;
  static const double s10 = 10;
  static const double s12 = 12;
  static const double s16 = 16;
  static const double s20 = 20;
  static const double s24 = 24;
  static const double s28 = 28;
  static const double s32 = 32;
  static const double s40 = 40;
}

/// Corner radius scale (Figma `radius/*`).
abstract final class AppRadius {
  static const double xs = 6;
  static const double md = 14;
  static const double lg = 20;
  static const double card = 24;
  static const double xl = 28;
  static const double hero = 36;
  static const double full = 999;
}

/// Effect styles (Figma `Elevation/*`).
abstract final class AppShadows {
  static List<BoxShadow> get medium => [
        BoxShadow(
          color: AppColors.shadow.withValues(alpha: 0.04),
          offset: const Offset(0, 2),
          blurRadius: 6,
        ),
        BoxShadow(
          color: AppColors.shadow.withValues(alpha: 0.07),
          offset: const Offset(0, 8),
          blurRadius: 24,
        ),
      ];
}
