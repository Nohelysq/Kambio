import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:calculadora_cambio/main.dart';
import 'package:calculadora_cambio/widgets/dialogo_tasa_manual.dart';

void main() {
  testWidgets('CalculadoraCambioApp renderiza y calcula correctamente',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({'onboarding_completado_v1': true});

    await tester.pumpWidget(const CalculadoraCambioApp());
    await tester.pumpAndSettle();

    expect(find.text('USD'), findsOneWidget);
    expect(find.text('BS.'), findsOneWidget);
    expect(find.text('Calculando en Dólares (\$)'), findsOneWidget);

    await tester.tap(find.text('1'));
    await tester.tap(find.text('2'));
    await tester.tap(find.text('+'));
    await tester.tap(find.text('3'));
    await tester.tap(find.text('='));
    await tester.pump();

    expect(find.text('\$ 15,00'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.swap_horiz_rounded));
    await tester.pump();

    expect(find.text('Calculando en Bolívares (Bs.)'), findsOneWidget);
  });

  testWidgets('Stepper de bienvenida aparece solo la primera vez',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(const CalculadoraCambioApp());
    await tester.pumpAndSettle();

    expect(find.text('Paso 1 de 5'), findsOneWidget);
    expect(find.text('Tasas de cambio'), findsOneWidget);

    for (var i = 0; i < 4; i++) {
      await tester.tap(find.text('Siguiente'));
      await tester.pumpAndSettle();
    }

    expect(find.text('Paso 5 de 5'), findsOneWidget);
    expect(find.text('¡Entendido!'), findsOneWidget);

    await tester.tap(find.text('¡Entendido!'));
    await tester.pumpAndSettle();

    expect(find.text('Paso 5 de 5'), findsNothing);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('onboarding_completado_v1'), isTrue);
  });

  testWidgets('DialogoTasaManual valida y aplica tasa sin errores',
      (WidgetTester tester) async {
    double? resultado;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () async {
                resultado = await showDialog<double>(
                  context: context,
                  builder: (_) => const DialogoTasaManual(tasaInicial: 50.0),
                );
              },
              child: const Text('Abrir'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Abrir'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), '0');
    await tester.tap(find.text('Aplicar'));
    await tester.pump();
    expect(find.text('Ingresa un monto válido mayor a 0'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '55,50');
    await tester.tap(find.text('Aplicar'));
    await tester.pumpAndSettle();

    expect(resultado, 55.5);
  });

  testWidgets('Sin desbordamientos en pantalla pequeña (320x568)',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(const CalculadoraCambioApp());
    await tester.pumpAndSettle();

    for (var i = 0; i < 4; i++) {
      await tester.tap(find.text('Siguiente'));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.text('¡Entendido!'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('BCV'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Fijar tasa manual'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).last, '1234,56');
    await tester.tap(find.text('Aplicar'));
    await tester.pumpAndSettle();

    expect(find.text('Manual'), findsOneWidget);
    expect(find.text('Bs. 1.234,56'), findsOneWidget);
  });
}
