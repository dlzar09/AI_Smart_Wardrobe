import 'package:dartz/dartz.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/onboarding_page_entity.dart';
import '../../domain/repositories/onboarding_repository.dart';
import '../datasources/onboarding_local_datasource.dart';

class OnboardingRepositoryImpl implements OnboardingRepository {
  const OnboardingRepositoryImpl(this._localDataSource);

  final OnboardingLocalDataSource _localDataSource;

  @override
  Future<Either<Failure, List<OnboardingPageEntity>>> getPages() async =>
      Right(_localDataSource.getPages());

  @override
  Future<Either<Failure, bool>> isOnboardingCompleted() async =>
      Right(_localDataSource.isOnboardingCompleted());

  @override
  Future<Either<Failure, Unit>> completeOnboarding() async {
    try {
      await _localDataSource.setOnboardingCompleted();
      return const Right(unit);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    }
  }
}
