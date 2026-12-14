import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/constants/storage_keys.dart';
import '../../../../core/error/exceptions.dart';

abstract class ProfileSettingsLocalDataSource {
  Map<String, dynamic>? read(String key);

  Future<void> write(String key, Map<String, dynamic> value);

  /// Every stored value except secrets, for "Export my data".
  Map<String, Object?> dump();
}

class ProfileSettingsLocalDataSourceImpl implements ProfileSettingsLocalDataSource {
  ProfileSettingsLocalDataSourceImpl(this._prefs);

  final SharedPreferences _prefs;

  @override
  Map<String, dynamic>? read(String key) {
    final raw = _prefs.getString(key);
    if (raw == null) return null;
    try {
      return jsonDecode(raw) as Map<String, dynamic>;
    } on Object {
      throw const CacheException('Could not read your settings.');
    }
  }

  @override
  Future<void> write(String key, Map<String, dynamic> value) async {
    if (!await _prefs.setString(key, jsonEncode(value))) {
      throw const CacheException('Could not save your settings.');
    }
  }

  @override
  Map<String, Object?> dump() {
    final out = <String, Object?>{};
    for (final key in _prefs.getKeys()) {
      final value = _prefs.get(key);
      Object? decoded = value;
      if (value is String) {
        try {
          decoded = jsonDecode(value);
        } on FormatException {
          decoded = value;
        }
      }
      if (key == StorageKeys.cachedUser && decoded is Map) {
        decoded = {...decoded}..remove('access_token');
      }
      out[key] = decoded;
    }
    return out;
  }
}
