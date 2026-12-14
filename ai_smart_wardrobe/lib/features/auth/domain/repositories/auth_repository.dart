import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/user_entity.dart';

abstract class AuthRepository {
  Future<Either<Failure, UserEntity>> signIn({
    required String email,
    required String password,
  });

  Future<Either<Failure, UserEntity>> signUp({
    required String fullName,
    required String email,
    required String password,
  });

  Future<Either<Failure, UserEntity>> signInWithProvider(AuthProvider provider);

  /// The signed-in user, or `null` when nobody is signed in.
  Future<Either<Failure, UserEntity?>> getCurrentUser();

  Future<Either<Failure, Unit>> signOut();

  /// Account screen: name, email, phone and photo.
  Future<Either<Failure, UserEntity>> updateProfile({
    required String fullName,
    required String email,
    String? phone,
    String? photoPath,
  });

  /// Removes the account and everything stored on this device.
  Future<Either<Failure, Unit>> deleteAccount();
}
