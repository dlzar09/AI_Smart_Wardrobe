import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/storage_keys.dart';
import '../../../../core/error/exceptions.dart';
import '../models/onboarding_page_model.dart';

abstract class OnboardingLocalDataSource {
  List<OnboardingPageModel> getPages();

  bool isOnboardingCompleted();

  Future<void> setOnboardingCompleted();
}

class OnboardingLocalDataSourceImpl implements OnboardingLocalDataSource {
  OnboardingLocalDataSourceImpl(this._prefs);

  final SharedPreferences _prefs;

  static const _pages = [
    OnboardingPageModel(
      overline: '01 / 03 · Your wardrobe, digitised',
      title: 'Everything you own, beautifully organised',
      description:
          'Snap a photo and AI tags each piece by category, color, fabric and '
          'season — no typing required.',
      imagePath: AppAssets.onboardingDigitise,
    ),
    OnboardingPageModel(
      overline: '02 / 03 · Outfits in seconds',
      title: 'Complete looks from your own closet',
      description:
          'Tell us the occasion. We combine pieces you already own into '
          'outfits that genuinely work together.',
      imagePath: AppAssets.onboardingOutfits,
    ),
    OnboardingPageModel(
      overline: '03 / 03 · Weather & plans aware',
      title: 'Dressed for the day ahead',
      description:
          'Recommendations adapt to the forecast, your calendar and your '
          'style — and always explain why.',
      imagePath: AppAssets.onboardingContext,
      showSkip: false,
    ),
  ];

  @override
  List<OnboardingPageModel> getPages() => _pages;

  @override
  bool isOnboardingCompleted() =>
      _prefs.getBool(StorageKeys.onboardingCompleted) ?? false;

  @override
  Future<void> setOnboardingCompleted() async {
    final saved = await _prefs.setBool(StorageKeys.onboardingCompleted, true);
    if (!saved) throw const CacheException();
  }
}
