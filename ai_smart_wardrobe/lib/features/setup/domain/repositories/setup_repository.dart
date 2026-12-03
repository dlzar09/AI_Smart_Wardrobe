import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/style_option_entity.dart';
import '../entities/style_preferences_entity.dart';

abstract class SetupRepository {
  Future<Either<Failure, SetupOptionsEntity>> getOptions();

  /// Saves the choices and marks personalisation as finished.
  Future<Either<Failure, Unit>> savePreferences(
    StylePreferencesEntity preferences,
  );

  Future<Either<Failure, StylePreferencesEntity>> getPreferences();

  Future<Either<Failure, bool>> isSetupCompleted();
}
