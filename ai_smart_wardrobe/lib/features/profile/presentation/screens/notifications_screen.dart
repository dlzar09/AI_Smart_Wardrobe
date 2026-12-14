import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_theme.dart';
import '../../../../core/widgets/app_top_bar.dart';
import '../../../../core/widgets/settings_list.dart';
import '../../domain/entities/profile_settings_entity.dart';
import '../cubit/settings_cubits.dart';

/// 08 · 05 Profile — Notifications
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  static String _time(BuildContext context, int minutes) =>
      TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60).format(context);

  Future<int?> _pick(BuildContext context, int minutes) async {
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60),
    );
    return t == null ? null : t.hour * 60 + t.minute;
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.lightScreenOverlay,
      child: BlocBuilder<NotificationsCubit, NotificationSettingsEntity?>(
        builder: (context, s) {
          final cubit = context.read<NotificationsCubit>();
          return Scaffold(
            body: SafeArea(
              child: Column(
                children: [
                  const AppTopBar(title: 'Notifications'),
                  if (s != null)
                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.s20,
                          AppSpacing.s8,
                          AppSpacing.s20,
                          AppSpacing.s32,
                        ),
                        children: [
                          SettingsList(
                            title: 'Styling',
                            rows: [
                              SettingsRow(
                                icon: AppIcons.sparkles,
                                title: 'Daily outfit',
                                subtitle: 'Every morning at ${_time(context, s.dailyTime)}',
                                toggle: s.dailyOutfit,
                                onToggle: (v) => cubit.update(s.copyWith(dailyOutfit: v)),
                              ),
                              SettingsRow(
                                icon: AppIcons.cloudRain,
                                title: 'Weather alerts',
                                subtitle: 'Rain or big temperature swings',
                                toggle: s.weatherAlerts,
                                onToggle: (v) => cubit.update(s.copyWith(weatherAlerts: v)),
                              ),
                              SettingsRow(
                                icon: AppIcons.calendar,
                                title: 'Event reminders',
                                subtitle: 'The night before each planned event',
                                toggle: s.eventReminders,
                                onToggle: (v) => cubit.update(s.copyWith(eventReminders: v)),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.s24),
                          SettingsList(
                            title: 'Suggestions',
                            rows: [
                              SettingsRow(
                                icon: AppIcons.repeat,
                                title: 'Rotation nudges',
                                subtitle: 'Pieces you haven’t worn in 60 days',
                                toggle: s.rotationNudges,
                                onToggle: (v) => cubit.update(s.copyWith(rotationNudges: v)),
                              ),
                              SettingsRow(
                                icon: AppIcons.message,
                                title: 'Stylist tips',
                                subtitle: 'Weekly ideas from your wardrobe',
                                toggle: s.stylistTips,
                                onToggle: (v) => cubit.update(s.copyWith(stylistTips: v)),
                              ),
                              SettingsRow(
                                icon: AppIcons.info,
                                title: 'Product news',
                                subtitle: 'New features and updates',
                                toggle: s.productNews,
                                onToggle: (v) => cubit.update(s.copyWith(productNews: v)),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.s24),
                          SettingsList(
                            title: 'Delivery',
                            rows: [
                              SettingsRow(
                                icon: AppIcons.clock,
                                title: 'Daily outfit time',
                                value: _time(context, s.dailyTime),
                                onTap: () async {
                                  final m = await _pick(context, s.dailyTime);
                                  if (m != null) await cubit.update(s.copyWith(dailyTime: m));
                                },
                              ),
                              SettingsRow(
                                icon: AppIcons.moon,
                                title: 'Quiet hours',
                                value: '${_time(context, s.quietStart)} – '
                                    '${_time(context, s.quietEnd)}',
                                onTap: () async {
                                  final start = await _pick(context, s.quietStart);
                                  if (start == null || !context.mounted) return;
                                  final end = await _pick(context, s.quietEnd);
                                  await cubit.update(
                                    s.copyWith(quietStart: start, quietEnd: end ?? s.quietEnd),
                                  );
                                },
                              ),
                            ],
                          ),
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
