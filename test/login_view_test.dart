import 'package:flutter_test/flutter_test.dart';
import 'package:lab_reserva/data/repositories/auth_repository.dart';
import 'package:lab_reserva/ui/auth/login_view.dart';
import 'package:lab_reserva/ui/auth/login_viewmodel.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// Repositorio falso: no llama a Supabase y guarda lo que recibió.
class AuthFalso implements AuthRepository {
  String? correoRecibido;
  Object? errorAlEntrar;

  @override
  Stream<void> get cambios => const Stream.empty();

  @override
  String? get usuarioId => null;

  @override
  Future<void> iniciarSesion({
    required String correo,
    required String contrasena,
  }) async {
    correoRecibido = correo;
    final error = errorAlEntrar;
    if (error != null) throw error;
  }

  @override
  Future<void> registrarse({
    required String nombre,
    required String correo,
    required String contrasena,
  }) async {
    correoRecibido = correo;
  }

  @override
  Future<void> cerrarSesion() async {}
}

void main() {
  Future<AuthFalso> abrirLogin(WidgetTester tester) async {
    final auth = AuthFalso();
    await tester.pumpWidget(
      MaterialApp(
        home: ChangeNotifierProvider(
          create: (_) => LoginViewModel(auth),
          child: const LoginView(),
        ),
      ),
    );
    return auth;
  }

  testWidgets('El login pide correo y contraseña', (tester) async {
    final auth = await abrirLogin(tester);

    await tester.tap(find.text('Ingresar'));
    await tester.pump();

    expect(find.text('Escribe tu correo.'), findsOneWidget);
    expect(find.text('Escribe tu contraseña.'), findsOneWidget);
    expect(auth.correoRecibido, isNull);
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

  testWidgets('Un correo válido llega al repositorio de autenticación', (
    tester,
  ) async {
    final auth = await abrirLogin(tester);

    await tester.enterText(
      find.byKey(const Key('campo_correo')),
      ' ana@est.univalle.edu ',
    );
    await tester.enterText(
      find.byKey(const Key('campo_contrasena')),
      'secreto1',
    );
    await tester.tap(find.text('Ingresar'));
    await tester.pumpAndSettle();

    expect(auth.correoRecibido, ' ana@est.univalle.edu ');
  });

  testWidgets('Un fallo al entrar se muestra con un mensaje comprensible', (
    tester,
  ) async {
    final auth = await abrirLogin(tester);
    auth.errorAlEntrar = Exception('sin red');

    await tester.enterText(
      find.byKey(const Key('campo_correo')),
      'ana@est.univalle.edu',
    );
    await tester.enterText(
      find.byKey(const Key('campo_contrasena')),
      'secreto1',
    );
    await tester.tap(find.text('Ingresar'));
    await tester.pumpAndSettle();

    expect(find.text('Ocurrió un error inesperado.'), findsOneWidget);
  });
}
