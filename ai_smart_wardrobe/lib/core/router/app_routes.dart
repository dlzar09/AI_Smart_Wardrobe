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

  // Tabs (bottom navigation)
  static const String home = '/home';
  static const String wardrobe = '/wardrobe';
  static const String stylist = '/stylist';
  static const String planner = '/planner';
  static const String profile = '/profile';

  // Wardrobe (full-screen, above the tabs)
  static String item(String id) => '/wardrobe/item/$id';
  static String editItem(String id) => '/wardrobe/item/$id/edit';

  // Add-item flow
  static const String addCamera = '/add/camera';
  static const String addAnalysis = '/add/analysis';
  static const String addReview = '/add/review';
  static const String addDetails = '/add/details';
  static const String addManual = '/add/manual';
}
