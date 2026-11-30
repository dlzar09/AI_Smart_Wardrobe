import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/widgets/app_icon.dart';

/// Step 4 collage: knit and sneakers tilted ±6° behind the coat, with an
/// "AI tagged" pill. Laid out on the design's 353×204 frame and centered.
class UploadCollage extends StatelessWidget {
  const UploadCollage({super.key});

  static const double _frameWidth = 353;
  static const double _tilt = 6 * math.pi / 180;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 204,
      width: double.infinity,
      child: Center(
        child: SizedBox(
          width: _frameWidth,
          height: 204,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: 33,
                top: 27.75,
                child: Transform.rotate(
                  angle: -_tilt,
                  child: _Photo(
                    AppAssets.knitCamel,
                    width: 112,
                    height: 142,
                    radius: AppRadius.lg,
                  ),
                ),
              ),
              Positioned(
                left: 208.27,
                top: 29.46,
                child: Transform.rotate(
                  angle: _tilt,
                  child: _Photo(
                    AppAssets.sneakersWhite,
                    width: 112,
                    height: 142,
                    radius: AppRadius.lg,
                  ),
                ),
              ),
              Positioned(
                left: 110.5,
                top: 6,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(AppRadius.card),
                    boxShadow: AppShadows.medium,
                  ),
                  child: const _Photo(
                    AppAssets.coatCamel,
                    width: 132,
                    height: 172,
                    radius: AppRadius.card,
                  ),
                ),
              ),
              Positioned(
                left: 62,
                top: 166,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.s12,
                    vertical: AppSpacing.s8,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.bgSurface,
                    borderRadius: BorderRadius.circular(AppRadius.full),
                    boxShadow: AppShadows.medium,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const AppIcon(
                        AppIcons.sparkles,
                        size: 14,
                        color: AppColors.accentDefault,
                      ),
                      const SizedBox(width: AppSpacing.s6),
                      Text(
                        'Tagged: Outerwear · Camel · Wool',
                        style: AppTextStyles.labelSmall,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Photo extends StatelessWidget {
  const _Photo(
    this.asset, {
    required this.width,
    required this.height,
    required this.radius,
  });

  final String asset;
  final double width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Container(
        width: width,
        height: height,
        color: AppColors.bgImage,
        child: Image.asset(asset, fit: BoxFit.cover),
      ),
    );
  }
}
