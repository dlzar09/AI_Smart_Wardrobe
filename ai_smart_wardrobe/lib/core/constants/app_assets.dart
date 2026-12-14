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
  static const String topBreton = 'assets/images/wardrobe/top_breton.png';
  static const String jeansIndigo = 'assets/images/wardrobe/jeans_indigo.png';
  static const String bagTan = 'assets/images/wardrobe/bag_tan.png';
  static const String watchGold = 'assets/images/wardrobe/watch_gold.png';
  static const String heelsBlack = 'assets/images/wardrobe/heels_black.png';
  static const String trousersCharcoal =
      'assets/images/wardrobe/trousers_charcoal.png';

  static const String beltBlack =
      'assets/images/wardrobe/belt_black.png';
  static const String bootsTan =
      'assets/images/wardrobe/boots_tan.png';
  static const String dressBlackWrap =
      'assets/images/wardrobe/dress_black_wrap.png';
  static const String earringsGold =
      'assets/images/wardrobe/earrings_gold.png';
  static const String loafersBlack =
      'assets/images/wardrobe/loafers_black.png';
  static const String rawUploadSweater =
      'assets/images/wardrobe/raw_upload_sweater.png';
  static const String shirtSilkIvory =
      'assets/images/wardrobe/shirt_silk_ivory.png';
  static const String skirtSatinBlack =
      'assets/images/wardrobe/skirt_satin_black.png';
  static const String sunglassesTortoise =
      'assets/images/wardrobe/sunglasses_tortoise.png';
  static const String topBlackKnit =
      'assets/images/wardrobe/top_black_knit.png';
  static const String trousersSand =
      'assets/images/wardrobe/trousers_sand.png';

  // Profile
  static const String avatarSara = 'assets/images/profile/avatar_sara.png';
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
  home('home'),
  shirt('shirt'),
  sparklesNav('sparkles_nav'),
  calendar('calendar'),
  chevronRight('chevron_right'),
  bell('bell'),
  search('search'),
  sliders('sliders'),
  plus('plus'),
  heart('heart'),
  heartFilled('heart_filled'),
  close('x'),
  more('more'),
  mic('mic'),
  pencil('pencil'),
  trash('trash'),
  refresh('refresh'),
  tag('tag'),
  scan('scan'),
  zap('zap'),
  layers('layers'),
  alert('alert'),
  flipCamera('flip_camera'),
  palette('palette'),
  crop('crop'),
  coffee('coffee'),
  wine('wine'),
  briefcase('briefcase'),
  gem('gem'),
  graduation('graduation'),
  utensils('utensils'),
  party('party'),
  sun('sun'),
  moon('moon'),
  cloudRain('cloud_rain'),
  history('history'),
  share('share'),
  swap('swap'),
  trending('trending'),
  list('list'),
  info('info'),
  settings('settings'),
  logOut('log_out'),
  message('message'),
  upload('upload'),
  ruler('ruler'),
  arrowUp('arrow_up'),
  repeat('repeat'),
  apple('apple', tintable: false),
  google('google', tintable: false);

  const AppIcons(this.fileName, {this.tintable = true});

  final String fileName;

  /// Brand glyphs (Google) must keep their original colors.
  final bool tintable;

  String get path => 'assets/icons/$fileName.svg';
}
