import 'package:flutter/material.dart';

class LocaleController {
  static final ValueNotifier<Locale> localeNotifier = ValueNotifier(const Locale('es'));

  static Locale get currentLocale => localeNotifier.value;

  static void changeLocale(Locale locale) {
    localeNotifier.value = locale;
  }
}
