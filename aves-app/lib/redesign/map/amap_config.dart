import 'package:shared_preferences/shared_preferences.dart';

class const AmapConfig({
  required final String key,
  required final String jscode,
}) {
  static const _keyPref = 'aves.amap.key';
  static const _jscodePref = 'aves.amap.jscode';

  bool get isComplete => key.trim().length == 32 && jscode.trim().length == 32;

  static Future<AmapConfig?> load() async {
    final prefs = await SharedPreferences.getInstance();
    final key = prefs.getString(_keyPref) ?? '';
    final jscode = prefs.getString(_jscodePref) ?? '';
    if (key.isEmpty && jscode.isEmpty) return null;
    return AmapConfig(key: key, jscode: jscode);
  }

  Future<void> save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyPref, key.trim());
    await prefs.setString(_jscodePref, jscode.trim());
  }

  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyPref);
    await prefs.remove(_jscodePref);
  }
}
