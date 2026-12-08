import 'package:flutter_test/flutter_test.dart';
import 'package:lab_reserva/features/auth/login_page.dart';
import 'package:lab_reserva/main.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<void> abrirLogin(WidgetTester tester) =>
      tester.pumpWidget(const LabReservaApp(inicio: LoginPage()));

  testWidgets('El login pide correo y contraseña', (tester) async {
    await abrirLogin(tester);

    await tester.tap(find.text('Ingresar'));
    await tester.pump();

    expect(find.text('Escribe tu correo.'), findsOneWidget);
    expect(find.text('Escribe tu contraseña.'), findsOneWidget);
  });

  testWidgets('El login rechaza un correo mal escrito', (tester) async {
    await abrirLogin(tester);

    await tester.enterText(find.byKey(const Key('campo_correo')), 'jairo@');
    await tester.enterText(find.byKey(const Key('campo_contrasena')), 'x');
    await tester.tap(find.text('Ingresar'));
    await tester.pump();

    expect(find.text('El correo no es válido.'), findsOneWidget);
  });

  testWidgets('El registro pide nombre y 6 caracteres de contraseña', (
    tester,
  ) async {
    await abrirLogin(tester);

    await tester.tap(find.text('¿No tienes cuenta? Regístrate'));
    await tester.pump();
    expect(find.byKey(const Key('campo_nombre')), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('campo_correo')),
      'ana@est.univalle.edu',
    );
    await tester.enterText(find.byKey(const Key('campo_contrasena')), '123');
    await tester.tap(find.text('Crear cuenta'));
    await tester.pump();

    expect(find.text('Escribe tu nombre.'), findsOneWidget);
    expect(find.text('Usa al menos 6 caracteres.'), findsOneWidget);
  });
}
