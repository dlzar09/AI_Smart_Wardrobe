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

  // AI outfit recommendations
  static const String style = '/style';
  static const String styleGenerating = '/style/generating';
  static const String styleResult = '/style/result';
  static const String styleAlternatives = '/style/alternatives';
  static const String styleIncomplete = '/style/incomplete';

  // Planner (full-screen, above the tabs)
  static const String plannerNew = '/planner/new';
  static String event(String id) => '/planner/event/$id';
  static const String plannedOutfits = '/planner/planned';

  // AI stylist
  static const String stylistHistory = '/stylist/history';

  // Profile
  static const String favorites = '/profile/favorites';
  static const String outfitHistory = '/profile/history';
  static const String stylePreferences = '/profile/style';
  static const String notifications = '/profile/notifications';
  static const String weatherLocation = '/profile/weather';
  static const String account = '/profile/account';

  // Add-item flow
  static const String addCamera = '/add/camera';
  static const String addAnalysis = '/add/analysis';
  static const String addReview = '/add/review';
  static const String addDetails = '/add/details';
  static const String addManual = '/add/manual';
}
