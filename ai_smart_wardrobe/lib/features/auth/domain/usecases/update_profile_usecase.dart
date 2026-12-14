import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/user_entity.dart';
import '../repositories/auth_repository.dart';

class UpdateProfileUseCase extends UseCase<UserEntity, UpdateProfileParams> {
  const UpdateProfileUseCase(this._repository);

  final AuthRepository _repository;

  @override
  Future<Either<Failure, UserEntity>> call(UpdateProfileParams params) =>
      _repository.updateProfile(
        fullName: params.fullName.trim(),
        email: params.email.trim(),
        phone: params.phone?.trim().isEmpty ?? true ? null : params.phone!.trim(),
        photoPath: params.photoPath,
      );
}

class UpdateProfileParams extends Equatable {
  const UpdateProfileParams({
    required this.fullName,
    required this.email,
    this.phone,
    this.photoPath,
  });

  final String fullName;
  final String email;
  final String? phone;
  final String? photoPath;

  @override
  List<Object?> get props => [fullName, email, phone, photoPath];
}
