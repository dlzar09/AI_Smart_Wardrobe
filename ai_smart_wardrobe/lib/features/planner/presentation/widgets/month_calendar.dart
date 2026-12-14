import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_text_styles.dart';

/// Month grid (Monday first): today outlined in clay, the selected day
/// filled ink, a clay dot under days with events. Swipe to change month.
class MonthCalendar extends StatelessWidget {
  const MonthCalendar({
    super.key,
    required this.month,
    required this.selected,
    required this.hasEvents,
    required this.onSelect,
    required this.onChangeMonth,
  });

  final DateTime month;
  final DateTime selected;
  final bool Function(DateTime) hasEvents;
  final ValueChanged<DateTime> onSelect;
  final ValueChanged<int> onChangeMonth;

  @override
  Widget build(BuildContext context) {
    final first = DateTime(month.year, month.month);
    final start = first.subtract(Duration(days: first.weekday - DateTime.monday));
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    final cells = ((first.weekday - 1 + daysInMonth) / 7).ceil() * 7;

    return GestureDetector(
      onHorizontalDragEnd: (d) {
        final v = d.primaryVelocity ?? 0;
        if (v.abs() > 200) onChangeMonth(v < 0 ? 1 : -1);
      },
      child: CalendarCard(
        child: Column(
          children: [
            const WeekdayHeader(),
            const SizedBox(height: AppSpacing.s8),
            for (var row = 0; row < cells ~/ 7; row++)
              Row(
                children: [
                  for (var col = 0; col < 7; col++)
                    Expanded(
                      child: DayCell(
                        day: start.add(Duration(days: row * 7 + col)),
                        inMonth: start.add(Duration(days: row * 7 + col)).month ==
                            month.month,
                        selected: _same(
                          start.add(Duration(days: row * 7 + col)),
                          selected,
                        ),
                        hasEvents:
                            hasEvents(start.add(Duration(days: row * 7 + col))),
                        onTap: () =>
                            onSelect(start.add(Duration(days: row * 7 + col))),
                      ),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

/// One week strip for the Week view.
class WeekStrip extends StatelessWidget {
  const WeekStrip({
    super.key,
    required this.weekStart,
    required this.selected,
    required this.hasEvents,
    required this.onSelect,
    required this.onShift,
  });

  final DateTime weekStart;
  final DateTime selected;
  final bool Function(DateTime) hasEvents;
  final ValueChanged<DateTime> onSelect;
  final ValueChanged<int> onShift;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onHorizontalDragEnd: (d) {
        final v = d.primaryVelocity ?? 0;
        if (v.abs() > 200) onShift(v < 0 ? 1 : -1);
      },
      child: CalendarCard(
        child: Column(
          children: [
            const WeekdayHeader(),
            const SizedBox(height: AppSpacing.s8),
            Row(
              children: [
                for (var i = 0; i < 7; i++)
                  Expanded(
                    child: DayCell(
                      day: weekStart.add(Duration(days: i)),
                      inMonth: true,
                      selected: _same(weekStart.add(Duration(days: i)), selected),
                      hasEvents: hasEvents(weekStart.add(Duration(days: i))),
                      onTap: () => onSelect(weekStart.add(Duration(days: i))),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

bool _same(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

class CalendarCard extends StatelessWidget {
  const CalendarCard({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 14, 8, 8),
      decoration: BoxDecoration(
        color: AppColors.bgSurface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: child,
    );
  }
}

class WeekdayHeader extends StatelessWidget {
  const WeekdayHeader({super.key});

  @override
  Widget build(BuildContext context) {
    const days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    return Row(
      children: [
        for (final d in days)
          Expanded(
            child: Text(
              d,
              textAlign: TextAlign.center,
              style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary),
            ),
          ),
      ],
    );
  }
}

class DayCell extends StatelessWidget {
  const DayCell({
    super.key,
    required this.day,
    required this.inMonth,
    required this.selected,
    required this.hasEvents,
    required this.onTap,
  });

  final DateTime day;
  final bool inMonth;
  final bool selected;
  final bool hasEvents;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final today = _same(day, DateTime.now());
    final Color textColor = selected
        ? AppColors.textInverse
        : today
            ? AppColors.textAccent
            : inMonth
                ? AppColors.textPrimary
                : AppColors.textTertiary;
    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          height: 54,
          child: Center(
            child: Container(
              width: 44,
              height: 50,
              decoration: BoxDecoration(
                color: selected ? AppColors.bgInverse : Colors.transparent,
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: today && !selected
                    ? Border.all(color: AppColors.borderDefault)
                    : null,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '${day.day}',
                    style: (today ? AppTextStyles.titleSmall : AppTextStyles.bodyMedium)
                        .copyWith(color: textColor),
                  ),
                  const SizedBox(height: 3),
                  Container(
                    width: 5,
                    height: 5,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: hasEvents
                          ? (selected ? AppColors.textInverse : AppColors.accentDefault)
                          : Colors.transparent,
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
