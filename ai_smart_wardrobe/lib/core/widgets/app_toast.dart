import 'package:flutter/material.dart';

import '../constants/app_assets.dart';
import '../constants/app_colors.dart';
import '../constants/app_spacing.dart';
import '../constants/app_text_styles.dart';
import 'app_icon.dart';

/// Toast: ink bar with a green check, a message and an optional action
/// ("View", "Undo").
void showAppToast(
  BuildContext context,
  String message, {
  String? actionLabel,
  VoidCallback? onAction,
}) {
  final messenger = ScaffoldMessenger.of(context);
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        backgroundColor: AppColors.bgInverse,
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.s12,
          AppSpacing.s12,
          AppSpacing.s16,
          AppSpacing.s12,
        ),
        content: Row(
          children: [
            Container(
              width: 26,
              height: 26,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: AppColors.statusSuccess,
                shape: BoxShape.circle,
              ),
              child: const AppIcon(
                AppIcons.check,
                size: 14,
                color: AppColors.iconInverse,
              ),
            ),
            const SizedBox(width: AppSpacing.s12),
            Expanded(
              child: Text(
                message,
                style:
                    AppTextStyles.bodySmall.copyWith(color: AppColors.textInverse),
              ),
            ),
            if (actionLabel != null) ...[
              const SizedBox(width: AppSpacing.s12),
              GestureDetector(
                onTap: () {
                  messenger.hideCurrentSnackBar();
                  onAction?.call();
                },
                child: Text(
                  actionLabel,
                  style: AppTextStyles.labelMedium
                      .copyWith(color: AppColors.textInverse),
                ),
              ),
            ],
          ],
        ),
      ),
    );
}
