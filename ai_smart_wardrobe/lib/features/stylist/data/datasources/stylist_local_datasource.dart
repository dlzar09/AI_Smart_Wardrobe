import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/constants/storage_keys.dart';
import '../../../../core/error/exceptions.dart';

/// Conversations as raw JSON records (see `StylistRepositoryImpl`).
abstract class StylistLocalDataSource {
  List<Map<String, dynamic>> read();

  Future<void> write(List<Map<String, dynamic>> records);
}

class StylistLocalDataSourceImpl implements StylistLocalDataSource {
  StylistLocalDataSourceImpl(this._prefs);

  final SharedPreferences _prefs;

  @override
  List<Map<String, dynamic>> read() {
    final raw = _prefs.getString(StorageKeys.conversations);
    if (raw == null) return [];
    try {
      return [for (final r in jsonDecode(raw) as List) r as Map<String, dynamic>];
    } on Object {
      throw const CacheException('Could not read your conversations.');
    }
  }

  @override
  Future<void> write(List<Map<String, dynamic>> records) async {
    if (!await _prefs.setString(StorageKeys.conversations, jsonEncode(records))) {
      throw const CacheException('Could not save the conversation.');
    }
  }
}
