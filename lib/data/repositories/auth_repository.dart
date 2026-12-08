import 'package:supabase_flutter/supabase_flutter.dart';

/// Autenticación con correo y contraseña.
/// Las vistas y los ViewModels dependen de esta interfaz, no de Supabase,
/// así las pruebas pueden usar una implementación falsa.
abstract interface class AuthRepository {
  /// Emite cada vez que se inicia o se cierra sesión.
  Stream<void> get cambios;

  /// Id del usuario con sesión iniciada, o null.
  String? get usuarioId;

  Future<void> iniciarSesion({
    required String correo,
    required String contrasena,
  });

  Future<void> registrarse({
    required String nombre,
    required String correo,
    required String contrasena,
  });

  Future<void> cerrarSesion();
}

/// Implementación con Supabase Auth. La sesión queda guardada en el
/// dispositivo, así que al reabrir la app el usuario sigue conectado.
class SupabaseAuthRepository implements AuthRepository {
  SupabaseAuthRepository([SupabaseClient? cliente])
    : _cliente = cliente ?? Supabase.instance.client;

  final SupabaseClient _cliente;

  @override
  Stream<void> get cambios => _cliente.auth.onAuthStateChange;

  @override
  String? get usuarioId => _cliente.auth.currentUser?.id;

  @override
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
  @override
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

  @override
  Future<void> cerrarSesion() => _cliente.auth.signOut();
}
