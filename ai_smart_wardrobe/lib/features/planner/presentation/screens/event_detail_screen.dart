import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/constants/app_theme.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/widgets/app_bottom_sheet.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../../core/widgets/app_top_bar.dart';
import '../../../../core/widgets/bottom_action_bar.dart';
import '../../../../core/widgets/date_box.dart';
import '../../../../core/widgets/match_score.dart';
import '../../../../core/widgets/option_list.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../outfits/domain/entities/occasion.dart';
import '../../../outfits/domain/entities/outfit_entity.dart';
import '../../../outfits/presentation/widgets/outfit_piece_grid.dart';
import '../../../outfits/presentation/widgets/outfit_summary_card.dart';
import '../../../outfits/presentation/widgets/piece_picker_sheet.dart';
import '../../../wardrobe/domain/entities/clothing_item_entity.dart';
import '../../../weather/presentation/widgets/forecast_pill.dart';
import '../../domain/entities/event_entity.dart';
import '../cubit/event_detail_cubit.dart';

/// 07 · 04 Planner — Event & Recommended Outfit
class EventDetailScreen extends StatelessWidget {
  const EventDetailScreen({super.key});

  Future<void> _replace(BuildContext context, ClothingItemEntity piece) async {
    final cubit = context.read<EventDetailCubit>();
    final choice = await showPiecePickerSheet(
      context: context,
      title: 'Replace ${outfitRole(piece).toLowerCase()}',
      subtitle: 'Ranked by how well each piece fits this event and its forecast.',
      options: cubit.replacementsFor(piece),
      currentScore: cubit.state.outfit!.score,
      actionLabel: (i) => 'Use ${i.name}',
    );
    if (choice != null) cubit.swap(piece, choice);
  }

  Future<void> _add(BuildContext context) async {
    final cubit = context.read<EventDetailCubit>();
    final choice = await showPiecePickerSheet(
      context: context,
      title: 'Add a piece',
      subtitle: 'Pick anything from your wardrobe. I’ll re-check the match.',
      options: cubit.additions(),
      currentScore: cubit.state.outfit!.score,
      actionLabel: (i) => 'Add ${i.name}',
      filters: [
        PieceFilter('Bags', (i) => i.subcategory == 'Bag'),
        PieceFilter(
          'Accessories',
          (i) => i.category == ClothingCategory.accessories && i.subcategory != 'Bag',
        ),
        PieceFilter('Outerwear', (i) => i.category == ClothingCategory.outerwear),
      ],
    );
    if (choice != null) cubit.addPiece(choice);
  }

  Future<void> _options(BuildContext context) async {
    final cubit = context.read<EventDetailCubit>()..loadAlternatives();
    final current = cubit.state.outfit;
    final options = [?current, ...cubit.state.alternatives];
    final choice = await showAppBottomSheet<OutfitEntity>(
      context: context,
      title: '${options.length} options',
      builder: (sheetContext) => ListView.separated(
        shrinkWrap: true,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s20),
        itemCount: options.length,
        separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.s12),
        itemBuilder: (_, i) => OutfitSummaryCard(
          outfit: options[i],
          subtitle: i == 0 ? 'Current pick' : options[i].summary,
          primaryLabel: i == 0 ? 'Keep this' : 'Wear this',
          onPrimary: () => Navigator.of(sheetContext).pop(options[i]),
          secondaryLabel: 'Details',
          onSecondary: () => Navigator.of(sheetContext).pop(options[i]),
        ),
      ),
    );
    if (choice != null) cubit.choose(choice);
  }

  Future<void> _more(BuildContext context, EventEntity event) {
    final cubit = context.read<EventDetailCubit>();
    return showAppBottomSheet<void>(
      context: context,
      title: event.name,
      builder: (sheetContext) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s20),
        child: OptionList(
          items: [
            OptionItem(
              icon: AppIcons.trash,
              title: 'Delete event',
              subtitle: 'Removes it and its planned outfit',
              onTap: () {
                Navigator.of(sheetContext).pop();
                cubit.delete();
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.lightScreenOverlay,
      child: BlocConsumer<EventDetailCubit, EventDetailState>(
        listenWhen: (previous, current) => previous.status != current.status,
        listener: (context, state) {
          if (state.status == EventDetailStatus.planned) {
            context.pushReplacement(
              '${AppRoutes.plannedOutfits}?planned=${state.event!.id}',
            );
          } else if (state.status == EventDetailStatus.deleted ||
              state.status == EventDetailStatus.missing) {
            if (context.canPop()) context.pop();
          }
        },
        builder: (context, state) {
          final cubit = context.read<EventDetailCubit>();
          final event = state.event;
          if (event == null) return const Scaffold();
          final outfit = state.outfit;
          final weather = state.request?.weather;
          return Scaffold(
            body: SafeArea(
              bottom: false,
              child: Column(
                children: [
                  AppTopBar(
                    title: 'Event',
                    action: IconButton(
                      tooltip: 'More',
                      padding: EdgeInsets.zero,
                      onPressed: () => _more(context, event),
                      icon: const AppIcon(AppIcons.more),
                    ),
                  ),
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.s20,
                        AppSpacing.s8,
                        AppSpacing.s20,
                        AppSpacing.s24,
                      ),
                      children: [
                        _EventHeader(event: event),
                        if (weather != null) ...[
                          const SizedBox(height: AppSpacing.s16),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: ForecastPill(
                              icon: weather.condition.icon,
                              title:
                                  '${event.isEvening ? weather.evening : weather.temperature}°',
                              detail: weather.rainy
                                  ? '${weather.condition.label} after 6 PM · '
                                      '${weather.rainChance}%'
                                  : '${weather.condition.label} · '
                                      '${windWords(weather.windKmh)}',
                            ),
                          ),
                        ],
                        const SizedBox(height: AppSpacing.s20),
                        SectionHeader(
                          title: 'Recommended outfit',
                          action: 'More options',
                          onAction: outfit == null ? null : () => _options(context),
                        ),
                        const SizedBox(height: AppSpacing.s12),
                        if (state.status == EventDetailStatus.loading)
                          const Padding(
                            padding: EdgeInsets.all(AppSpacing.s32),
                            child: Center(
                              child: CircularProgressIndicator(
                                color: AppColors.accentDefault,
                              ),
                            ),
                          )
                        else if (outfit == null)
                          Text(
                            state.message ?? 'No outfit yet.',
                            style: AppTextStyles.bodyMedium
                                .copyWith(color: AppColors.textSecondary),
                          )
                        else ...[
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(outfit.title, style: AppTextStyles.titleLarge),
                                    Text(
                                      '${outfit.items.length} pieces · '
                                      '${event.isPlanned ? 'planned' : 'recommended'}'
                                      ' for ${event.occasion.lower}',
                                      style: AppTextStyles.caption
                                          .copyWith(color: AppColors.textSecondary),
                                    ),
                                  ],
                                ),
                              ),
                              MatchScore(value: outfit.score),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.s12),
                          OutfitPieceGrid(
                            items: outfit.items,
                            onSwap: (p) => _replace(context, p),
                            onAdd: () => _add(context),
                            onTapItem: (p) => context.push(AppRoutes.item(p.id)),
                          ),
                          const SizedBox(height: AppSpacing.s16),
                          _WhyThisWorks(text: outfit.explanation),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
            bottomNavigationBar: outfit == null
                ? null
                : BottomActionBar(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: AppButton(
                              label: 'Alternatives',
                              variant: AppButtonVariant.secondary,
                              onPressed: () => _options(context),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.s12),
                          Expanded(
                            child: AppButton(
                              label: 'Select outfit',
                              onPressed: cubit.selectOutfit,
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
}

class _EventHeader extends StatelessWidget {
  const _EventHeader({required this.event});

  final EventEntity event;

  @override
  Widget build(BuildContext context) {
    Widget line(AppIcons icon, String text) => Padding(
          padding: const EdgeInsets.only(top: AppSpacing.s6),
          child: Row(
            children: [
              AppIcon(icon, size: 18, color: AppColors.iconSecondary),
              const SizedBox(width: AppSpacing.s8),
              Expanded(
                child: Text(
                  text,
                  style: AppTextStyles.bodyMedium
                      .copyWith(color: AppColors.textSecondary),
                ),
              ),
            ],
          ),
        );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DateBox(date: event.start),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(event.name, style: AppTextStyles.displayMedium.copyWith(fontSize: 28)),
              line(AppIcons.clock, event.timeLabel),
              if (event.location != null) line(AppIcons.mapPin, event.location!),
              line(
                AppIcons.tag,
                event.dressCode == DressCode.notSure
                    ? event.occasion.label
                    : 'Dress code: ${event.dressCode.label}',
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _WhyThisWorks extends StatelessWidget {
  const _WhyThisWorks({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s16),
      decoration: BoxDecoration(
        color: AppColors.accentSubtle,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const AppIcon(AppIcons.sparkles, size: 18, color: AppColors.accentDefault),
              const SizedBox(width: AppSpacing.s8),
              Text(
                'Why this works',
                style: AppTextStyles.titleSmall.copyWith(color: AppColors.textAccent),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s8),
          Text(text, style: AppTextStyles.bodyMedium),
        ],
      ),
    );
  }
}
