import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/constants/app_theme.dart';
import '../../../../core/widgets/app_bottom_sheet.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_chip.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/app_top_bar.dart';
import '../../../../core/widgets/segmented_control.dart';
import '../../../../core/widgets/settings_list.dart';
import '../../../weather/domain/entities/weather_entity.dart';
import '../../../weather/presentation/widgets/forecast_pill.dart';
import '../../domain/entities/profile_settings_entity.dart';
import '../cubit/settings_cubits.dart';

/// 08 · 06 Profile — Weather & Location
class WeatherLocationScreen extends StatelessWidget {
  const WeatherLocationScreen({super.key});

  Future<void> _editCity(BuildContext context, String? current) async {
    final cubit = context.read<WeatherLocationCubit>();
    var value = current ?? '';
    final city = await showAppBottomSheet<String>(
      context: context,
      title: 'Your city',
      builder: (sheetContext) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppTextField(
              label: 'City',
              hint: 'e.g. Paris',
              leadingIcon: AppIcons.mapPin,
              initialValue: current,
              autofocus: true,
              textInputAction: TextInputAction.done,
              textCapitalization: TextCapitalization.words,
              onChanged: (v) => value = v,
              onSubmitted: (v) => Navigator.of(sheetContext).pop(v),
            ),
            const SizedBox(height: AppSpacing.s16),
            AppButton(
              label: 'Save city',
              onPressed: () => Navigator.of(sheetContext).pop(value),
            ),
          ],
        ),
      ),
    );
    if (city != null && city.trim().isNotEmpty) await cubit.setCity(city);
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.lightScreenOverlay,
      child: BlocBuilder<WeatherLocationCubit, WeatherLocationState>(
        builder: (context, state) {
          final cubit = context.read<WeatherLocationCubit>();
          final s = state.settings;
          final w = state.weather;
          Widget title(String t) => Padding(
                padding: const EdgeInsets.only(top: AppSpacing.s24, bottom: AppSpacing.s12),
                child: Text(t, style: AppTextStyles.titleSmall),
              );
          return Scaffold(
            body: SafeArea(
              child: Column(
                children: [
                  const AppTopBar(title: 'Weather & location'),
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.s20,
                        AppSpacing.s8,
                        AppSpacing.s20,
                        AppSpacing.s32,
                      ),
                      children: [
                        if (w != null)
                          Container(
                            padding: const EdgeInsets.all(AppSpacing.s16),
                            decoration: BoxDecoration(
                              color: AppColors.bgSurface,
                              borderRadius: BorderRadius.circular(AppRadius.lg),
                              border: Border.all(color: AppColors.borderSubtle),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                ForecastPill(
                                  icon: w.condition.icon,
                                  title: w.temperature.degrees(s.unit),
                                  detail: w.summary,
                                ),
                                const SizedBox(height: AppSpacing.s10),
                                Text(
                                  'Today ${w.low.degrees(s.unit)} – ${w.high.degrees(s.unit)} · '
                                  'Rain ${w.rainChance}% · Wind ${w.windKmh} km/h. Your '
                                  'outfits account for the coolest hour you’re out.',
                                  style: AppTextStyles.bodySmall
                                      .copyWith(color: AppColors.textSecondary),
                                ),
                              ],
                            ),
                          ),
                        const SizedBox(height: AppSpacing.s20),
                        SettingsList(
                          title: 'Location',
                          rows: [
                            SettingsRow(
                              icon: AppIcons.navigation,
                              title: 'Use current location',
                              subtitle: 'City-level only, never stored',
                              toggle: state.preferences.useDeviceLocation,
                              onToggle: cubit.setUseLocation,
                            ),
                            SettingsRow(
                              icon: AppIcons.mapPin,
                              title: 'City',
                              value: state.preferences.city ?? w?.city ?? 'Choose',
                              onTap: () =>
                                  _editCity(context, state.preferences.city ?? w?.city),
                            ),
                          ],
                        ),
                        title('Temperature unit'),
                        SegmentedControl<TemperatureUnit>(
                          segments: const [
                            (TemperatureUnit.celsius, '°C'),
                            (TemperatureUnit.fahrenheit, '°F'),
                          ],
                          selected: s.unit,
                          onChanged: (u) => cubit.updateSettings(s.copyWith(unit: u)),
                        ),
                        title('How do you usually feel?'),
                        SegmentedControl<TemperatureFeel>(
                          segments: const [
                            (TemperatureFeel.runsCold, 'Runs cold'),
                            (TemperatureFeel.neutral, 'Neutral'),
                            (TemperatureFeel.runsWarm, 'Runs warm'),
                          ],
                          selected: s.feel,
                          onChanged: (f) => cubit.updateSettings(s.copyWith(feel: f)),
                        ),
                        title('Typical commute'),
                        Wrap(
                          spacing: AppSpacing.s8,
                          runSpacing: AppSpacing.s8,
                          children: [
                            for (final c in WeatherSettingsEntity.commuteOptions)
                              AppChip(
                                label: c,
                                size: AppChipSize.medium,
                                selected: s.commute.contains(c),
                                onTap: () => cubit.updateSettings(
                                  s.copyWith(
                                    commute: s.commute.contains(c)
                                        ? ({...s.commute}..remove(c))
                                        : {...s.commute, c},
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.s20),
                        SettingsList(
                          rows: [
                            SettingsRow(
                              icon: AppIcons.thermometer,
                              title: 'Use feels-like temperature',
                              subtitle: 'Wind and humidity included',
                              toggle: s.useFeelsLike,
                              onToggle: (v) =>
                                  cubit.updateSettings(s.copyWith(useFeelsLike: v)),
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
