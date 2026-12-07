import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:pethome/core/theme/app_theme.dart';
import 'package:pethome/features/splash/splash_screen.dart';

void main() {
  // Se prueba SplashScreen directo: PethomeApp entra por AuthGate, que
  // necesita Firebase inicializado y no existe en las pruebas.
  testWidgets('Muestra la pantalla de bienvenida', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(theme: buildPethomeTheme(), home: const SplashScreen()),
    );

    expect(find.text('PETHOME'), findsOneWidget);
    expect(find.text('Comenzar'), findsOneWidget);
  });
}
