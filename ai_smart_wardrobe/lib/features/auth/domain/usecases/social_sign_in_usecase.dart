import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/user_entity.dart';
import '../repositories/auth_repository.dart';

/// "Continue with Apple" / "Continue with Google".
class SocialSignInUseCase extends UseCase<UserEntity, AuthProvider> {
  const SocialSignInUseCase(this._repository);

  final AuthRepository _repository;

  @override
  Future<Either<Failure, UserEntity>> call(AuthProvider params) =>
      _repository.signInWithProvider(params);
}
