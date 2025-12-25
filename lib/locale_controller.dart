import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/utils/logger.dart';

class LocaleController {
  static const String _prefsKey = 'preferred_locale';

  static final ValueNotifier<Locale> localeNotifier = ValueNotifier(const Locale('es'));

  static Locale get currentLocale => localeNotifier.value;

  // Cambia el locale en memoria y lo persiste
  static Future<void> changeLocale(Locale locale) async {
    // Debug log
    try {
      logger.d('LocaleController: changing locale to ${locale.languageCode}');
    } catch (_) {}
    localeNotifier.value = locale;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefsKey, locale.languageCode);
    try {
      logger.d('LocaleController: persisted locale ${locale.languageCode}');
    } catch (_) {}
  }

  // Cargar la preferencia guardada (si existe). Debe llamarse antes de runApp.
  static Future<void> loadLocale() async {
    final prefs = await SharedPreferences.getInstance();
    final code = prefs.getString(_prefsKey);
    if (code != null && code.isNotEmpty) {
      localeNotifier.value = Locale(code);
    }
  }
}
