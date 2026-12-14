import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/profile_settings_entity.dart';
import '../repositories/profile_settings_repository.dart';

class GetWeatherSettingsUseCase extends UseCase<WeatherSettingsEntity, NoParams> {
  const GetWeatherSettingsUseCase(this._repository);

  final ProfileSettingsRepository _repository;

  @override
  Future<Either<Failure, WeatherSettingsEntity>> call(NoParams params) => _repository.getWeatherSettings();
}
