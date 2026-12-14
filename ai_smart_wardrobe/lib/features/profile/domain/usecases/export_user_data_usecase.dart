import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/profile_settings_repository.dart';

class ExportUserDataUseCase extends UseCase<String, NoParams> {
  const ExportUserDataUseCase(this._repository);

  final ProfileSettingsRepository _repository;

  @override
  Future<Either<Failure, String>> call(NoParams params) => _repository.exportData();
}
