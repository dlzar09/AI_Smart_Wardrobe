import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/storage_keys.dart';
import '../../../../core/error/exceptions.dart';
import '../models/setup_options_model.dart';
import '../models/style_preferences_model.dart';

abstract class SetupLocalDataSource {
  List<StyleOptionModel> getStyles();

  List<ColorOptionModel> getColors();

  List<String> getAvoidColors();

  Future<void> savePreferences(StylePreferencesModel preferences);

  /// Saved choices, or empty preferences if setup was skipped.
  StylePreferencesModel getPreferences();

  bool isSetupCompleted();
}

class SetupLocalDataSourceImpl implements SetupLocalDataSource {
  SetupLocalDataSourceImpl(this._prefs);

  final SharedPreferences _prefs;

  static const _styles = [
    StyleOptionModel(
      id: 'minimal',
      title: 'Minimal',
      subtitle: 'Clean lines, quiet neutrals',
      imagePath: AppAssets.styleMinimal,
    ),
    StyleOptionModel(
      id: 'classic',
      title: 'Classic',
      subtitle: 'Timeless tailoring & trench coats',
      imagePath: AppAssets.styleClassic,
    ),
    StyleOptionModel(
      id: 'romantic',
      title: 'Romantic',
      subtitle: 'Soft prints, florals and flow',
      imagePath: AppAssets.styleRomantic,
    ),
    StyleOptionModel(
      id: 'edgy',
      title: 'Edgy',
      subtitle: 'Leather, black, sharp contrast',
      imagePath: AppAssets.styleEdgy,
    ),
    StyleOptionModel(
      id: 'business',
      title: 'Business',
      subtitle: 'Polished, structured, modern',
      imagePath: AppAssets.styleBusiness,
    ),
    StyleOptionModel(
      id: 'evening',
      title: 'Evening',
      subtitle: 'Satin, color, statement pieces',
      imagePath: AppAssets.styleEvening,
    ),
  ];

  // Swatch values exported from the Figma "Color Swatch" instances.
  static const _colors = [
    ColorOptionModel(id: 'black', name: 'Black', argb: 0xFF1C1A18),
    ColorOptionModel(id: 'white', name: 'White', argb: 0xFFFFFFFF),
    ColorOptionModel(id: 'ivory', name: 'Ivory', argb: 0xFFF2EBDB),
    ColorOptionModel(id: 'camel', name: 'Camel', argb: 0xFFC29A6B),
    ColorOptionModel(id: 'navy', name: 'Navy', argb: 0xFF23304A),
    ColorOptionModel(id: 'charcoal', name: 'Charcoal', argb: 0xFF4A4846),
    ColorOptionModel(id: 'olive', name: 'Olive', argb: 0xFF6B6B3A),
    ColorOptionModel(id: 'sage', name: 'Sage', argb: 0xFF9CAF88),
    ColorOptionModel(id: 'terracotta', name: 'Terracotta', argb: 0xFFC0643F),
    ColorOptionModel(id: 'burgundy', name: 'Burgundy', argb: 0xFF6E1F2B),
    ColorOptionModel(id: 'emerald', name: 'Emerald', argb: 0xFF1F5E47),
    ColorOptionModel(id: 'blush', name: 'Blush', argb: 0xFFE8C4B8),
  ];

  static const _avoidColors = [
    'Neon',
    'Mustard',
    'Bright orange',
    'Lime',
    'Hot pink',
  ];

  @override
  List<StyleOptionModel> getStyles() => _styles;

  @override
  List<ColorOptionModel> getColors() => _colors;

  @override
  List<String> getAvoidColors() => _avoidColors;

  @override
  Future<void> savePreferences(StylePreferencesModel preferences) async {
    final saved = await _prefs.setString(
          StorageKeys.stylePreferences,
          jsonEncode(preferences.toJson()),
        ) &&
        await _prefs.setBool(StorageKeys.setupCompleted, true);
    if (!saved) throw const CacheException();
  }

  @override
  StylePreferencesModel getPreferences() {
    final raw = _prefs.getString(StorageKeys.stylePreferences);
    if (raw == null) return const StylePreferencesModel();
    try {
      return StylePreferencesModel.fromJson(
        jsonDecode(raw) as Map<String, dynamic>,
      );
    } on Object {
      throw const CacheException();
    }
  }

  @override
  bool isSetupCompleted() => _prefs.getBool(StorageKeys.setupCompleted) ?? false;
}
