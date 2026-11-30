import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../constants/app_assets.dart';
import '../constants/app_colors.dart';

/// The clay app tile with the hanger-and-sparkle glyph.
///
/// Splash uses 88 / radius 26, the welcome header 32 / radius 10.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 88, this.radius = 26});

  final double size;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.accentDefault,
        borderRadius: BorderRadius.circular(radius),
      ),
      child: SvgPicture.asset(
        AppAssets.logoGlyph,
        width: size * 0.62,
        height: size * 0.62,
      ),
    );
  }
}
