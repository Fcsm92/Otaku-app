import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class SimpleCache {
  SharedPreferences? _prefs;

  // Conserve la compatibilité avec l'ancien appel init(),
  // mais l'initialisation est désormais paresseuse et sûre.
  Future<void> init() async {
    await _ensureReady();
  }

  Future<void> _ensureReady() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  Future<bool> set(
    String key,
    dynamic value, {
    Duration ttl = const Duration(days: 7),
  }) async {
    await _ensureReady();
    final data = {
      'value': value,
      'expiresAt': DateTime.now().add(ttl).millisecondsSinceEpoch,
    };
    return await _prefs!.setString(key, jsonEncode(data));
  }

  Future<List<dynamic>> get(String key) async {
    try {
      await _ensureReady();
      final jsonString = _prefs!.getString(key);
      if (jsonString == null) return [];

      final data = jsonDecode(jsonString) as Map<String, dynamic>;
      final expiresAt = data['expiresAt'] as int;

      if (DateTime.now().millisecondsSinceEpoch > expiresAt) {
        await _prefs!.remove(key);
        return [];
      }

      return List<dynamic>.from(data['value'] ?? []);
    } catch (e) {
      print("⚠️ Erreur de lecture du cache pour '$key': $e");
      return [];
    }
  }

  Future<dynamic> getValue(String key) async {
    try {
      await _ensureReady();
      final jsonString = _prefs!.getString(key);
      if (jsonString == null) return null;

      final data = jsonDecode(jsonString) as Map<String, dynamic>;
      final expiresAt = data['expiresAt'] as int;

      if (DateTime.now().millisecondsSinceEpoch > expiresAt) {
        await _prefs!.remove(key);
        return null;
      }

      return data['value'];
    } catch (e) {
      print("⚠️ Erreur de lecture du cache pour '$key': $e");
      return null;
    }
  }

  Future<bool> remove(String key) async {
    await _ensureReady();
    return await _prefs!.remove(key);
  }

  Future<bool> clear() async {
    await _ensureReady();
    return await _prefs!.clear();
  }
}
