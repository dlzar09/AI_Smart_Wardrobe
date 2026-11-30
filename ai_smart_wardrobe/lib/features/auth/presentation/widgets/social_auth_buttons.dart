import 'package:flutter/material.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/widgets/app_button.dart';
import '../../domain/entities/user_entity.dart';

enum SocialButtonsLayout {
  /// Two 48px outline buttons side by side (Sign in / Sign up).
  row,

  /// Two full-width 56px "Continue with …" buttons (Welcome).
  stacked,
}

class SocialAuthButtons extends StatelessWidget {
  const SocialAuthButtons({
    super.key,
    required this.onPressed,
    this.layout = SocialButtonsLayout.row,
    this.loadingProvider,
    this.enabled = true,
  });

  final ValueChanged<AuthProvider> onPressed;
  final SocialButtonsLayout layout;
  final AuthProvider? loadingProvider;
  final bool enabled;

  Widget _button(AuthProvider provider, String label, AppIcons icon) {
    return AppButton(
      label: label,
      variant: AppButtonVariant.outline,
      size: layout == SocialButtonsLayout.row
          ? AppButtonSize.medium
          : AppButtonSize.large,
      leadingIcon: icon,
      isLoading: loadingProvider == provider,
      onPressed: enabled ? () => onPressed(provider) : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final stacked = layout == SocialButtonsLayout.stacked;
    final apple = _button(
      AuthProvider.apple,
      stacked ? 'Continue with Apple' : 'Apple',
      AppIcons.apple,
    );
    final google = _button(
      AuthProvider.google,
      stacked ? 'Continue with Google' : 'Google',
      AppIcons.google,
    );

    if (stacked) {
      return Column(
        children: [apple, const SizedBox(height: AppSpacing.s10), google],
      );
    }
    return Row(
      children: [
        Expanded(child: apple),
        const SizedBox(width: AppSpacing.s10),
        Expanded(child: google),
      ],
    );
  }
}
