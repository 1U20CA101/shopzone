import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Provides the [SharedPreferences] instance loaded in `main()`.
///
/// Must be overridden in the root `ProviderScope`.
final sharedPreferencesProvider = Provider<SharedPreferences>((Ref ref) {
  throw UnimplementedError(
    'sharedPreferencesProvider must be overridden in ProviderScope.',
  );
});

/// Reusable local storage service injected into feature repositories.
final storageServiceProvider = Provider<StorageService>((Ref ref) {
  return StorageService(ref.watch(sharedPreferencesProvider));
});

/// Typed wrapper around [SharedPreferences].
///
/// Repositories depend on this service instead of touching platform storage
/// directly, which keeps persistence testable and easy to swap later.
class StorageService {
  const StorageService(this._preferences);

  final SharedPreferences _preferences;

  String? getString(String key) => _preferences.getString(key);

  Future<bool> setString(String key, String value) =>
      _preferences.setString(key, value);

  bool? getBool(String key) => _preferences.getBool(key);

  Future<bool> setBool(String key, bool value) =>
      _preferences.setBool(key, value);

  int? getInt(String key) => _preferences.getInt(key);

  Future<bool> setInt(String key, int value) => _preferences.setInt(key, value);

  double? getDouble(String key) => _preferences.getDouble(key);

  Future<bool> setDouble(String key, double value) =>
      _preferences.setDouble(key, value);

  List<String>? getStringList(String key) => _preferences.getStringList(key);

  Future<bool> setStringList(String key, List<String> value) =>
      _preferences.setStringList(key, value);

  bool containsKey(String key) => _preferences.containsKey(key);

  Future<bool> remove(String key) => _preferences.remove(key);

  /// Reads a JSON object stored under [key]. Returns `null` when missing or
  /// malformed so corrupted local data never crashes the app.
  Map<String, Object?>? getJsonMap(String key) {
    final String? raw = _preferences.getString(key);
    if (raw == null || raw.isEmpty) return null;
    try {
      final Object? decoded = jsonDecode(raw);
      return decoded is Map<String, Object?> ? decoded : null;
    } on FormatException {
      return null;
    }
  }

  /// Reads a JSON array stored under [key]. Returns `null` when missing or
  /// malformed.
  List<Object?>? getJsonList(String key) {
    final String? raw = _preferences.getString(key);
    if (raw == null || raw.isEmpty) return null;
    try {
      final Object? decoded = jsonDecode(raw);
      return decoded is List<Object?> ? decoded : null;
    } on FormatException {
      return null;
    }
  }

  /// Encodes [value] as JSON and stores it under [key].
  Future<bool> setJson(String key, Object? value) =>
      _preferences.setString(key, jsonEncode(value));
}
