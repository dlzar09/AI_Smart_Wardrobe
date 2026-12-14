import 'package:flutter/material.dart';

import '../constants/app_assets.dart';
import '../constants/app_colors.dart';
import '../constants/app_spacing.dart';
import '../constants/app_text_styles.dart';
import 'app_icon.dart';

/// Button variants from the design system.
///
/// Primary: the single main action per screen. Accent: AI-powered actions.
/// Secondary / Outline: alternatives. Ghost: tertiary links.
enum AppButtonVariant { primary, accent, secondary, outline, ghost }

/// Large = 56 tall (forms, action bars), medium = 48 (pager, social row),
/// small = 36 (ghost links).
enum AppButtonSize { large, medium, small }

class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.size = AppButtonSize.large,
    this.leadingIcon,
    this.trailingIcon,
    this.fullWidth = true,
    this.isLoading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final AppButtonSize size;
  final AppIcons? leadingIcon;
  final AppIcons? trailingIcon;
  final bool fullWidth;
  final bool isLoading;

  double get _height => switch (size) {
        AppButtonSize.large => 56,
        AppButtonSize.medium => 48,
        AppButtonSize.small => 36,
      };

  double get _horizontalPadding => switch (size) {
        AppButtonSize.large => AppSpacing.s24,
        AppButtonSize.medium => AppSpacing.s20,
        AppButtonSize.small => 14,
      };

  Color get _background => switch (variant) {
        AppButtonVariant.primary => AppColors.actionPrimary,
        AppButtonVariant.accent => AppColors.accentDefault,
        AppButtonVariant.secondary => AppColors.actionSecondary,
        AppButtonVariant.outline || AppButtonVariant.ghost => Colors.transparent,
      };

  Color get _foreground => switch (variant) {
        AppButtonVariant.primary => AppColors.textOnPrimary,
        AppButtonVariant.accent => AppColors.textOnAccent,
        _ => AppColors.textPrimary,
      };

  TextStyle get _labelStyle => size == AppButtonSize.small
      ? AppTextStyles.labelMedium
      : AppTextStyles.labelLarge;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !isLoading;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.full),
      side: variant == AppButtonVariant.outline
          ? const BorderSide(color: AppColors.borderDefault)
          : BorderSide.none,
    );

    final content = isLoading
        ? SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: _foreground,
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (leadingIcon != null) ...[
                AppIcon(leadingIcon!, color: _foreground),
                const SizedBox(width: AppSpacing.s8),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _labelStyle.copyWith(color: _foreground),
                ),
              ),
              if (trailingIcon != null) ...[
                const SizedBox(width: AppSpacing.s8),
                AppIcon(trailingIcon!, color: _foreground),
              ],
            ],
          );

    return Opacity(
      opacity: onPressed == null ? 0.4 : 1,
      child: SizedBox(
        height: _height,
        width: fullWidth ? double.infinity : null,
        child: Material(
          color: _background,
          shape: shape,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: enabled
                ? () {
                    // Never leave a half-open keyboard behind an action.
                    FocusManager.instance.primaryFocus?.unfocus();
                    onPressed!();
                  }
                : null,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: _horizontalPadding),
              child: Center(widthFactor: 1, child: content),
            ),
          ),
        ),
      ),
    );
  }
}
