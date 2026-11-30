import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../domain/entities/user_entity.dart';
import '../models/user_model.dart';

abstract class AuthRemoteDataSource {
  Future<UserModel> signIn({required String email, required String password});

  Future<UserModel> signUp({
    required String fullName,
    required String email,
    required String password,
  });

  Future<UserModel> signInWithProvider(AuthProvider provider);

  Future<void> signOut();
}

/// Talks to the real backend through [ApiClient].
class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  AuthRemoteDataSourceImpl(this._client);

  final ApiClient _client;

  @override
  Future<UserModel> signIn({
    required String email,
    required String password,
  }) async {
    final json = await _client.post(
      ApiEndpoints.signIn,
      data: {'email': email, 'password': password},
    );
    return UserModel.fromJson(json);
  }

  @override
  Future<UserModel> signUp({
    required String fullName,
    required String email,
    required String password,
  }) async {
    final json = await _client.post(
      ApiEndpoints.signUp,
      data: {'full_name': fullName, 'email': email, 'password': password},
    );
    return UserModel.fromJson(json);
  }

  @override
  Future<UserModel> signInWithProvider(AuthProvider provider) async {
    // The provider's ID token (from Sign in with Apple / Google Sign-In) is
    // added here once those SDKs are integrated.
    final json = await _client.post(
      ApiEndpoints.socialSignIn,
      data: {'provider': provider.name},
    );
    return UserModel.fromJson(json);
  }

  @override
  Future<void> signOut() => _client.post(ApiEndpoints.signOut);
}

/// Stand-in used until a backend exists ([ApiEndpoints.useFakeBackend]).
/// Accepts any valid input after a short delay so the UI flow can be tried.
class FakeAuthRemoteDataSource implements AuthRemoteDataSource {
  static const _latency = Duration(milliseconds: 900);

  @override
  Future<UserModel> signIn({
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(_latency);
    return UserModel(
      id: 'local-${email.hashCode}',
      fullName: _nameFromEmail(email),
      email: email,
    );
  }

  @override
  Future<UserModel> signUp({
    required String fullName,
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(_latency);
    return UserModel(
      id: 'local-${email.hashCode}',
      fullName: fullName,
      email: email,
    );
  }

  @override
  Future<UserModel> signInWithProvider(AuthProvider provider) async {
    await Future<void>.delayed(_latency);
    return UserModel(
      id: 'local-${provider.name}',
      fullName: 'Wardrop Member',
      email: '${provider.name}@wardrop.app',
      provider: provider,
    );
  }

  @override
  Future<void> signOut() async {}

  String _nameFromEmail(String email) {
    final local = email.split('@').first.replaceAll(RegExp(r'[._-]+'), ' ');
    return local
        .split(' ')
        .where((part) => part.isNotEmpty)
        .map((part) => part[0].toUpperCase() + part.substring(1))
        .join(' ');
  }
}
