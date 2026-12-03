import 'package:flutter/material.dart';

import '../constants/app_spacing.dart';
import '../constants/app_text_styles.dart';
import 'app_back_button.dart';

/// Top Bar / Standard: back, centered title, optional trailing action.
class AppTopBar extends StatelessWidget {
  const AppTopBar({super.key, this.title, this.action, this.onBack});

  final String? title;
  final Widget? action;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 56,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s12,
          vertical: AppSpacing.s6,
        ),
        child: Row(
          children: [
            AppBackButton(onPressed: onBack),
            Expanded(
              child: Text(
                title ?? '',
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.titleSmall,
              ),
            ),
            SizedBox(width: 40, child: action),
          ],
        ),
      ),
    );
  }
}
