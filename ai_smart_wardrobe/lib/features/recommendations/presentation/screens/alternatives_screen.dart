import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/constants/app_theme.dart';
import '../../../../core/widgets/app_bottom_sheet.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_top_bar.dart';
import '../../../../core/widgets/match_score.dart';
import '../../../../core/widgets/screen_intro.dart';
import '../../../outfits/domain/entities/outfit_entity.dart';
import '../../../outfits/presentation/widgets/outfit_summary_card.dart';
import '../../../wardrobe/domain/entities/clothing_item_entity.dart';
import '../cubit/recommendation_cubit.dart';

/// 05 · 05 Recommendation — Alternatives
class AlternativesScreen extends StatelessWidget {
  const AlternativesScreen({super.key});

  /// What sets an alternative apart: its layer, dress or shoes.
  String _subtitle(OutfitEntity o) {
    final key = o.items
            .where((i) => i.category == ClothingCategory.dresses)
            .firstOrNull ??
        o.items.where((i) => i.category == ClothingCategory.outerwear).firstOrNull ??
        o.items.where((i) => i.category == ClothingCategory.shoes).firstOrNull;
    final base = '${o.occasion.label} · ${o.items.length} items';
    return key == null
        ? base
        : '$base · ${(key.subcategory ?? key.category.label).toLowerCase()}';
  }

  Future<void> _compare(
    BuildContext context,
    OutfitEntity current,
    OutfitEntity other,
  ) async {
    final choose = await showAppBottomSheet<bool>(
      context: context,
      title: 'Compare',
      builder: (sheetContext) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _CompareColumn(outfit: current, label: 'Current')),
                const SizedBox(width: AppSpacing.s12),
                Expanded(child: _CompareColumn(outfit: other, label: 'Alternative')),
              ],
            ),
            const SizedBox(height: AppSpacing.s20),
            AppButton(
              label: 'Wear ${other.title}',
              onPressed: () => Navigator.of(sheetContext).pop(true),
            ),
          ],
        ),
      ),
    );
    if ((choose ?? false) && context.mounted) {
      context.read<RecommendationCubit>().choose(other);
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.lightScreenOverlay,
      child: BlocBuilder<RecommendationCubit, RecommendationState>(
        builder: (context, state) {
          final cubit = context.read<RecommendationCubit>();
          final w = state.request?.weather;
          final evening = state.request?.evening ?? false;
          final range = w == null
              ? ''
              : ' and suits ${w.temperature}° → ${evening ? w.evening : w.high}°';
          final count = state.alternatives.length;
          return Scaffold(
            body: SafeArea(
              bottom: false,
              child: Column(
                children: [
                  const AppTopBar(title: 'Alternatives'),
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.s20,
                        AppSpacing.s8,
                        AppSpacing.s20,
                        AppSpacing.s32,
                      ),
                      children: [
                        ScreenIntro(
                          title: count == 0
                              ? 'No other combinations yet'
                              : '$count more ${count == 1 ? 'way' : 'ways'} to '
                                  'wear ${state.occasion.lower}',
                          body: count == 0
                              ? 'Add a few more pieces and I’ll find other looks.'
                              : 'Each one uses only pieces you own$range.',
                        ),
                        const SizedBox(height: AppSpacing.s20),
                        for (final alt in state.alternatives) ...[
                          OutfitSummaryCard(
                            outfit: alt,
                            subtitle: _subtitle(alt),
                            primaryLabel: 'Wear this',
                            onPrimary: () {
                              cubit.choose(alt);
                              context.pop();
                            },
                            secondaryLabel: 'Compare',
                            onSecondary: () =>
                                _compare(context, state.outfit!, alt),
                          ),
                          const SizedBox(height: AppSpacing.s16),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _CompareColumn extends StatelessWidget {
  const _CompareColumn({required this.outfit, required this.label});

  final OutfitEntity outfit;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: AppTextStyles.overline.copyWith(color: AppColors.textSecondary),
        ),
        const SizedBox(height: AppSpacing.s4),
        Text(outfit.title, style: AppTextStyles.titleSmall),
        const SizedBox(height: AppSpacing.s8),
        MatchScore(value: outfit.score),
        const SizedBox(height: AppSpacing.s8),
        for (final line in outfit.breakdown)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.s4),
            child: Text(
              '${line.label} · ${line.value}',
              style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary),
            ),
          ),
        const SizedBox(height: AppSpacing.s4),
        for (final item in outfit.items)
          Text(
            '• ${item.name}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.caption,
          ),
      ],
    );
  }
}
