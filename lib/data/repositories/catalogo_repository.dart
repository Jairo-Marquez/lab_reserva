import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/formato.dart';
import '../models/equipo.dart';

/// Lectura y escritura del catálogo en Supabase.
/// Los permisos los controla RLS: solo el encargado puede escribir.
class CatalogoRepository {
  CatalogoRepository([SupabaseClient? cliente])
    : _cliente = cliente ?? Supabase.instance.client;

  final SupabaseClient _cliente;

  Future<List<Equipo>> listar() async {
    final filas = await _cliente.from('equipos').select().order('nombre');
    return filas.map(Equipo.fromMap).toList();
  }

  /// Ids de los equipos con un préstamo aprobado o entregado que se cruza
  /// con el rango [desde, hasta] (función `equipos_ocupados`).
  Future<Set<int>> ocupadosEntre(DateTime desde, DateTime hasta) async {
    final resultado = await _cliente.rpc<List<dynamic>>(
      'equipos_ocupados',
      params: {'desde': fechaIso(desde), 'hasta': fechaIso(hasta)},
    );
    return {for (final id in resultado) (id as num).toInt()};
  }

  Future<Equipo> guardar(Equipo equipo) async {
    final consulta = equipo.id == null
        ? _cliente.from('equipos').insert(equipo.toMap())
        : _cliente.from('equipos').update(equipo.toMap()).eq('id', equipo.id!);
    // select() devuelve la fila guardada; si RLS la bloquea, falla aquí.
    final fila = await consulta.select().single();
    return Equipo.fromMap(fila);
  }

  Future<void> eliminar(int id) async {
    final borradas = await _cliente
        .from('equipos')
        .delete()
        .eq('id', id)
        .select('id');
    if (borradas.isEmpty) {
      throw const PostgrestException(
        message: 'No se pudo eliminar el equipo.',
        code: '42501',
      );
    }
  }
}
