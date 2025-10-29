import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:peskaos_front/locale_controller.dart';
import 'package:peskaos_front/l10n/app_localizations.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('loadLocale reads stored value', () async {
    SharedPreferences.setMockInitialValues({'preferred_locale': 'ca'});
    await LocaleController.loadLocale();
    expect(LocaleController.currentLocale.languageCode, 'ca');
  });

  test('changeLocale saves preference', () async {
    SharedPreferences.setMockInitialValues({});
    await LocaleController.changeLocale(const Locale('en'));
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('preferred_locale'), 'en');
  });

  testWidgets('UI updates when locale changes', (WidgetTester tester) async {
    // Inicialmente en español
    LocaleController.localeNotifier.value = const Locale('es');

    await tester.pumpWidget(ValueListenableBuilder<Locale>(
      valueListenable: LocaleController.localeNotifier,
      builder: (context, locale, child) {
        return MaterialApp(
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Center(child: Text(AppLocalizations.of(context)!.login)),
        );
      },
    ));

    await tester.pumpAndSettle();
    expect(find.text('Inicia sesión'), findsOneWidget);

    // Cambiar a inglés y verificar que el texto se actualiza
    await LocaleController.changeLocale(const Locale('en'));
    await tester.pump();
    await tester.pumpAndSettle();

    expect(find.text('Log in'), findsOneWidget);
  });
}
