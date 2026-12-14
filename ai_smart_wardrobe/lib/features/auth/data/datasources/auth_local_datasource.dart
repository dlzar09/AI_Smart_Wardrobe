import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/constants/storage_keys.dart';
import '../../../../core/error/exceptions.dart';
import '../models/user_model.dart';

/// Keeps the signed-in user between launches.
///
/// Note: SharedPreferences is not encrypted. Move the access token to secure
/// storage (Keychain / Keystore) once a real backend issues one.
abstract class AuthLocalDataSource {
  Future<void> cacheUser(UserModel user);

  UserModel? getCachedUser();

  Future<void> clear();

  /// Wipes every stored record (account deletion).
  Future<void> clearEverything();
}

class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  AuthLocalDataSourceImpl(this._prefs);

  final SharedPreferences _prefs;

  @override
  Future<void> cacheUser(UserModel user) async {
    final saved =
        await _prefs.setString(StorageKeys.cachedUser, jsonEncode(user.toJson()));
    if (!saved) throw const CacheException();
  }

  @override
  UserModel? getCachedUser() {
    final raw = _prefs.getString(StorageKeys.cachedUser);
    if (raw == null) return null;
    try {
      return UserModel.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } on FormatException {
      throw const CacheException();
    }
  }

  @override
  Future<void> clear() => _prefs.remove(StorageKeys.cachedUser);

  @override
  Future<void> clearEverything() => _prefs.clear();
}
