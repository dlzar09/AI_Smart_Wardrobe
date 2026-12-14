import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/constants/storage_keys.dart';
import '../../../../core/error/exceptions.dart';

/// Events as raw JSON records (see `EventModel`). A calendar sync source
/// can sit beside this one later.
abstract class PlannerLocalDataSource {
  List<Map<String, dynamic>> read();

  Future<void> write(List<Map<String, dynamic>> records);
}

class PlannerLocalDataSourceImpl implements PlannerLocalDataSource {
  PlannerLocalDataSourceImpl(this._prefs);

  final SharedPreferences _prefs;

  @override
  List<Map<String, dynamic>> read() {
    final raw = _prefs.getString(StorageKeys.plannerEvents);
    if (raw == null) return [];
    try {
      return [for (final r in jsonDecode(raw) as List) r as Map<String, dynamic>];
    } on Object {
      throw const CacheException('Could not read your plans.');
    }
  }

  @override
  Future<void> write(List<Map<String, dynamic>> records) async {
    if (!await _prefs.setString(StorageKeys.plannerEvents, jsonEncode(records))) {
      throw const CacheException('Could not save your plans.');
    }
  }
}
