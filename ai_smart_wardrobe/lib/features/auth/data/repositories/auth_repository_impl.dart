import 'package:dartz/dartz.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_local_datasource.dart';
import '../datasources/auth_remote_datasource.dart';
import '../models/user_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl({
    required AuthRemoteDataSource remoteDataSource,
    required AuthLocalDataSource localDataSource,
  })  : _remote = remoteDataSource,
        _local = localDataSource;

  final AuthRemoteDataSource _remote;
  final AuthLocalDataSource _local;

  @override
  Future<Either<Failure, UserEntity>> signIn({
    required String email,
    required String password,
  }) =>
      _authenticate(() => _remote.signIn(email: email, password: password));

  @override
  Future<Either<Failure, UserEntity>> signUp({
    required String fullName,
    required String email,
    required String password,
  }) =>
      _authenticate(
        () => _remote.signUp(
          fullName: fullName,
          email: email,
          password: password,
        ),
      );

  @override
  Future<Either<Failure, UserEntity>> signInWithProvider(
    AuthProvider provider,
  ) =>
      _authenticate(() => _remote.signInWithProvider(provider));

  @override
  Future<Either<Failure, UserEntity?>> getCurrentUser() async {
    try {
      return Right(_local.getCachedUser());
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, Unit>> signOut() async {
    try {
      await _remote.signOut();
    } on Exception {
      // Signing out locally must always succeed, even offline.
    }
    await _local.clear();
    return const Right(unit);
  }

  @override
  Future<Either<Failure, UserEntity>> updateProfile({
    required String fullName,
    required String email,
    String? phone,
    String? photoPath,
  }) async {
    try {
      final current = _local.getCachedUser();
      if (current == null) return const Left(AuthFailure('You’re signed out.'));
      final updated = UserModel(
        id: current.id,
        fullName: fullName,
        email: email,
        provider: current.provider,
        phone: phone,
        photoPath: photoPath,
        accessToken: current.accessToken,
      );
      await _local.cacheUser(updated);
      return Right(updated);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, Unit>> deleteAccount() async {
    try {
      await _remote.signOut();
    } on Exception {
      // Local deletion must work offline too.
    }
    await _local.clearEverything();
    return const Right(unit);
  }

  Future<Either<Failure, UserEntity>> _authenticate(
    Future<UserModel> Function() request,
  ) async {
    try {
      final user = await request();
      await _local.cacheUser(user);
      return Right(user);
    } on ServerException catch (e) {
      return Left(AuthFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    }
  }
}
