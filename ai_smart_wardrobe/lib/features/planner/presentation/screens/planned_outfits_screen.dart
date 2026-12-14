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
import '../../../../core/widgets/app_toast.dart';
import '../../../../core/widgets/app_top_bar.dart';
import '../../../../core/widgets/date_box.dart';
import '../../../../core/widgets/item_image.dart';
import '../../../../core/widgets/segmented_control.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../domain/entities/event_entity.dart';
import '../cubit/planner_cubit.dart';

enum _Range { upcoming, past, all }

/// 07 · 05 Planner — Saved Planned Outfits
class PlannedOutfitsScreen extends StatefulWidget {
  const PlannedOutfitsScreen({super.key, this.justPlannedId});

  /// Shows the "Outfit planned for …" toast with Undo.
  final String? justPlannedId;

  @override
  State<PlannedOutfitsScreen> createState() => _PlannedOutfitsScreenState();
}

class _PlannedOutfitsScreenState extends State<PlannedOutfitsScreen> {
  _Range _range = _Range.upcoming;
  bool _toastShown = false;

  void _maybeToast(PlannerState state) {
    final id = widget.justPlannedId;
    if (id == null || _toastShown || !state.loaded) return;
    final event = state.events.where((e) => e.id == id).firstOrNull;
    if (event == null) return;
    _toastShown = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      showAppToast(
        context,
        'Outfit planned for ${DateFormat('EEE d MMM').format(event.start)}.'
        '${event.remind ? ' We’ll remind you the night before.' : ''}',
        actionLabel: 'Undo',
        onAction: () => context.read<PlannerCubit>().unplan(id),
      );
    });
  }

  List<(String, List<EventEntity>)> _groups(List<EventEntity> events) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final weekEnd = today.add(Duration(days: 8 - today.weekday));
    final filtered = events.where((e) {
      final upcoming = !e.start.isBefore(today);
      return switch (_range) {
        _Range.upcoming => upcoming,
        _Range.past => !upcoming,
        _Range.all => true,
      };
    }).toList();
    if (_range == _Range.past) filtered.sort((a, b) => b.start.compareTo(a.start));

    final groups = <String, List<EventEntity>>{};
    for (final e in filtered) {
      final label = !e.start.isBefore(today) && e.start.isBefore(weekEnd)
          ? 'This week'
          : DateFormat('MMMM y').format(e.start);
      groups.putIfAbsent(label, () => []).add(e);
    }
    return [for (final g in groups.entries) (g.key, g.value)];
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.lightScreenOverlay,
      child: BlocBuilder<PlannerCubit, PlannerState>(
        builder: (context, state) {
          _maybeToast(state);
          final groups = _groups(state.events);
          return Scaffold(
            body: SafeArea(
              child: Column(
                children: [
                  const AppTopBar(title: 'Planned outfits'),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.s20,
                      AppSpacing.s4,
                      AppSpacing.s20,
                      AppSpacing.s8,
                    ),
                    child: SegmentedControl<_Range>(
                      segments: const [
                        (_Range.upcoming, 'Upcoming'),
                        (_Range.past, 'Past'),
                        (_Range.all, 'All'),
                      ],
                      selected: _range,
                      onChanged: (r) => setState(() => _range = r),
                    ),
                  ),
                  Expanded(
                    child: groups.isEmpty
                        ? Center(
                            child: Padding(
                              padding: const EdgeInsets.all(AppSpacing.s32),
                              child: Text(
                                _range == _Range.past
                                    ? 'No past events yet.'
                                    : 'No plans yet. Add an event in the Planner '
                                        'and pick an outfit for it.',
                                textAlign: TextAlign.center,
                                style: AppTextStyles.bodyMedium
                                    .copyWith(color: AppColors.textSecondary),
                              ),
                            ),
                          )
                        : ListView(
                            padding: const EdgeInsets.fromLTRB(
                              AppSpacing.s20,
                              AppSpacing.s12,
                              AppSpacing.s20,
                              AppSpacing.s32,
                            ),
                            children: [
                              for (final (label, events) in groups) ...[
                                Text(
                                  label.toUpperCase(),
                                  style: AppTextStyles.overline
                                      .copyWith(color: AppColors.textSecondary),
                                ),
                                const SizedBox(height: AppSpacing.s10),
                                for (final e in events) ...[
                                  _PlannedCard(
                                    event: e,
                                    onTap: () => context.push(AppRoutes.event(e.id)),
                                  ),
                                  const SizedBox(height: AppSpacing.s12),
                                ],
                                const SizedBox(height: AppSpacing.s8),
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

class _PlannedCard extends StatelessWidget {
  const _PlannedCard({required this.event, required this.onTap});

  final EventEntity event;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final outfit = event.outfit;
    final justAdded = event.plannedAt != null &&
        DateTime.now().difference(event.plannedAt!).inMinutes < 10;
    final badge = outfit == null
        ? const StatusBadge(label: 'Plan outfit', tone: BadgeTone.neutral)
        : justAdded
            ? const StatusBadge(
                label: 'Just added',
                tone: BadgeTone.accent,
                icon: AppIcons.sparkles,
              )
            : const StatusBadge(label: 'Ready', icon: AppIcons.check);
    return Material(
      color: AppColors.bgSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.card),
        side: const BorderSide(color: AppColors.borderSubtle),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s12),
          child: Column(
            children: [
              Row(
                children: [
                  DateBox(date: event.start),
                  const SizedBox(width: AppSpacing.s12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          event.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.titleSmall,
                        ),
                        const SizedBox(height: AppSpacing.s2),
                        Text(
                          outfit == null
                              ? event.subtitle
                              : '${outfit.title} · ${outfit.score}% match',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.bodySmall
                              .copyWith(color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.s8),
                  badge,
                ],
              ),
              if (outfit != null) ...[
                const SizedBox(height: AppSpacing.s12),
                SizedBox(
                  height: 84,
                  child: Row(
                    children: [
                      for (var i = 0; i < 4; i++) ...[
                        if (i > 0) const SizedBox(width: AppSpacing.s8),
                        Expanded(
                          child: i < outfit.items.length
                              ? ItemImage(
                                  outfit.items[i].imagePath,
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
      ),
    );
  }
}
