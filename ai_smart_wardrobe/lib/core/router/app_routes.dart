/// Route paths. Use with `context.go(AppRoutes.x)` / `context.push(...)`.
abstract final class AppRoutes {
  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String welcome = '/welcome';
  static const String signIn = '/sign-in';
  static const String signUp = '/sign-up';

  static const String setupStyle = '/setup/style';
  static const String setupColors = '/setup/colors';
  static const String setupLocation = '/setup/location';
  static const String setupUpload = '/setup/upload';

  static const String home = '/home';
}
