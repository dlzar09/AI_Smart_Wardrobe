import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/profile_settings_entity.dart';
import '../repositories/profile_settings_repository.dart';

class SaveWeatherSettingsUseCase extends UseCase<Unit, WeatherSettingsEntity> {
  const SaveWeatherSettingsUseCase(this._repository);

  final ProfileSettingsRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(WeatherSettingsEntity params) => _repository.saveWeatherSettings(params);
}
