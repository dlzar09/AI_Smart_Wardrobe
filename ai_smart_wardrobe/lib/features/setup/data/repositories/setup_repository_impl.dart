import 'package:dartz/dartz.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/style_option_entity.dart';
import '../../domain/entities/style_preferences_entity.dart';
import '../../domain/repositories/setup_repository.dart';
import '../datasources/setup_local_datasource.dart';
import '../models/style_preferences_model.dart';

class SetupRepositoryImpl implements SetupRepository {
  const SetupRepositoryImpl(this._localDataSource);

  final SetupLocalDataSource _localDataSource;

  @override
  Future<Either<Failure, SetupOptionsEntity>> getOptions() async => Right(
        SetupOptionsEntity(
          styles: _localDataSource.getStyles(),
          colors: _localDataSource.getColors(),
          avoidColors: _localDataSource.getAvoidColors(),
        ),
      );

  @override
  Future<Either<Failure, Unit>> savePreferences(
    StylePreferencesEntity preferences,
  ) async {
    try {
      await _localDataSource
          .savePreferences(StylePreferencesModel.fromEntity(preferences));
      return const Right(unit);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, StylePreferencesEntity>> getPreferences() async {
    try {
      return Right(_localDataSource.getPreferences());
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, bool>> isSetupCompleted() async =>
      Right(_localDataSource.isSetupCompleted());
}
