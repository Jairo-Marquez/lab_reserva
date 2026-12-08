import 'package:supabase_flutter/supabase_flutter.dart';

/// Autenticación con correo y contraseña sobre Supabase Auth.
class AuthService {
  AuthService([SupabaseClient? cliente])
    : _cliente = cliente ?? Supabase.instance.client;

  final SupabaseClient _cliente;

  Stream<AuthState> get cambios => _cliente.auth.onAuthStateChange;

  Session? get sesionActual => _cliente.auth.currentSession;

  Future<void> iniciarSesion({
    required String correo,
    required String contrasena,
  }) async {
    await _cliente.auth.signInWithPassword(
      email: correo.trim(),
      password: contrasena,
    );
  }

  /// Crea la cuenta. El trigger `al_registrar_usuario` crea su perfil con
  /// rol estudiante usando el nombre enviado en los metadatos.
  Future<void> registrarse({
    required String nombre,
    required String correo,
    required String contrasena,
  }) async {
    await _cliente.auth.signUp(
      email: correo.trim(),
      password: contrasena,
      data: {'nombre': nombre.trim()},
    );
  }

  Future<void> cerrarSesion() => _cliente.auth.signOut();
}
