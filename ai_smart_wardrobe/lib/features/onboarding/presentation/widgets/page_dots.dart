import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';

/// Onboarding carousel position: active dot stretches to a 22px pill.
class PageDots extends StatelessWidget {
  const PageDots({super.key, required this.count, required this.activeIndex});

  final int count;
  final int activeIndex;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Page ${activeIndex + 1} of $count',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < count; i++) ...[
            if (i > 0) const SizedBox(width: AppSpacing.s6),
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOut,
              width: i == activeIndex ? 22 : 6,
              height: 6,
              decoration: BoxDecoration(
                color: i == activeIndex
                    ? AppColors.actionPrimary
                    : AppColors.borderDefault,
                borderRadius: BorderRadius.circular(AppRadius.full),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
