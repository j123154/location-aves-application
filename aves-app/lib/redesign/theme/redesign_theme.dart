// ignore_for_file: prefer_const_constructors, prefer_const_literals_to_create_immutables
import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum RedesignThemeMode { light, sky, dark }

class const RedesignPalette({
  required final Color bg,
  required final Color surface,
  required final Color surface2,
  required final Color text,
  required final Color muted,
  required final Color faint,
  required final Color line,
  required final Color accent,
  required final Color accentSoft,
  required final Color action,
  required final Color onAction,
}) {
  static const light = RedesignPalette(
    bg: Color(0xFFFAFAF9),
    surface: Color(0xFFFFFFFF),
    surface2: Color(0xFFF4F4F2),
    text: Color(0xFF18181B),
    muted: Color(0xFF6B6B73),
    faint: Color(0xFF97979F),
    line: Color(0xFFE4E4E7),
    accent: Color(0xFF2563EB),
    accentSoft: Color(0xFFEEF4FF),
    action: Color(0xFF18181B),
    onAction: Color(0xFFFFFFFF),
  );

  static const sky = RedesignPalette(
    bg: Color(0xFFEAF5FC),
    surface: Color(0xFFFFFFFF),
    surface2: Color(0xFFDDEFF9),
    text: Color(0xFF0D2A3B),
    muted: Color(0xFF506879),
    faint: Color(0xFF7C9AAD),
    line: Color(0xFFCFE3F0),
    accent: Color(0xFF2563EB),
    accentSoft: Color(0xFFDCEBFF),
    action: Color(0xFF0D2A3B),
    onAction: Color(0xFFFFFFFF),
  );

  static const dark = RedesignPalette(
    bg: Color(0xFF0C0D10),
    surface: Color(0xFF17181C),
    surface2: Color(0xFF202127),
    text: Color(0xFFF4F4F5),
    muted: Color(0xFFA1A1AA),
    faint: Color(0xFF71717A),
    line: Color(0xFF2A2B31),
    accent: Color(0xFF3B82F6),
    accentSoft: Color(0xFF1E3A5F),
    action: Color(0xFFF4F4F5),
    onAction: Color(0xFF18181B),
  );
}

class RedesignTheme {
  static const _prefKey = 'aves.redesign.theme';

  static final mode = ValueNotifier(RedesignThemeMode.light);

  static RedesignPalette get palette => switch (mode.value) {
        RedesignThemeMode.light => RedesignPalette.light,
        RedesignThemeMode.sky => RedesignPalette.sky,
        RedesignThemeMode.dark => RedesignPalette.dark,
      };

  static Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final value = prefs.getString(_prefKey);
      if (value != null) {
        mode.value = RedesignThemeMode.values.firstWhere(
          (v) => v.name == value,
          orElse: () => RedesignThemeMode.light,
        );
      }
    } catch (_) {
      // keep the default light palette
    }
  }

  static void set(RedesignThemeMode value) {
    if (mode.value == value) return;
    mode.value = value;
    unawaited(_save(value));
  }

  static Future<void> _save(RedesignThemeMode value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefKey, value.name);
    } catch (_) {
      // persist best effort
    }
  }
}
