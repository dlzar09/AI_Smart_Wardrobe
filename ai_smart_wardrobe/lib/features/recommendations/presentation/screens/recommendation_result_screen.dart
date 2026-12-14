import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/constants/app_theme.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../../core/widgets/app_toast.dart';
import '../../../../core/widgets/app_top_bar.dart';
import '../../../../core/widgets/bottom_action_bar.dart';
import '../../../../core/widgets/match_score.dart';
import '../../../outfits/domain/entities/outfit_entity.dart';
import '../../../outfits/presentation/widgets/outfit_piece_grid.dart';
import '../../../outfits/presentation/widgets/score_breakdown_card.dart';
import '../../../wardrobe/domain/entities/clothing_item_entity.dart';
import '../../../weather/domain/entities/weather_entity.dart';
import '../../../weather/presentation/widgets/forecast_pill.dart';
import '../cubit/recommendation_cubit.dart';
import '../../../outfits/presentation/widgets/piece_picker_sheet.dart';

/// 05 · 03 Recommendation — Result (and 04 Replace / 08 Add sheets,
/// 06 Saved toast).
class RecommendationResultScreen extends StatelessWidget {
  const RecommendationResultScreen({super.key});

  Future<void> _replace(BuildContext context, ClothingItemEntity piece) async {
    final cubit = context.read<RecommendationCubit>();
    final outfit = cubit.state.outfit!;
    final role = outfitRole(piece).toLowerCase();
    final choice = await showPiecePickerSheet(
      context: context,
      title: 'Replace $role',
      subtitle: 'Ranked by how well each piece fits this outfit and '
          '${cubit.state.when == StyleWhen.tonight ? 'tonight’s' : 'the'} '
          'weather.',
      options: cubit.replacementsFor(piece),
      currentScore: outfit.score,
      actionLabel: (item) => 'Use ${item.name}',
    );
    if (choice != null) cubit.swap(piece, choice);
  }

  Future<void> _add(BuildContext context) async {
    final cubit = context.read<RecommendationCubit>();
    final outfit = cubit.state.outfit!;
    final choice = await showPiecePickerSheet(
      context: context,
      title: 'Add a piece',
      subtitle: 'Pick anything from your wardrobe. I’ll re-check the match '
          'before adding it.',
      options: cubit.additions(),
      currentScore: outfit.score,
      actionLabel: (item) => 'Add ${item.name}',
      filters: [
        PieceFilter('Bags', (i) => i.subcategory == 'Bag'),
        PieceFilter(
          'Accessories',
          (i) => i.category == ClothingCategory.accessories && i.subcategory != 'Bag',
        ),
        PieceFilter('Outerwear', (i) => i.category == ClothingCategory.outerwear),
        PieceFilter('Shoes', (i) => i.category == ClothingCategory.shoes),
      ],
    );
    if (choice != null) cubit.addPiece(choice);
  }

  void _share(OutfitEntity outfit) {
    final pieces = outfit.items.map((i) => '• ${i.name}').join('\n');
    SharePlus.instance.share(
      ShareParams(
        text: '${outfit.title} — ${outfit.label} (${outfit.score}% match)\n'
            '$pieces\n\n${outfit.explanation}\n\nStyled with Wardrop',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.lightScreenOverlay,
      child: BlocConsumer<RecommendationCubit, RecommendationState>(
        listenWhen: (previous, current) =>
            previous.saved != current.saved ||
            (current.message != null && previous.message != current.message),
        listener: (context, state) {
          if (state.saved) {
            showAppToast(
              context,
              'Outfit saved to Favorites',
              actionLabel: 'View',
              onAction: () => context.go(AppRoutes.favorites),
            );
          } else if (state.message != null) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(state.message!)));
            context.read<RecommendationCubit>().clearMessage();
          }
        },
        builder: (context, state) {
          final cubit = context.read<RecommendationCubit>();
          final outfit = state.outfit;
          if (outfit == null) return const Scaffold();
          final request = state.request;
          final weather = request?.weather ?? state.weather;
          final evening = request?.evening ?? false;
          final busy = state.status == RecommendationStatus.generating;

          return Scaffold(
            body: SafeArea(
              bottom: false,
              child: Column(
                children: [
                  AppTopBar(
                    title: outfit.occasion.label,
                    action: IconButton(
                      tooltip: 'Share',
                      padding: EdgeInsets.zero,
                      onPressed: () => _share(outfit),
                      icon: const AppIcon(AppIcons.share),
                    ),
                  ),
                  Expanded(
                    child: Stack(
                      children: [
                        SingleChildScrollView(
                          padding: const EdgeInsets.fromLTRB(
                            AppSpacing.s20,
                            AppSpacing.s4,
                            AppSpacing.s20,
                            AppSpacing.s24,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              if (weather != null)
                                SingleChildScrollView(
                                  scrollDirection: Axis.horizontal,
                                  child: Row(
                                    children: [
                                      _forecast(weather, evening),
                                      const SizedBox(width: AppSpacing.s8),
                                      TimePill(label: outfit.label),
                                    ],
                                  ),
                                ),
                              const SizedBox(height: AppSpacing.s16),
                              _Header(outfit: outfit, evening: evening),
                              const SizedBox(height: AppSpacing.s16),
                              OutfitPieceGrid(
                                items: outfit.items,
                                onSwap: request == null
                                    ? null
                                    : (piece) => _replace(context, piece),
                                onAdd: request == null ? null : () => _add(context),
                                onTapItem: (piece) =>
                                    context.push(AppRoutes.item(piece.id)),
                              ),
                              const SizedBox(height: AppSpacing.s16),
                              ScoreBreakdownCard(outfit: outfit),
                              const SizedBox(height: AppSpacing.s12),
                              AppButton(
                                label: 'See alternatives',
                                variant: AppButtonVariant.outline,
                                size: AppButtonSize.medium,
                                trailingIcon: AppIcons.arrowRight,
                                onPressed: request == null
                                    ? null
                                    : () {
                                        cubit.loadAlternatives();
                                        context.push(AppRoutes.styleAlternatives);
                                      },
                              ),
                            ],
                          ),
                        ),
                        if (busy)
                          Positioned.fill(
                            child: ColoredBox(
                              color: AppColors.bgCanvas.withValues(alpha: 0.7),
                              child: const Center(
                                child: CircularProgressIndicator(
                                  color: AppColors.accentDefault,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            bottomNavigationBar: BottomActionBar(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: AppButton(
                        label: 'Regenerate',
                        variant: AppButtonVariant.secondary,
                        leadingIcon: AppIcons.refresh,
                        onPressed: request == null || busy ? null : cubit.regenerate,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.s12),
                    Expanded(
                      child: AppButton(
                        label: state.saved ? 'Saved' : 'Save outfit',
                        leadingIcon:
                            state.saved ? AppIcons.heartFilled : AppIcons.heart,
                        onPressed: state.saved ? () {} : cubit.save,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _forecast(WeatherEntity w, bool evening) => ForecastPill(
        icon: evening ? AppIcons.moon : w.condition.icon,
        title: evening
            ? '${w.temperature}° → ${w.evening}°'
            : '${w.temperature}° → ${w.high}°',
        detail: '${evening && w.condition != WeatherCondition.rain ? 'Clear' : w.condition.label} · '
            '${windWords(w.windKmh)}',
      );
}

class _Header extends StatelessWidget {
  const _Header({required this.outfit, required this.evening});

  final OutfitEntity outfit;
  final bool evening;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'YOUR OUTFIT',
                style: AppTextStyles.overline.copyWith(color: AppColors.textAccent),
              ),
              const SizedBox(height: AppSpacing.s6),
              Text(outfit.title, style: AppTextStyles.displayMedium),
              const SizedBox(height: AppSpacing.s4),
              Text(
                '${outfit.items.length} pieces from your wardrobe · built for '
                '${evening ? 'tonight' : 'today'}',
                style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.s12),
        Column(
          children: [
            MatchScore(value: outfit.score, size: 64),
            const SizedBox(height: AppSpacing.s4),
            Text(
              'Match',
              style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary),
            ),
          ],
        ),
      ],
    );
  }
}
