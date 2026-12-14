import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../weather/domain/entities/weather_entity.dart';

/// Weather pill, notifications, avatar, then date and greeting.
class HomeHeader extends StatelessWidget {
  const HomeHeader({
    super.key,
    required this.firstName,
    required this.weather,
    this.unit = TemperatureUnit.celsius,
    this.onNotifications,
    this.onAvatar,
  });

  final String? firstName;
  final WeatherEntity? weather;
  final TemperatureUnit unit;
  final VoidCallback? onNotifications;
  final VoidCallback? onAvatar;

  static String greetingFor(DateTime now) {
    final hour = now.hour;
    if (hour < 12) return 'Good morning';
    if (hour < 18) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final greeting = greetingFor(now);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Align(
                alignment: Alignment.centerLeft,
                child: weather == null
                    ? const SizedBox.shrink()
                    : WeatherPill(weather: weather!, unit: unit),
              ),
            ),
            const SizedBox(width: AppSpacing.s8),
            _BellButton(onTap: onNotifications),
            const SizedBox(width: AppSpacing.s8),
            _Avatar(name: firstName, onTap: onAvatar),
          ],
        ),
        const SizedBox(height: AppSpacing.s12),
        Text(
          DateFormat('EEEE, d MMMM').format(now).toUpperCase(),
          style: AppTextStyles.overline.copyWith(color: AppColors.textSecondary),
        ),
        const SizedBox(height: AppSpacing.s2),
        Text(
          firstName == null ? greeting : '$greeting, $firstName',
          style: AppTextStyles.displayLarge,
        ),
      ],
    );
  }
}

/// Weather Pill: compact weather summary.
class WeatherPill extends StatelessWidget {
  const WeatherPill({
    super.key,
    required this.weather,
    this.unit = TemperatureUnit.celsius,
  });

  final WeatherEntity weather;
  final TemperatureUnit unit;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 8, 14, 8),
      decoration: BoxDecoration(
        color: AppColors.bgSurface,
        borderRadius: BorderRadius.circular(AppRadius.full),
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppIcon(weather.condition.icon),
          const SizedBox(width: AppSpacing.s8),
          Text(weather.temperature.degrees(unit), style: AppTextStyles.labelLarge),
          const SizedBox(width: AppSpacing.s8),
          Flexible(
            child: Text(
              weather.summary,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style:
                  AppTextStyles.caption.copyWith(color: AppColors.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}

class _BellButton extends StatelessWidget {
  const _BellButton({this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Notifications, 1 unread',
      child: GestureDetector(
        onTap: onTap,
        child: SizedBox.square(
          dimension: 40,
          child: Stack(
            children: [
              Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: AppColors.actionSecondary,
                  shape: BoxShape.circle,
                ),
                child: const AppIcon(AppIcons.bell),
              ),
              Positioned(
                left: 25,
                top: 2,
                child: Container(
                  width: 13,
                  height: 13,
                  decoration: BoxDecoration(
                    color: AppColors.accentDefault,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.bgCanvas, width: 2),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Avatar: initials until profile photos exist.
class _Avatar extends StatelessWidget {
  const _Avatar({required this.name, this.onTap});

  final String? name;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final initial =
        (name == null || name!.isEmpty) ? '?' : name![0].toUpperCase();
    return Semantics(
      button: true,
      label: 'Profile',
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 40,
          height: 40,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: AppColors.accentSubtle,
            shape: BoxShape.circle,
          ),
          child: Text(
            initial,
            style: AppTextStyles.labelLarge.copyWith(color: AppColors.textAccent),
          ),
        ),
      ),
    );
  }
}
