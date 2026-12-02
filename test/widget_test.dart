// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:lab_reserva/main.dart';

void main() {
  testWidgets('Counter increments smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MyApp());

    // Verify that our counter starts at 0.
    expect(find.text('0'), findsOneWidget);
    expect(find.text('1'), findsNothing);

    // Tap the '+' icon and trigger a frame.
    await tester.tap(find.byIcon(Icons.add));
    await tester.pump();

    // Verify that our counter has incremented.
    expect(find.text('0'), findsNothing);
    expect(find.text('1'), findsOneWidget);
  });

  testWidgets('La solicitud exige el equipo y ambas fechas', (tester) async {
    await abrirSolicitud(tester);

    await tester.tap(find.text('Revisar solicitud'));
    await tester.pumpAndSettle();

    expect(find.text('Selecciona un equipo.'), findsOneWidget);
    expect(find.text('Selecciona la fecha de inicio.'), findsOneWidget);
    expect(find.text('Selecciona la fecha de devolución.'), findsOneWidget);
    expect(find.text('Solicitud de ejemplo'), findsNothing);
  });

  testWidgets('La devolución puede ser el mismo día del inicio o posterior', (
    tester,
  ) async {
    await abrirSolicitud(tester);
    await tester.tap(find.text('Equipo'));
    await tester.pumpAndSettle();
    expect(find.text('Multímetro digital'), findsOneWidget);
    await tester.tap(find.text('Arduino Uno').last);
    await tester.pumpAndSettle();

    await elegirDia(tester, 'Fecha de inicio', 2);
    await elegirDia(tester, 'Fecha de devolución', 1);
    await tester.tap(find.text('Revisar solicitud'));
    await tester.pumpAndSettle();

    expect(
      find.text('La devolución debe ser el mismo día del inicio o posterior.'),
      findsOneWidget,
    );
    expect(find.text('Solicitud de ejemplo'), findsNothing);

    await elegirDia(tester, 'Fecha de devolución', 2);
    await tester.tap(find.text('Revisar solicitud'));
    await tester.pumpAndSettle();

    final hoy = DateTime.now();
    final mes = hoy.month.toString().padLeft(2, '0');
    expect(find.text('Solicitud de ejemplo'), findsOneWidget);
    expect(find.text('Equipo: Arduino Uno'), findsOneWidget);
    expect(find.text('Inicio: 02/$mes/${hoy.year}'), findsOneWidget);
    expect(find.text('Devolución: 02/$mes/${hoy.year}'), findsOneWidget);

    await elegirDia(tester, 'Fecha de devolución', 3);
    expect(find.text('Solicitud de ejemplo'), findsNothing);
    await tester.tap(find.text('Revisar solicitud'));
    await tester.pumpAndSettle();

    expect(find.text('Devolución: 03/$mes/${hoy.year}'), findsOneWidget);
  });
}

Future<void> abrirSolicitud(WidgetTester tester) async {
  await tester.pumpWidget(const MyApp());
  await tester.tap(find.text('Solicitar préstamo'));
  await tester.pumpAndSettle();
  expect(find.text('Solicitud de préstamo'), findsOneWidget);
}

Future<void> elegirDia(WidgetTester tester, String etiqueta, int dia) async {
  await tester.tap(find.text(etiqueta));
  await tester.pumpAndSettle();
  await tester.tap(find.widgetWithText(InkResponse, '$dia'));
  await tester.tap(find.text('Aceptar'));
  await tester.pumpAndSettle();
}
