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
import '../../../../core/widgets/app_back_button.dart';
import '../../../../core/widgets/app_bottom_sheet.dart';
import '../../../../core/widgets/app_chip.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../../core/widgets/app_top_bar.dart';
import '../../../../core/widgets/item_image.dart';
import '../../../../core/widgets/option_list.dart';
import '../../../../core/widgets/round_icon_button.dart';
import '../../../../core/widgets/segmented_control.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../outfits/domain/entities/outfit_entity.dart';
import '../../domain/entities/saved_outfit_entity.dart';
import '../cubit/favorites_cubit.dart';

/// 08 · 01 Favorites (Saved / History / Worn). As "Outfit history" it opens
/// full-screen with a back arrow.
class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key, this.standalone = false});

  /// True for the "Outfit history" route (top bar instead of large title).
  final bool standalone;

  Future<void> _actions(BuildContext context, SavedOutfitEntity saved) {
    final cubit = context.read<FavoritesCubit>();
    final o = saved.outfit;
    return showAppBottomSheet<void>(
      context: context,
      title: o.title,
      builder: (sheetContext) {
        void close() => Navigator.of(sheetContext).pop();
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s20),
          child: OptionList(
            items: [
              OptionItem(
                icon: AppIcons.eye,
                title: 'View outfit',
                subtitle: '${o.items.length} pieces · ${o.score}% match',
                onTap: () {
                  close();
                  context.push(AppRoutes.styleResult, extra: o);
                },
              ),
              OptionItem(
                icon: AppIcons.check,
                title: 'Wear today',
                subtitle: 'Logs it in your history',
                onTap: () {
                  close();
                  cubit.wearToday(o);
                },
              ),
              OptionItem(
                icon: AppIcons.heart,
                title: 'Remove from favorites',
                subtitle: 'The pieces stay in your wardrobe',
                onTap: () {
                  close();
                  cubit.remove(o);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.lightScreenOverlay,
      child: BlocConsumer<FavoritesCubit, FavoritesState>(
        listenWhen: (previous, current) =>
            current.message != null && previous.message != current.message,
        listener: (context, state) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(state.message!)));
          context.read<FavoritesCubit>().clearMessage();
        },
        builder: (context, state) {
          final cubit = context.read<FavoritesCubit>();
          final body = <Widget>[
            if (!standalone) ...[
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (context.canPop()) ...[
                    const AppBackButton(),
                    const SizedBox(width: AppSpacing.s8),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${state.saved.length} SAVED '
                          '${state.saved.length == 1 ? 'LOOK' : 'LOOKS'}',
                          style: AppTextStyles.overline
                              .copyWith(color: AppColors.textSecondary),
                        ),
                        const SizedBox(height: AppSpacing.s4),
                        Text('Favorites', style: AppTextStyles.displayLarge),
                      ],
                    ),
                  ),
                  RoundIconButton(
                    icon: state.searching ? AppIcons.close : AppIcons.search,
                    label: 'Search',
                    onTap: cubit.toggleSearch,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.s16),
            ],
            SegmentedControl<LibraryTab>(
              segments: const [
                (LibraryTab.saved, 'Saved'),
                (LibraryTab.history, 'History'),
                (LibraryTab.worn, 'Worn'),
              ],
              selected: state.tab,
              onChanged: cubit.setTab,
            ),
            const SizedBox(height: AppSpacing.s16),
            ...switch (state.tab) {
              LibraryTab.saved => _saved(context, state, cubit),
              LibraryTab.history => _history(context, state),
              LibraryTab.worn => _worn(context, state),
            },
          ];
          final list = ListView(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.s20,
              standalone ? AppSpacing.s4 : AppSpacing.s8,
              AppSpacing.s20,
              AppSpacing.s32,
            ),
            children: body,
          );
          if (!standalone) return SafeArea(bottom: false, child: list);
          return Scaffold(
            body: SafeArea(
              child: Column(
                children: [
                  const AppTopBar(title: 'Outfit history'),
                  Expanded(child: list),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  List<Widget> _saved(
    BuildContext context,
    FavoritesState state,
    FavoritesCubit cubit,
  ) {
    final items = state.visibleSaved;
    return [
      if (state.searching) ...[
        Container(
          height: 44,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16),
          decoration: BoxDecoration(
            color: AppColors.actionSecondary,
            borderRadius: BorderRadius.circular(AppRadius.full),
          ),
          child: Row(
            children: [
              const AppIcon(AppIcons.search, color: AppColors.iconSecondary),
              const SizedBox(width: AppSpacing.s10),
              Expanded(
                child: TextField(
                  autofocus: true,
                  onChanged: cubit.search,
                  style: AppTextStyles.bodyMedium,
                  decoration: InputDecoration.collapsed(
                    hintText: 'Search saved looks',
                    hintStyle: AppTextStyles.bodyMedium
                        .copyWith(color: AppColors.textTertiary),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.s12),
      ],
      if (state.saved.isNotEmpty) ...[
        SizedBox(
          height: 32,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: state.filters.length,
            separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.s8),
            itemBuilder: (_, i) => AppChip(
              label: state.filters[i].label,
              size: AppChipSize.medium,
              selected: state.filter == state.filters[i],
              onTap: () => cubit.setFilter(state.filters[i]),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.s16),
      ],
      if (items.isEmpty)
        _Empty(
          text: state.saved.isEmpty
              ? 'Save an outfit from Home, the Stylist or Style an occasion and '
                  'it lands here.'
              : 'Nothing saved matches.',
        )
      else
        LayoutBuilder(
          builder: (context, c) {
            final w = (c.maxWidth - AppSpacing.s12) / 2;
            return Wrap(
              spacing: AppSpacing.s12,
              runSpacing: AppSpacing.s20,
              children: [
                for (final s in items)
                  SizedBox(
                    width: w,
                    child: _SavedCard(
                      saved: s,
                      onTap: () => _actions(context, s),
                      onUnsave: () => cubit.remove(s.outfit),
                    ),
                  ),
              ],
            );
          },
        ),
    ];
  }

  List<Widget> _history(BuildContext context, FavoritesState state) {
    final stats = state.monthStats;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final weekStart = today.subtract(Duration(days: today.weekday - 1));
    final groups = <String, List<HistoryEntryEntity>>{};
    for (final h in state.history) {
      final label = !h.date.isBefore(weekStart)
          ? 'This week'
          : !h.date.isBefore(weekStart.subtract(const Duration(days: 7)))
              ? 'Last week'
              : 'Earlier';
      groups.putIfAbsent(label, () => []).add(h);
    }
    return [
      Container(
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
                const AppIcon(AppIcons.trending, size: 18, color: AppColors.accentDefault),
                const SizedBox(width: AppSpacing.s8),
                Text('${stats.month} so far', style: AppTextStyles.titleSmall),
              ],
            ),
            const SizedBox(height: AppSpacing.s12),
            Row(
              children: [
                _Stat(value: '${stats.outfits}', label: 'outfits worn'),
                _Stat(value: '${stats.piecesUsed}/${stats.pieces}', label: 'pieces used'),
                _Stat(
                  value: stats.topPiece.split(' ').first,
                  label: stats.topPiece.split(' ').skip(1).join(' '),
                ),
              ],
            ),
          ],
        ),
      ),
      const SizedBox(height: AppSpacing.s20),
      if (state.history.isEmpty)
        const _Empty(
          text: 'Your daily outfits and what you wore show up here. Tap a saved '
              'look → “Wear today” to log it.',
        ),
      for (final g in groups.entries) ...[
        Text(
          g.key.toUpperCase(),
          style: AppTextStyles.overline.copyWith(color: AppColors.textSecondary),
        ),
        for (var i = 0; i < g.value.length; i++) ...[
          _HistoryRow(
            entry: g.value[i],
            onTap: () =>
                context.push(AppRoutes.styleResult, extra: g.value[i].outfit),
          ),
          if (i < g.value.length - 1)
            const Divider(height: 1, color: AppColors.borderSubtle),
        ],
        const SizedBox(height: AppSpacing.s16),
      ],
    ];
  }

  List<Widget> _worn(BuildContext context, FavoritesState state) {
    final worn = state.worn;
    if (worn.isEmpty) {
      return const [
        _Empty(text: 'Outfits you log as worn collect here, most worn first.'),
      ];
    }
    return [
      LayoutBuilder(
        builder: (context, c) {
          final w = (c.maxWidth - AppSpacing.s12) / 2;
          return Wrap(
            spacing: AppSpacing.s12,
            runSpacing: AppSpacing.s20,
            children: [
              for (final (outfit, count) in worn)
                SizedBox(
                  width: w,
                  child: _OutfitTile(
                    outfit: outfit,
                    caption: '${outfit.occasion.label} · Worn $count×',
                    onTap: () => context.push(AppRoutes.styleResult, extra: outfit),
                  ),
                ),
            ],
          );
        },
      ),
    ];
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value, style: AppTextStyles.titleLarge.copyWith(fontWeight: FontWeight.w500)),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.s32),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
      ),
    );
  }
}

/// 2×2 photo collage used by saved and worn outfits.
class _Collage extends StatelessWidget {
  const _Collage({required this.outfit});

  final OutfitEntity outfit;

  @override
  Widget build(BuildContext context) {
    final photos = outfit.items.take(4).toList();
    return AspectRatio(
      aspectRatio: 0.83,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.s4),
        decoration: BoxDecoration(
          color: AppColors.bgImage,
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
        child: Column(
          children: [
            for (var r = 0; r < 2; r++) ...[
              if (r > 0) const SizedBox(height: AppSpacing.s4),
              Expanded(
                child: Row(
                  children: [
                    for (var c = 0; c < 2; c++) ...[
                      if (c > 0) const SizedBox(width: AppSpacing.s4),
                      Expanded(
                        child: r * 2 + c < photos.length
                            ? ItemImage(
                                photos[r * 2 + c].imagePath,
                                borderRadius: BorderRadius.circular(AppRadius.md),
                              )
                            : const SizedBox(),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SavedCard extends StatelessWidget {
  const _SavedCard({required this.saved, required this.onTap, required this.onUnsave});

  final SavedOutfitEntity saved;
  final VoidCallback onTap;
  final VoidCallback onUnsave;

  @override
  Widget build(BuildContext context) {
    final o = saved.outfit;
    final when = DateUtils.isSameDay(saved.savedAt, DateTime.now())
        ? 'Saved today'
        : 'Saved ${DateFormat('d MMM').format(saved.savedAt)}';
    return _OutfitTile(
      outfit: o,
      caption: saved.timesWorn > 0
          ? '${o.occasion.label} · Worn ${saved.timesWorn}×'
          : '${o.occasion.label} · $when',
      onTap: onTap,
      trailing: GestureDetector(
        onTap: onUnsave,
        child: Container(
          width: 32,
          height: 32,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: AppColors.bgSurface,
            shape: BoxShape.circle,
          ),
          child: const AppIcon(
            AppIcons.heartFilled,
            size: 18,
            color: AppColors.accentDefault,
          ),
        ),
      ),
    );
  }
}

class _OutfitTile extends StatelessWidget {
  const _OutfitTile({
    required this.outfit,
    required this.caption,
    required this.onTap,
    this.trailing,
  });

  final OutfitEntity outfit;
  final String caption;
  final VoidCallback onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              _Collage(outfit: outfit),
              if (trailing != null) Positioned(top: 10, right: 10, child: trailing!),
            ],
          ),
          const SizedBox(height: AppSpacing.s8),
          Text(
            outfit.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.titleSmall,
          ),
          Text(
            caption,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _HistoryRow extends StatelessWidget {
  const _HistoryRow({required this.entry, required this.onTap});

  final HistoryEntryEntity entry;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final thumbs = entry.outfit.items.take(3).toList();
    final badge = switch (entry.status) {
      HistoryStatus.worn => const StatusBadge(label: 'Worn'),
      HistoryStatus.skipped =>
        const StatusBadge(label: 'Skipped', tone: BadgeTone.neutral),
      HistoryStatus.suggested =>
        const StatusBadge(label: 'Today', tone: BadgeTone.accent),
    };
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            SizedBox(
              width: 40,
              child: Column(
                children: [
                  Text(
                    DateFormat('EEE').format(entry.date).toUpperCase(),
                    style: AppTextStyles.overline
                        .copyWith(color: AppColors.textSecondary),
                  ),
                  Text('${entry.date.day}', style: AppTextStyles.titleMedium),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.s8),
            SizedBox(
              width: 82,
              height: 48,
              child: Stack(
                children: [
                  for (var i = 0; i < thumbs.length; i++)
                    Positioned(
                      left: i * 22.0,
                      child: Container(
                        width: 38,
                        height: 48,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppColors.bgCanvas, width: 2),
                        ),
                        child: ItemImage(
                          thumbs[i].imagePath,
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.s10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    entry.outfit.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.titleSmall,
                  ),
                  Text(
                    entry.status == HistoryStatus.skipped
                        ? 'Suggested · not worn'
                        : entry.context,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.caption
                        .copyWith(color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.s8),
            badge,
          ],
        ),
      ),
    );
  }
}
