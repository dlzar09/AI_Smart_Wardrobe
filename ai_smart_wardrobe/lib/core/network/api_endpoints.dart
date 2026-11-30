/// Backend configuration.
///
/// No backend has been chosen yet, so [useFakeBackend] is `true` and the auth
/// feature runs against an in-app fake. Point [baseUrl] at the real API and
/// set [useFakeBackend] to `false` to switch over.
abstract final class ApiEndpoints {
  static const bool useFakeBackend = true;

  static const String baseUrl = 'https://api.wardrop.app/v1';

  // Auth
  static const String signIn = '/auth/sign-in';
  static const String signUp = '/auth/sign-up';
  static const String socialSignIn = '/auth/social';
  static const String signOut = '/auth/sign-out';
}
