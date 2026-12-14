import 'dart:convert';

import 'package:dartz/dartz.dart';

import '../../../../core/constants/storage_keys.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../weather/domain/entities/weather_entity.dart';
import '../../domain/entities/profile_settings_entity.dart';
import '../../domain/repositories/profile_settings_repository.dart';
import '../datasources/profile_settings_local_datasource.dart';

class ProfileSettingsRepositoryImpl implements ProfileSettingsRepository {
  const ProfileSettingsRepositoryImpl(this._local);

  final ProfileSettingsLocalDataSource _local;

  @override
  Future<Either<Failure, NotificationSettingsEntity>> getNotifications() =>
      _guard(() async {
        final j = _local.read(StorageKeys.notificationSettings);
        if (j == null) return const NotificationSettingsEntity();
        const d = NotificationSettingsEntity();
        return NotificationSettingsEntity(
          dailyOutfit: j['daily_outfit'] as bool? ?? d.dailyOutfit,
          weatherAlerts: j['weather_alerts'] as bool? ?? d.weatherAlerts,
          eventReminders: j['event_reminders'] as bool? ?? d.eventReminders,
          rotationNudges: j['rotation_nudges'] as bool? ?? d.rotationNudges,
          stylistTips: j['stylist_tips'] as bool? ?? d.stylistTips,
          productNews: j['product_news'] as bool? ?? d.productNews,
          dailyTime: j['daily_time'] as int? ?? d.dailyTime,
          quietStart: j['quiet_start'] as int? ?? d.quietStart,
          quietEnd: j['quiet_end'] as int? ?? d.quietEnd,
        );
      });

  @override
  Future<Either<Failure, Unit>> saveNotifications(NotificationSettingsEntity s) =>
      _guard(() async {
        await _local.write(StorageKeys.notificationSettings, {
          'daily_outfit': s.dailyOutfit,
          'weather_alerts': s.weatherAlerts,
          'event_reminders': s.eventReminders,
          'rotation_nudges': s.rotationNudges,
          'stylist_tips': s.stylistTips,
          'product_news': s.productNews,
          'daily_time': s.dailyTime,
          'quiet_start': s.quietStart,
          'quiet_end': s.quietEnd,
        });
        return unit;
      });

  @override
  Future<Either<Failure, WeatherSettingsEntity>> getWeatherSettings() =>
      _guard(() async {
        final j = _local.read(StorageKeys.weatherSettings);
        if (j == null) return const WeatherSettingsEntity();
        return WeatherSettingsEntity(
          unit: TemperatureUnit.values.firstWhere(
            (u) => u.name == j['unit'],
            orElse: () => TemperatureUnit.celsius,
          ),
          feel: TemperatureFeel.values.firstWhere(
            (f) => f.name == j['feel'],
            orElse: () => TemperatureFeel.neutral,
          ),
          commute: Set<String>.from(j['commute'] as List? ?? const ['Walking']),
          useFeelsLike: j['use_feels_like'] as bool? ?? true,
        );
      });

  @override
  Future<Either<Failure, Unit>> saveWeatherSettings(WeatherSettingsEntity s) =>
      _guard(() async {
        await _local.write(StorageKeys.weatherSettings, {
          'unit': s.unit.name,
          'feel': s.feel.name,
          'commute': s.commute.toList(),
          'use_feels_like': s.useFeelsLike,
        });
        return unit;
      });

  @override
  Future<Either<Failure, String>> exportData() => _guard(
        () async => const JsonEncoder.withIndent('  ').convert({
          'exported_at': DateTime.now().toIso8601String(),
          'app': 'Wardrop',
          'data': _local.dump(),
        }),
      );

  Future<Either<Failure, T>> _guard<T>(Future<T> Function() action) async {
    try {
      return Right(await action());
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    }
  }
}
