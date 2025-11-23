// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:peskaos_front/main.dart';
import 'package:peskaos_front/l10n/app_localizations.dart';
import 'package:peskaos_front/locale_controller.dart';


void main() {
  testWidgets('App shows localized title', (WidgetTester tester) async {
    // Ensure default locale
    LocaleController.localeNotifier.value = const Locale('es');

    await tester.pumpWidget(const EcoMapApp());
    await tester.pumpAndSettle();

  expect(find.text(AppLocalizations.of(tester.element(find.byType(EcoMapApp)))!.appTitle), findsOneWidget);
  });
}
