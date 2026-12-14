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
import '../../../../core/widgets/app_icon.dart';
import '../../../../core/widgets/round_icon_button.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/segmented_control.dart';
import '../cubit/planner_cubit.dart';
import '../widgets/event_card.dart';
import '../widgets/month_calendar.dart';

/// 07 · 01 Planner — Calendar (Month / Week / Day).
class PlannerScreen extends StatelessWidget {
  const PlannerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.lightScreenOverlay,
      child: BlocBuilder<PlannerCubit, PlannerState>(
        builder: (context, state) {
          final cubit = context.read<PlannerCubit>();
          final day = state.eventsOn(state.selected);
          void create() => context.push(
                '${AppRoutes.plannerNew}?date=${state.selected.toIso8601String()}',
              );
          return SafeArea(
            bottom: false,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.s20,
                AppSpacing.s8,
                AppSpacing.s20,
                AppSpacing.s32,
              ),
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            DateFormat('MMMM y').format(state.month).toUpperCase(),
                            style: AppTextStyles.overline
                                .copyWith(color: AppColors.textSecondary),
                          ),
                          const SizedBox(height: AppSpacing.s4),
                          Text('Planner', style: AppTextStyles.displayLarge),
                        ],
                      ),
                    ),
                    RoundIconButton(
                      icon: AppIcons.list,
                      label: 'Planned outfits',
                      onTap: () => context.push(AppRoutes.plannedOutfits),
                    ),
                    const SizedBox(width: AppSpacing.s8),
                    RoundIconButton(icon: AppIcons.plus, label: 'New event', onTap: create),
                  ],
                ),
                const SizedBox(height: AppSpacing.s16),
                SegmentedControl<CalendarView>(
                  segments: const [
                    (CalendarView.month, 'Month'),
                    (CalendarView.week, 'Week'),
                    (CalendarView.day, 'Day'),
                  ],
                  selected: state.view,
                  onChanged: cubit.setView,
                ),
                const SizedBox(height: AppSpacing.s16),
                switch (state.view) {
                  CalendarView.month => MonthCalendar(
                      month: state.month,
                      selected: state.selected,
                      hasEvents: state.hasEvents,
                      onSelect: cubit.select,
                      onChangeMonth: cubit.changeMonth,
                    ),
                  CalendarView.week => WeekStrip(
                      weekStart: state.weekStart,
                      selected: state.selected,
                      hasEvents: state.hasEvents,
                      onSelect: cubit.select,
                      onShift: cubit.shiftWeek,
                    ),
                  CalendarView.day => _DayStepper(
                      day: state.selected,
                      onShift: (d) =>
                          cubit.select(state.selected.add(Duration(days: d))),
                    ),
                },
                const SizedBox(height: AppSpacing.s20),
                SectionHeader(
                  title: DateFormat('EEEE, d MMMM').format(state.selected),
                  action: 'Add',
                  onAction: create,
                ),
                const SizedBox(height: AppSpacing.s12),
                if (day.isEmpty)
                  _EmptyDay(onCreate: create)
                else
                  for (final e in day) ...[
                    EventCard(
                      event: e,
                      onTap: () => context.push(AppRoutes.event(e.id)),
                    ),
                    const SizedBox(height: AppSpacing.s10),
                  ],
                const SizedBox(height: AppSpacing.s16),
                SectionHeader(
                  title: 'Coming up',
                  action: 'Planned outfits',
                  onAction: () => context.push(AppRoutes.plannedOutfits),
                ),
                const SizedBox(height: AppSpacing.s12),
                if (state.comingUp.isEmpty)
                  Text(
                    'Nothing else planned yet.',
                    style: AppTextStyles.bodyMedium
                        .copyWith(color: AppColors.textSecondary),
                  )
                else
                  for (final e in state.comingUp) ...[
                    EventCard(
                      event: e,
                      onTap: () => context.push(AppRoutes.event(e.id)),
                    ),
                    const SizedBox(height: AppSpacing.s10),
                  ],
              ],
            ),
          );
        },
      ),
    );
  }
}

class _EmptyDay extends StatelessWidget {
  const _EmptyDay({required this.onCreate});

  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.bgSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        side: const BorderSide(color: AppColors.borderSubtle),
      ),
      child: InkWell(
        onTap: onCreate,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s16),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: AppColors.accentSubtle,
                  shape: BoxShape.circle,
                ),
                child: const AppIcon(
                  AppIcons.plus,
                  size: 18,
                  color: AppColors.accentDefault,
                ),
              ),
              const SizedBox(width: AppSpacing.s12),
              Expanded(
                child: Text(
                  'Nothing planned. Add an event and I’ll style it.',
                  style: AppTextStyles.bodyMedium,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DayStepper extends StatelessWidget {
  const _DayStepper({required this.day, required this.onShift});

  final DateTime day;
  final ValueChanged<int> onShift;

  @override
  Widget build(BuildContext context) {
    return CalendarCard(
      child: Row(
        children: [
          IconButton(
            onPressed: () => onShift(-1),
            icon: const AppIcon(AppIcons.chevronLeft),
          ),
          Expanded(
            child: Text(
              DateFormat('EEEE d MMMM').format(day),
              textAlign: TextAlign.center,
              style: AppTextStyles.titleSmall,
            ),
          ),
          IconButton(
            onPressed: () => onShift(1),
            icon: const AppIcon(AppIcons.chevronRight),
          ),
        ],
      ),
    );
  }
}
