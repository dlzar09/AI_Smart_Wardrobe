import 'package:flutter/material.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/widgets/app_icon.dart';
import 'todays_outfit_card.dart';

/// "Finding another look…": skeleton board plus the checks the stylist runs.
class RestylingCard extends StatelessWidget {
  const RestylingCard({super.key, required this.step, required this.rainChance});

  /// Completed checks, 0–2.
  final int step;
  final int rainChance;

  @override
  Widget build(BuildContext context) {
    return OutfitCardFrame(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 4, 4, 0),
          child: Row(
            children: [
              const _SpinningSparkle(),
              const SizedBox(width: AppSpacing.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'RESTYLING YOUR ${_partOfDay(DateTime.now())}',
                      style: AppTextStyles.overline
                          .copyWith(color: AppColors.textAccent),
                    ),
                    const SizedBox(height: AppSpacing.s2),
                    Text('Finding another look…',
                        style: AppTextStyles.titleLarge),
                  ],
                ),
              ),
            ],
          ),
        ),
        for (var row = 0; row < 2; row++)
          SizedBox(
            height: 132,
            child: Row(
              children: [
                for (var c = 0; c < 3; c++) ...[
                  if (c > 0) const SizedBox(width: AppSpacing.s8),
                  Expanded(
                    child: _Skeleton(
                      radius: 16,
                      // Alternate tones like the design's shimmer frame.
                      darker: (row + c).isEven,
                    ),
                  ),
                ],
              ],
            ),
          ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FractionallySizedBox(
                widthFactor: 0.92,
                child: _Skeleton(height: 12, radius: 6, darker: true),
              ),
              SizedBox(height: AppSpacing.s8),
              FractionallySizedBox(
                widthFactor: 0.8,
                child: _Skeleton(height: 12, radius: 6),
              ),
              SizedBox(height: AppSpacing.s8),
              FractionallySizedBox(
                widthFactor: 0.55,
                child: _Skeleton(height: 12, radius: 6, darker: true),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 4, 4, 4),
          child: Column(
            children: [
              _CheckRow(
                label: 'Skipping pieces worn this week',
                done: step >= 1,
              ),
              const SizedBox(height: AppSpacing.s10),
              _CheckRow(
                label: 'Checking a $rainChance% chance of drizzle',
                done: step >= 2,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

String _partOfDay(DateTime now) => now.hour < 12
    ? 'MORNING'
    : now.hour < 18
        ? 'AFTERNOON'
        : 'EVENING';

class _CheckRow extends StatelessWidget {
  const _CheckRow({required this.label, required this.done});

  final String label;
  final bool done;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox.square(
          dimension: 24,
          child: done
              ? Container(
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
                )
              : const CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.accentDefault,
                  backgroundColor: AppColors.bgMuted,
                ),
        ),
        const SizedBox(width: AppSpacing.s10),
        Expanded(child: Text(label, style: AppTextStyles.bodyMedium)),
      ],
    );
  }
}

class _Skeleton extends StatelessWidget {
  const _Skeleton({this.height, this.radius = 8, this.darker = false});

  final double? height;
  final double radius;
  final bool darker;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: darker ? AppColors.bgMuted : AppColors.bgSubtle,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}

/// AI Loader: sparkles inside a slowly turning clay ring.
class _SpinningSparkle extends StatelessWidget {
  const _SpinningSparkle();

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: 40,
      child: Stack(
        alignment: Alignment.center,
        children: [
          const SizedBox.expand(
            child: CircularProgressIndicator(
              strokeWidth: 1.5,
              color: AppColors.accentDefault,
              backgroundColor: AppColors.accentSubtle,
            ),
          ),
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
        ],
      ),
    );
  }
}
