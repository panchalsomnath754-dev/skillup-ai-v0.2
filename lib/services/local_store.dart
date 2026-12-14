import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../app_state.dart';

/// Saves the whole app state on the device.
/// Used in local mode (no Firebase configured) and as an offline cache.
class LocalStore {
  static const _key = 'skillup_state_v1';

  static Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_key);
      if (raw == null || raw.isEmpty) return;
      final map = jsonDecode(raw);
      if (map is Map<String, dynamic>) {
        AppState.instance.hydrate(map);
      }
    } catch (e) {
      debugPrint('LocalStore load failed: $e');
    }
  }

  static Future<void> save() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_key, jsonEncode(AppState.instance.toMap()));
    } catch (e) {
      debugPrint('LocalStore save failed: $e');
    }
  }

  static Future<void> clear() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_key);
    } catch (e) {
      debugPrint('LocalStore clear failed: $e');
    }
  }
}
