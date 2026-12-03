import 'dart:convert';

import 'package:aves/redesign/camera/camera_metadata.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persists only the last camera metadata set used by the batch editor.
class CameraHistoryStore {
  static const _key = 'aves.camera.history';

  Future<CameraMetadata?> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map) {
        return CameraMetadata.fromJson(decoded.cast<String, dynamic>());
      }
    } catch (_) {
      // ignore malformed history and treat it as empty
    }
    return null;
  }

  Future<void> save(CameraMetadata metadata) async {
    final prefs = await SharedPreferences.getInstance();
    // a single key means previous values are always replaced
    await prefs.setString(_key, jsonEncode(metadata.toJson()));
  }

  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}
