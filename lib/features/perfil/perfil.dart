import 'package:supabase_flutter/supabase_flutter.dart';

class Perfil {
  const Perfil({required this.id, required this.nombre, required this.rol});

  factory Perfil.fromMap(Map<String, dynamic> fila) => Perfil(
    id: fila['id'] as String,
    nombre: fila['nombre'] as String,
    rol: fila['rol'] as String,
  );

  final String id;
  final String nombre;

  /// 'estudiante' o 'encargado'.
  final String rol;

  bool get esEncargado => rol == 'encargado';

  String get rolLegible => esEncargado ? 'Encargado' : 'Estudiante';
}

class PerfilRepository {
  PerfilRepository([SupabaseClient? cliente])
    : _cliente = cliente ?? Supabase.instance.client;

  final SupabaseClient _cliente;

  /// Perfil del usuario con sesión iniciada (tabla `perfiles`).
  Future<Perfil> obtenerActual() async {
    final usuario = _cliente.auth.currentUser;
    if (usuario == null) throw const AuthException('No hay sesión iniciada.');
    final fila = await _cliente
        .from('perfiles')
        .select('id, nombre, rol')
        .eq('id', usuario.id)
        .single();
    return Perfil.fromMap(fila);
  }
}
