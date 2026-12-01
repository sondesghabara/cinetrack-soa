import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Mode clair / sombre (persisté dans SharedPreferences).
final ValueNotifier<ThemeMode> themeNotifier = ValueNotifier(ThemeMode.dark);

Future<void> loadTheme() async {
  final prefs = await SharedPreferences.getInstance();
  themeNotifier.value =
      (prefs.getBool('dark') ?? true) ? ThemeMode.dark : ThemeMode.light;
}

Future<void> toggleTheme() async {
  final dark = themeNotifier.value != ThemeMode.dark;
  themeNotifier.value = dark ? ThemeMode.dark : ThemeMode.light;
  final prefs = await SharedPreferences.getInstance();
  await prefs.setBool('dark', dark);
}
