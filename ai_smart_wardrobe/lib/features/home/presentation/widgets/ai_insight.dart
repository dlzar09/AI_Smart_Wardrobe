import 'package:flutter/material.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/widgets/app_icon.dart';

/// AI Insight: sparkles badge followed by the stylist's reasoning.
class AiInsight extends StatelessWidget {
  const AiInsight({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 28,
          height: 28,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: AppColors.accentSubtle,
            shape: BoxShape.circle,
          ),
          child: const AppIcon(
            AppIcons.sparkles,
            size: 16,
            color: AppColors.accentDefault,
          ),
        ),
        const SizedBox(width: AppSpacing.s10),
        Expanded(child: Text(text, style: AppTextStyles.bodyMedium)),
      ],
    );
  }
}
