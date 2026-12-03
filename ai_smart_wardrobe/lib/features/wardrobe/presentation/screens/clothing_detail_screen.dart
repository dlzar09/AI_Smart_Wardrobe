import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/constants/app_theme.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/widgets/app_bottom_sheet.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../../core/widgets/item_image.dart';
import '../../../../core/widgets/option_list.dart';
import '../../../../core/widgets/section_header.dart';
import '../../domain/entities/clothing_item_entity.dart';
import '../cubit/clothing_detail_cubit.dart';
import '../widgets/clothing_item_card.dart';

/// 09 · Wardrobe — Clothing Detail
class ClothingDetailScreen extends StatelessWidget {
  const ClothingDetailScreen({super.key});

  Future<void> _openMore(BuildContext context, ClothingItemEntity item) {
    final cubit = context.read<ClothingDetailCubit>();
    return showAppBottomSheet<void>(
      context: context,
      title: item.name,
      builder: (sheetContext) {
        void close() => Navigator.of(sheetContext).pop();
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s20),
          child: OptionList(
            items: [
              OptionItem(
                icon: AppIcons.check,
                title: 'Mark as worn today',
                subtitle: 'Worn ${item.timesWorn}× so far',
                onTap: () {
                  close();
                  cubit.markWornToday();
                },
              ),
              OptionItem(
                icon: AppIcons.pencil,
                title: 'Edit details',
                subtitle: 'Name, category, color, seasons',
                onTap: () {
                  close();
                  context.push(AppRoutes.editItem(item.id));
                },
              ),
              OptionItem(
                icon: AppIcons.trash,
                title: 'Delete from wardrobe',
                subtitle: 'Removes the piece and its photo',
                onTap: () {
                  close();
                  _confirmDelete(context, item);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _confirmDelete(BuildContext context, ClothingItemEntity item) async {
    final cubit = context.read<ClothingDetailCubit>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => Dialog(
        backgroundColor: AppColors.bgSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Delete this piece?', style: AppTextStyles.titleMedium),
              const SizedBox(height: AppSpacing.s8),
              Text(
                '“${item.name}” will be removed from your wardrobe and future '
                'outfits. This can’t be undone.',
                style: AppTextStyles.bodyMedium
                    .copyWith(color: AppColors.textSecondary),
              ),
              const SizedBox(height: AppSpacing.s20),
              Row(
                children: [
                  Expanded(
                    child: AppButton(
                      label: 'Cancel',
                      variant: AppButtonVariant.secondary,
                      size: AppButtonSize.medium,
                      onPressed: () => Navigator.of(dialogContext).pop(false),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.s10),
                  Expanded(
                    child: AppButton(
                      label: 'Delete',
                      size: AppButtonSize.medium,
                      onPressed: () => Navigator.of(dialogContext).pop(true),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    if (confirmed ?? false) await cubit.delete();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ClothingDetailCubit, ClothingDetailState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: (context, state) {
        if (state.status == ClothingDetailStatus.deleted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Removed from your wardrobe.')),
          );
          context.canPop() ? context.pop() : context.go(AppRoutes.wardrobe);
        }
      },
      builder: (context, state) {
        final item = state.item;
        if (item == null) {
          return Scaffold(
            body: Center(
              child: state.status == ClothingDetailStatus.loading
                  ? const CircularProgressIndicator(
                      color: AppColors.accentDefault,
                    )
                  : Text(
                      'This piece is no longer in your wardrobe.',
                      style: AppTextStyles.bodyMedium,
                    ),
            ),
          );
        }
        return _DetailBody(
          item: item,
          pairings: state.pairings,
          onMore: () => _openMore(context, item),
        );
      },
    );
  }
}

class _DetailBody extends StatelessWidget {
  const _DetailBody({
    required this.item,
    required this.pairings,
    required this.onMore,
  });

  final ClothingItemEntity item;
  final List<ClothingItemEntity> pairings;
  final VoidCallback onMore;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ClothingDetailCubit>();
    final size = MediaQuery.sizeOf(context);
    final topInset = MediaQuery.paddingOf(context).top;
    final heroHeight = math.min(442.0, size.height * 0.52);

    final occasionText = item.occasions.join(' · ');
    final tags = [
      ?item.fabric,
      if (item.seasons.isNotEmpty) item.seasons.map((s) => s.label).join(' · '),
    ];

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.lightScreenOverlay,
      child: Scaffold(
        body: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Stack(
                children: [
                  SizedBox(
                    height: heroHeight + AppRadius.xl,
                    width: double.infinity,
                    child: ItemImage(item.imagePath),
                  ),
                  Positioned(
                    top: topInset + AppSpacing.s6,
                    left: AppSpacing.s16,
                    child: _RoundButton(
                      icon: AppIcons.chevronLeft,
                      label: 'Back',
                      onTap: () => context.canPop()
                          ? context.pop()
                          : context.go(AppRoutes.wardrobe),
                    ),
                  ),
                  Positioned(
                    top: topInset + AppSpacing.s6,
                    right: AppSpacing.s16,
                    child: Row(
                      children: [
                        FavoriteButton(
                          isFavorite: item.isFavorite,
                          onTap: cubit.toggleFavorite,
                        ),
                        const SizedBox(width: AppSpacing.s8),
                        _RoundButton(
                          icon: AppIcons.more,
                          label: 'More',
                          onTap: onMore,
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: Container(
                      height: AppRadius.xl,
                      decoration: const BoxDecoration(
                        color: AppColors.bgCanvas,
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(AppRadius.xl),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.s20,
                0,
                AppSpacing.s20,
                AppSpacing.s24,
              ),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${item.subcategory ?? item.category.label} · Added '
                              '${DateFormat('d MMMM').format(item.addedAt)}'
                          .toUpperCase(),
                      style: AppTextStyles.overline
                          .copyWith(color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: AppSpacing.s10),
                    Text(item.name, style: AppTextStyles.displayMedium),
                    const SizedBox(height: AppSpacing.s12),
                    Wrap(
                      spacing: AppSpacing.s8,
                      runSpacing: AppSpacing.s8,
                      children: [
                        for (final tag in tags) _Tag(text: tag),
                        if (occasionText.isNotEmpty)
                          _Tag(text: occasionText, accent: true),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.s20),
                    _Stats(item: item),
                    if (pairings.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.s24),
                      const SectionHeader(title: 'Pairs well with'),
                      const SizedBox(height: AppSpacing.s12),
                      SizedBox(
                        height: 140,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: math.min(pairings.length, 8),
                          separatorBuilder: (_, _) =>
                              const SizedBox(width: AppSpacing.s10),
                          itemBuilder: (context, index) {
                            final pair = pairings[index];
                            return GestureDetector(
                              onTap: () =>
                                  context.push(AppRoutes.item(pair.id)),
                              child: SizedBox(
                                width: 110,
                                child: ItemImage(
                                  pair.imagePath,
                                  borderRadius:
                                      BorderRadius.circular(AppRadius.md),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
        bottomNavigationBar: DecoratedBox(
          decoration: const BoxDecoration(
            color: AppColors.bgCanvas,
            border: Border(top: BorderSide(color: AppColors.borderSubtle)),
          ),
          child: SafeArea(
            top: false,
            minimum: const EdgeInsets.only(bottom: AppSpacing.s12),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.s20,
                AppSpacing.s12,
                AppSpacing.s20,
                AppSpacing.s4,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: AppButton(
                      label: 'Style this piece',
                      variant: AppButtonVariant.accent,
                      leadingIcon: AppIcons.sparkles,
                      onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Outfits built around one piece arrive with AI '
                            'recommendations.',
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.s12),
                  Semantics(
                    button: true,
                    label: 'Edit',
                    child: GestureDetector(
                      onTap: () => context.push(AppRoutes.editItem(item.id)),
                      child: Container(
                        width: 56,
                        height: 56,
                        alignment: Alignment.center,
                        decoration: const BoxDecoration(
                          color: AppColors.actionSecondary,
                          shape: BoxShape.circle,
                        ),
                        child: const AppIcon(AppIcons.pencil, size: 22),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Stats extends StatelessWidget {
  const _Stats({required this.item});

  final ClothingItemEntity item;

  @override
  Widget build(BuildContext context) {
    final cost = item.costPerWear;
    final stats = [
      ('${item.timesWorn}×', 'Worn'),
      (
        item.lastWorn == null ? '—' : DateFormat('d MMM').format(item.lastWorn!),
        'Last worn',
      ),
      (
        cost == null ? '—' : NumberFormat.simpleCurrency(name: 'EUR').format(cost),
        'Cost per wear',
      ),
    ];
    return Row(
      children: [
        for (var i = 0; i < stats.length; i++) ...[
          if (i > 0) const SizedBox(width: AppSpacing.s12),
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.bgSurface,
                borderRadius: BorderRadius.circular(AppRadius.lg),
                border: Border.all(color: AppColors.borderSubtle),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      stats[i].$1,
                      style: AppTextStyles.titleLarge
                          .copyWith(fontWeight: FontWeight.w500),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s2),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      stats[i].$2,
                      maxLines: 1,
                      style: AppTextStyles.bodySmall
                          .copyWith(color: AppColors.textSecondary),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({required this.text, this.accent = false});

  final String text;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: accent ? AppColors.accentSubtle : AppColors.bgSubtle,
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (accent) ...[
            const AppIcon(
              AppIcons.sparkles,
              size: 14,
              color: AppColors.accentDefault,
            ),
            const SizedBox(width: AppSpacing.s4),
          ],
          Text(
            text,
            style: AppTextStyles.labelMedium.copyWith(
              fontWeight: FontWeight.w400,
              color: accent ? AppColors.textAccent : AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final AppIcons icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 40,
          height: 40,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: AppColors.bgSurface,
            shape: BoxShape.circle,
          ),
          child: AppIcon(icon),
        ),
      ),
    );
  }
}
