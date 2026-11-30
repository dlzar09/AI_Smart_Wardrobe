import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/onboarding_page_entity.dart';

abstract class OnboardingRepository {
  Future<Either<Failure, List<OnboardingPageEntity>>> getPages();

  Future<Either<Failure, bool>> isOnboardingCompleted();

  Future<Either<Failure, Unit>> completeOnboarding();
}
