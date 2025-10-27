import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:peskaos_front/locale_controller.dart';
import 'package:peskaos_front/l10n/app_localizations.dart';
import 'package:peskaos_front/localization_helper.dart';

void main() {
  setUp(() async {
    // Ensure shared_preferences uses an in-memory mock for tests
    SharedPreferences.setMockInitialValues({});
    // Reset localeNotifier to default before each test
    LocaleController.localeNotifier.value = const Locale('es');
  });

  testWidgets('LocaleController persists selected locale', (tester) async {
    // Start clean
    final prefs1 = await SharedPreferences.getInstance();
    expect(prefs1.getString('preferred_locale'), isNull);

    // Change locale to English and check persistence
    await LocaleController.changeLocale(const Locale('en'));
    final prefs2 = await SharedPreferences.getInstance();
    expect(prefs2.getString('preferred_locale'), 'en');
    expect(LocaleController.currentLocale.languageCode, 'en');

    // Simulate reload: set notifier to different value then load from prefs
    LocaleController.localeNotifier.value = const Locale('ca');
    await LocaleController.loadLocale();
    expect(LocaleController.currentLocale.languageCode, 'en');
  });

  testWidgets('AppLocalizations returns correct translations per locale', (tester) async {
    // Spanish locale
    await tester.pumpWidget(MaterialApp(
      locale: const Locale('es'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(builder: (context) {
        final loc = AppLocalizations.of(context)!;
        expect(loc.login, 'Inicia sesión');
        expect(loc.ecotraderTitle, 'EcoTrader');
        return const SizedBox.shrink();
      }),
    ));

    // English locale
    await tester.pumpWidget(MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(builder: (context) {
        final loc = AppLocalizations.of(context)!;
        expect(loc.login, 'Log in');
        expect(loc.ecotraderTitle, 'EcoTrader');
        return const SizedBox.shrink();
      }),
    ));
  });

  testWidgets('translateKey helper maps dynamic keys to localized strings', (tester) async {
    // English mapping
    await tester.pumpWidget(MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(builder: (context) {
        expect(translateKey(context, 'product_plastico'), 'Plastic');
        expect(translateKey(context, 'site_contenedor'), 'Container');
        return const SizedBox.shrink();
      }),
    ));

    // Spanish mapping
    await tester.pumpWidget(MaterialApp(
      locale: const Locale('es'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(builder: (context) {
        expect(translateKey(context, 'product_plastico'), 'Plástico');
        expect(translateKey(context, 'site_contenedor'), 'Contenedor');
        return const SizedBox.shrink();
      }),
    ));
  });
}
