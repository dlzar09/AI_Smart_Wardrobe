import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/constants/app_theme.dart';
import '../../../../core/widgets/app_back_button.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_chip.dart';
import '../../../../core/widgets/app_icon.dart';
import '../cubit/wardrobe_cubit.dart';
import '../widgets/add_item_sheet.dart';
import '../widgets/category_tabs.dart';
import '../widgets/clothing_grid.dart';
import '../widgets/wardrobe_empty_state.dart';
import '../widgets/wardrobe_filter_sheet.dart';
import '../widgets/wardrobe_search_bar.dart';
import '../widgets/wear_nudge_banner.dart';

/// 04 · Digital Wardrobe: Overview, Search Results and Empty State.
class WardrobeScreen extends StatelessWidget {
  const WardrobeScreen({super.key});

  Future<void> _openFilters(BuildContext context, WardrobeState state) async {
    final cubit = context.read<WardrobeCubit>();
    final filter = await showWardrobeFilterSheet(
      context: context,
      current: state.filter,
      items: state.items,
    );
    if (filter != null) cubit.applyFilter(filter);
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.lightScreenOverlay,
      child: BlocConsumer<WardrobeCubit, WardrobeState>(
        listenWhen: (previous, current) =>
            current.message != null && previous.message != current.message,
        listener: (context, state) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(state.message!)));
          context.read<WardrobeCubit>().clearMessage();
        },
        builder: (context, state) {
          final cubit = context.read<WardrobeCubit>();
          if (state.status == WardrobeStatus.loading) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.accentDefault),
            );
          }
          return PopScope(
            canPop: !state.searchOpen,
            onPopInvokedWithResult: (didPop, _) {
              if (!didPop) cubit.closeSearch();
            },
            child: SafeArea(
              bottom: false,
              child: Stack(
                children: [
                  CustomScrollView(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    slivers: state.isEmpty
                        ? _emptySlivers(context, cubit)
                        : state.searchOpen
                            ? _searchSlivers(context, state, cubit)
                            : _overviewSlivers(context, state, cubit),
                  ),
                  if (!state.isEmpty && !state.searchOpen)
                    Positioned(
                      right: AppSpacing.s20,
                      bottom: AppSpacing.s16,
                      child: AppButton(
                        label: 'Add item',
                        variant: AppButtonVariant.accent,
                        size: AppButtonSize.medium,
                        leadingIcon: AppIcons.plus,
                        fullWidth: false,
                        onPressed: () => showAddItemSheet(context),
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

  Widget _header({required String overline, Widget? trailing}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.s20,
        AppSpacing.s8,
        AppSpacing.s20,
        0,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  overline,
                  style: AppTextStyles.overline
                      .copyWith(color: AppColors.textSecondary),
                ),
                const SizedBox(height: AppSpacing.s4),
                Text('Wardrobe', style: AppTextStyles.displayLarge),
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }

  List<Widget> _emptySlivers(BuildContext context, WardrobeCubit cubit) => [
        SliverToBoxAdapter(child: _header(overline: 'NO ITEMS YET')),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s20),
          sliver: SliverToBoxAdapter(
            child: WardrobeEmptyState(
              onExploreSample: cubit.loadSampleWardrobe,
            ),
          ),
        ),
      ];

  List<Widget> _overviewSlivers(
    BuildContext context,
    WardrobeState state,
    WardrobeCubit cubit,
  ) {
    final count = state.items.length;
    final categories = state.categoriesInUse.length;
    final forgotten = state.forgotten.length;
    return [
      SliverToBoxAdapter(
        child: _header(
          overline: '$count ${count == 1 ? 'ITEM' : 'ITEMS'} · $categories '
              '${categories == 1 ? 'CATEGORY' : 'CATEGORIES'}',
          trailing: Semantics(
            button: true,
            label: 'Search',
            child: GestureDetector(
              onTap: cubit.openSearch,
              child: Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: AppColors.actionSecondary,
                  shape: BoxShape.circle,
                ),
                child: const AppIcon(AppIcons.search),
              ),
            ),
          ),
        ),
      ),
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.s20,
            AppSpacing.s20,
            AppSpacing.s20,
            AppSpacing.s12,
          ),
          child: WardrobeSearchBar(
            hint: 'Search $count pieces',
            query: '',
            onChanged: (_) {},
            onTap: cubit.openSearch,
            onMic: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Voice search arrives later.')),
            ),
            onFilters: () => _openFilters(context, state),
            activeFilters: state.filter.activeCount,
          ),
        ),
      ),
      SliverToBoxAdapter(
        child: CategoryTabs(
          categories: state.categoriesInUse,
          selected: state.filter.category,
          countFor: state.countFor,
          onSelected: cubit.selectCategory,
        ),
      ),
      if (forgotten > 0 && state.filter.category == null)
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.s20,
            AppSpacing.s16,
            AppSpacing.s20,
            0,
          ),
          sliver: SliverToBoxAdapter(
            child: WearNudgeBanner(
              count: forgotten,
              onTap: cubit.showForgotten,
            ),
          ),
        ),
      const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.s16)),
      ClothingGrid(items: state.visibleItems, onFavorite: cubit.toggleFavorite),
      // Room for the floating "Add item" button.
      const SliverToBoxAdapter(child: SizedBox(height: 96)),
    ];
  }

  List<Widget> _searchSlivers(
    BuildContext context,
    WardrobeState state,
    WardrobeCubit cubit,
  ) {
    final filter = state.filter;
    final results = state.visibleItems;
    final query = filter.query.trim();
    final chips = <Widget>[
      for (final c in filter.categories)
        AppChip(
          label: c.label,
          size: AppChipSize.medium,
          selected: true,
          removable: true,
          onTap: () => cubit.applyFilter(
            filter.copyWith(categories: {...filter.categories}..remove(c)),
          ),
        ),
      for (final color in filter.colors)
        AppChip(
          label: 'Color: $color',
          size: AppChipSize.medium,
          selected: true,
          removable: true,
          onTap: () => cubit.applyFilter(
            filter.copyWith(colors: {...filter.colors}..remove(color)),
          ),
        ),
      if (filter.seasons.isNotEmpty)
        AppChip(
          label: filter.seasons.map((s) => s.label).join(' & '),
          size: AppChipSize.medium,
          selected: true,
          removable: true,
          onTap: () => cubit.applyFilter(filter.copyWith(seasons: {})),
        ),
    ];

    return [
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.s8,
            AppSpacing.s8,
            AppSpacing.s20,
            0,
          ),
          child: Row(
            children: [
              AppBackButton(onPressed: cubit.closeSearch),
              const SizedBox(width: AppSpacing.s8),
              Expanded(
                child: WardrobeSearchBar(
                  hint: 'Search ${state.items.length} pieces',
                  query: filter.query,
                  autofocus: query.isEmpty && filter.activeCount == 0,
                  onChanged: cubit.search,
                  onFilters: () => _openFilters(context, state),
                  activeFilters: filter.activeCount,
                ),
              ),
            ],
          ),
        ),
      ),
      if (chips.isNotEmpty)
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.s20,
            AppSpacing.s16,
            AppSpacing.s20,
            0,
          ),
          sliver: SliverToBoxAdapter(
            child: Wrap(
              spacing: AppSpacing.s8,
              runSpacing: AppSpacing.s8,
              children: chips,
            ),
          ),
        ),
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.s20,
          AppSpacing.s20,
          AppSpacing.s20,
          AppSpacing.s16,
        ),
        sliver: SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                query.isEmpty
                    ? '${results.length} ${results.length == 1 ? 'result' : 'results'}'
                    : '${results.length} ${results.length == 1 ? 'result' : 'results'}'
                        ' for “$query”',
                style: AppTextStyles.titleMedium,
              ),
              const SizedBox(height: AppSpacing.s2),
              Text(
                'Sorted by ${filter.sort.label.toLowerCase()}',
                style: AppTextStyles.bodySmall
                    .copyWith(color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
      ),
      if (results.isEmpty)
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.s40),
            child: Text(
              'Nothing matches yet. Try another word or clear a filter.',
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMedium
                  .copyWith(color: AppColors.textSecondary),
            ),
          ),
        )
      else
        ClothingGrid(items: results, onFavorite: cubit.toggleFavorite),
      const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.s32)),
    ];
  }
}
