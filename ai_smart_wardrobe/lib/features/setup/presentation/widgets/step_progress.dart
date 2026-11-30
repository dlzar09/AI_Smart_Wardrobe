import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';

/// Four-segment personalisation progress (Style, Colors, Location, Wardrobe).
class StepProgress extends StatelessWidget {
  const StepProgress({super.key, required this.step, this.totalSteps = 4});

  /// 1-based current step.
  final int step;
  final int totalSteps;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Step $step of $totalSteps',
      child: Row(
        children: [
          for (var i = 1; i <= totalSteps; i++) ...[
            if (i > 1) const SizedBox(width: AppSpacing.s6),
            Expanded(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                height: 4,
                decoration: BoxDecoration(
                  color: i <= step ? AppColors.actionPrimary : AppColors.bgMuted,
                  borderRadius: BorderRadius.circular(AppRadius.full),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
