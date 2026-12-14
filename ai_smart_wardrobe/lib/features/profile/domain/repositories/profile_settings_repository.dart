import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/profile_settings_entity.dart';

abstract class ProfileSettingsRepository {
  Future<Either<Failure, NotificationSettingsEntity>> getNotifications();

  Future<Either<Failure, Unit>> saveNotifications(NotificationSettingsEntity settings);

  Future<Either<Failure, WeatherSettingsEntity>> getWeatherSettings();

  Future<Either<Failure, Unit>> saveWeatherSettings(WeatherSettingsEntity settings);

  /// Everything stored on the device as pretty-printed JSON ("Export my data").
  Future<Either<Failure, String>> exportData();
}
