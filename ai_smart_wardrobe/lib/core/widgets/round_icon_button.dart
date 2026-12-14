import 'package:flutter/material.dart';

import '../constants/app_assets.dart';
import '../constants/app_colors.dart';
import 'app_icon.dart';

/// Icon Button: 40px circle on a muted fill (white when placed on photos).
class RoundIconButton extends StatelessWidget {
  const RoundIconButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.background = AppColors.actionSecondary,
    this.size = 40,
  });

  final AppIcons icon;
  final String label;
  final VoidCallback? onTap;
  final Color background;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: size,
          height: size,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: background, shape: BoxShape.circle),
          child: AppIcon(icon),
        ),
      ),
    );
  }
}
