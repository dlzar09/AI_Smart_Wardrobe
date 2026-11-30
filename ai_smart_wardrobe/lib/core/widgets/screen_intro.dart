import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_spacing.dart';
import '../constants/app_text_styles.dart';

/// The recurring "Intro" block: optional overline, serif title, body copy.
class ScreenIntro extends StatelessWidget {
  const ScreenIntro({
    super.key,
    this.overline,
    required this.title,
    this.body,
  });

  final String? overline;
  final String title;
  final String? body;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (overline != null) ...[
          Text(
            overline!.toUpperCase(),
            style: AppTextStyles.overline.copyWith(color: AppColors.textAccent),
          ),
          const SizedBox(height: AppSpacing.s10),
        ],
        Text(title, style: AppTextStyles.displayMedium),
        if (body != null) ...[
          const SizedBox(height: AppSpacing.s10),
          Text(
            body!,
            style:
                AppTextStyles.bodyLarge.copyWith(color: AppColors.textSecondary),
          ),
        ],
      ],
    );
  }
}
