import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/style_preferences_entity.dart';
import '../repositories/setup_repository.dart';

class GetStylePreferencesUseCase
    extends UseCase<StylePreferencesEntity, NoParams> {
  const GetStylePreferencesUseCase(this._repository);

  final SetupRepository _repository;

  @override
  Future<Either<Failure, StylePreferencesEntity>> call(NoParams params) =>
      _repository.getPreferences();
}
