import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/perfil.dart';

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
