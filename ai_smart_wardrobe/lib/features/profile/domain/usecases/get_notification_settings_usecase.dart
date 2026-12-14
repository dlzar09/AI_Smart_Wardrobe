import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/profile_settings_entity.dart';
import '../repositories/profile_settings_repository.dart';

class GetNotificationSettingsUseCase extends UseCase<NotificationSettingsEntity, NoParams> {
  const GetNotificationSettingsUseCase(this._repository);

  final ProfileSettingsRepository _repository;

  @override
  Future<Either<Failure, NotificationSettingsEntity>> call(NoParams params) => _repository.getNotifications();
}
