import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/constants/storage_keys.dart';
import '../../../../core/error/exceptions.dart';

/// Saved outfits and history as raw JSON records; outfits reference wardrobe
/// pieces by id (see `OutfitModel`).
abstract class FavoritesLocalDataSource {
  List<Map<String, dynamic>> readSaved();

  Future<void> writeSaved(List<Map<String, dynamic>> records);

  List<Map<String, dynamic>> readHistory();

  Future<void> writeHistory(List<Map<String, dynamic>> records);
}

class FavoritesLocalDataSourceImpl implements FavoritesLocalDataSource {
  FavoritesLocalDataSourceImpl(this._prefs);

  final SharedPreferences _prefs;

  List<Map<String, dynamic>> _read(String key) {
    final raw = _prefs.getString(key);
    if (raw == null) return [];
    try {
      return [for (final r in jsonDecode(raw) as List) r as Map<String, dynamic>];
    } on Object {
      throw const CacheException('Could not read your saved outfits.');
    }
  }

  Future<void> _write(String key, List<Map<String, dynamic>> records) async {
    if (!await _prefs.setString(key, jsonEncode(records))) {
      throw const CacheException('Could not save your outfits.');
    }
  }

  @override
  List<Map<String, dynamic>> readSaved() => _read(StorageKeys.savedOutfits);

  @override
  Future<void> writeSaved(List<Map<String, dynamic>> records) =>
      _write(StorageKeys.savedOutfits, records);

  @override
  List<Map<String, dynamic>> readHistory() => _read(StorageKeys.outfitHistory);

  @override
  Future<void> writeHistory(List<Map<String, dynamic>> records) =>
      _write(StorageKeys.outfitHistory, records);
}
