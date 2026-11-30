import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_spacing.dart';
import '../constants/app_text_styles.dart';

/// "Already have an account? Sign in" style row.
class TextLinkRow extends StatelessWidget {
  const TextLinkRow({
    super.key,
    required this.text,
    required this.linkText,
    required this.onTap,
  });

  final String text;
  final String linkText;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AppSpacing.s4,
      children: [
        Text(
          text,
          style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary),
        ),
        Semantics(
          button: true,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.s8),
              child: Text(
                linkText,
                style: AppTextStyles.labelMedium
                    .copyWith(color: AppColors.textAccent),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
