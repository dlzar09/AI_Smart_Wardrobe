/// Paths of every bundled asset, exported from the Figma file.
abstract final class AppAssets {
  // Logo
  static const String logoGlyph = 'assets/logo/logo_glyph.svg';

  // Onboarding photography
  static const String onboardingDigitise =
      'assets/images/onboarding/onboarding_digitise.png';
  static const String onboardingOutfits =
      'assets/images/onboarding/onboarding_outfits.png';
  static const String onboardingContext =
      'assets/images/onboarding/onboarding_context.png';

  // Style preference cards
  static const String styleMinimal = 'assets/images/styles/style_minimal.png';
  static const String styleClassic = 'assets/images/styles/style_classic.png';
  static const String styleRomantic = 'assets/images/styles/style_romantic.png';
  static const String styleEdgy = 'assets/images/styles/style_edgy.png';
  static const String styleBusiness = 'assets/images/styles/style_business.png';
  static const String styleEvening = 'assets/images/styles/style_evening.png';

  // Wardrobe photography
  static const String knitCamel = 'assets/images/wardrobe/knit_camel.png';
  static const String sneakersWhite =
      'assets/images/wardrobe/sneakers_white.png';
  static const String coatCamel = 'assets/images/wardrobe/coat_camel.png';
}

/// Icon set (24px grid, 1.75 stroke). Brand glyphs keep their own colors.
enum AppIcons {
  arrowRight('arrow_right'),
  chevronLeft('chevron_left'),
  mail('mail'),
  lock('lock'),
  eye('eye'),
  eyeOff('eye_off'),
  user('user'),
  check('check'),
  checkCircle('check_circle'),
  camera('camera'),
  image('image'),
  sparkles('sparkles'),
  mapPin('map_pin'),
  navigation('navigation'),
  thermometer('thermometer'),
  umbrella('umbrella'),
  clock('clock'),
  cloudSun('cloud_sun'),
  apple('apple', tintable: false),
  google('google', tintable: false);

  const AppIcons(this.fileName, {this.tintable = true});

  final String fileName;

  /// Brand glyphs (Google) must keep their original colors.
  final bool tintable;

  String get path => 'assets/icons/$fileName.svg';
}
