import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/style_preferences_entity.dart';
import '../repositories/setup_repository.dart';

class SaveStylePreferencesUseCase
    extends UseCase<Unit, StylePreferencesEntity> {
  const SaveStylePreferencesUseCase(this._repository);

  final SetupRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(StylePreferencesEntity params) =>
      _repository.savePreferences(params);
}
