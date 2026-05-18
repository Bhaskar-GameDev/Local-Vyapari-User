import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

abstract class LocalCacheStore {
  Map<String, dynamic>? readJson(String key);
  List<String> readStringList(String key);
  Future<void> writeJson(String key, Map<String, dynamic> value);
  Future<void> writeStringList(String key, List<String> value);
  Future<void> remove(String key);
}

class SharedPreferencesCacheStore implements LocalCacheStore {
  SharedPreferencesCacheStore(this._preferences);

  final SharedPreferences _preferences;

  @override
  Map<String, dynamic>? readJson(String key) {
    final value = _preferences.getString(key);
    if (value == null || value.isEmpty) {
      return null;
    }

    return jsonDecode(value) as Map<String, dynamic>;
  }

  @override
  List<String> readStringList(String key) {
    return _preferences.getStringList(key) ?? const <String>[];
  }

  @override
  Future<void> remove(String key) async {
    await _preferences.remove(key);
  }

  @override
  Future<void> writeJson(String key, Map<String, dynamic> value) async {
    await _preferences.setString(key, jsonEncode(value));
  }

  @override
  Future<void> writeStringList(String key, List<String> value) async {
    await _preferences.setStringList(key, value);
  }
}

