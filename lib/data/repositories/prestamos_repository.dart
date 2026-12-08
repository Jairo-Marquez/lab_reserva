import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/formato.dart';
import '../models/prestamo.dart';

/// Préstamos en Supabase. RLS decide qué ve cada uno: el estudiante solo
/// sus préstamos y el encargado todos; solo el encargado cambia estados.
class PrestamosRepository {
  PrestamosRepository([SupabaseClient? cliente])
    : _cliente = cliente ?? Supabase.instance.client;

  final SupabaseClient _cliente;

  static const _columnas =
      'id, equipo_id, fecha_inicio, fecha_devolucion, estado, '
      'equipos(nombre, codigo), perfiles(nombre)';

  /// Préstamos visibles para el usuario, los más recientes primero.
  Future<List<Prestamo>> listar() async {
    final filas = await _cliente
        .from('prestamos')
        .select(_columnas)
        .order('creado_en', ascending: false);
    return filas.map(Prestamo.fromMap).toList();
  }

  /// Crea una solicitud pendiente a nombre del usuario con sesión.
  Future<Prestamo> solicitar({
    required int equipoId,
    required DateTime inicio,
    required DateTime devolucion,
  }) async {
    final fila = await _cliente
        .from('prestamos')
        .insert({
          'equipo_id': equipoId,
          'fecha_inicio': fechaIso(inicio),
          'fecha_devolucion': fechaIso(devolucion),
        })
        .select(_columnas)
        .single();
    return Prestamo.fromMap(fila);
  }

  /// Cambia el estado (solo el encargado). Si dos préstamos aprobados del
  /// mismo equipo se cruzan, la base responde con el error 23P01.
  Future<Prestamo> cambiarEstado(int id, String estado) async {
    final fila = await _cliente
        .from('prestamos')
        .update({'estado': estado})
        .eq('id', id)
        .select(_columnas)
        .single();
    return Prestamo.fromMap(fila);
  }
}
