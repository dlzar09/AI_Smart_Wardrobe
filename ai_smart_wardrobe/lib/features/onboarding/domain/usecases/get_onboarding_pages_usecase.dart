import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/onboarding_page_entity.dart';
import '../repositories/onboarding_repository.dart';

class GetOnboardingPagesUseCase
    extends UseCase<List<OnboardingPageEntity>, NoParams> {
  const GetOnboardingPagesUseCase(this._repository);

  final OnboardingRepository _repository;

  @override
  Future<Either<Failure, List<OnboardingPageEntity>>> call(NoParams params) =>
      _repository.getPages();
}
