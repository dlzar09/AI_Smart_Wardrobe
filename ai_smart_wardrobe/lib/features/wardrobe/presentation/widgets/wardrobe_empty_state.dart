import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../../core/widgets/option_list.dart';
import 'add_item_sheet.dart';

/// 10 · Wardrobe — Empty State
class WardrobeEmptyState extends StatelessWidget {
  const WardrobeEmptyState({super.key, required this.onExploreSample});

  final VoidCallback onExploreSample;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 48),
        Center(
          child: Container(
            width: 88,
            height: 88,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: AppColors.accentSubtle,
              shape: BoxShape.circle,
            ),
            child: const AppIcon(
              AppIcons.shirt,
              size: 32,
              color: AppColors.accentDefault,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.s20),
        Text(
          'Your wardrobe is waiting',
          textAlign: TextAlign.center,
          style: AppTextStyles.titleLarge,
        ),
        const SizedBox(height: AppSpacing.s8),
        Text(
          'Add a few favourite pieces — even 5 items are enough for your '
          'first AI outfit.',
          textAlign: TextAlign.center,
          style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
        ),
        const SizedBox(height: AppSpacing.s20),
        Center(
          child: AppButton(
            label: 'Add your first item',
            size: AppButtonSize.medium,
            fullWidth: false,
            onPressed: () => showAddItemSheet(context),
          ),
        ),
        const SizedBox(height: 48),
        Text('Quick start', style: AppTextStyles.titleMedium),
        const SizedBox(height: AppSpacing.s12),
        OptionList(
          items: [
            OptionItem(
              icon: AppIcons.scan,
              title: 'Scan 5 everyday basics',
              subtitle: 'Tee, jeans, sneakers, a knit and a coat',
              onTap: () => context.push(AppRoutes.addCamera),
            ),
            OptionItem(
              icon: AppIcons.image,
              title: 'Import from your photos',
              subtitle: 'Pick clothing photos from your library',
              onTap: () => pickFromGallery(context),
            ),
            OptionItem(
              icon: AppIcons.layers,
              title: 'Explore a sample wardrobe',
              subtitle: 'See how outfits work before you upload',
              onTap: onExploreSample,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.s32),
      ],
    );
  }
}
