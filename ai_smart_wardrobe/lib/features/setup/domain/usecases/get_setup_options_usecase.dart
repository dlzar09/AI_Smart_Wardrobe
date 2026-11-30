import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/style_option_entity.dart';
import '../repositories/setup_repository.dart';

class GetSetupOptionsUseCase extends UseCase<SetupOptionsEntity, NoParams> {
  const GetSetupOptionsUseCase(this._repository);

  final SetupRepository _repository;

  @override
  Future<Either<Failure, SetupOptionsEntity>> call(NoParams params) =>
      _repository.getOptions();
}
