import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/setup_repository.dart';

class CheckSetupCompletedUseCase extends UseCase<bool, NoParams> {
  const CheckSetupCompletedUseCase(this._repository);

  final SetupRepository _repository;

  @override
  Future<Either<Failure, bool>> call(NoParams params) =>
      _repository.isSetupCompleted();
}
