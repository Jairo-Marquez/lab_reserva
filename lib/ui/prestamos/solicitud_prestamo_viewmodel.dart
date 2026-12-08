import 'package:flutter/foundation.dart';

import '../../core/errores.dart';
import '../../core/validaciones.dart';
import '../../data/models/prestamo.dart';
import '../../data/repositories/catalogo_repository.dart';
import '../../data/repositories/prestamos_repository.dart';

/// Envío de una solicitud de préstamo (estudiante).
class SolicitudPrestamoViewModel extends ChangeNotifier {
  /// [hoy] permite fijar la fecha en las pruebas.
  SolicitudPrestamoViewModel(this._prestamos, this._catalogo, {DateTime? hoy})
    // ignore: prefer_initializing_formals
    : _hoy = hoy;

  final PrestamosRepository _prestamos;
  final CatalogoRepository _catalogo;
  final DateTime? _hoy;

  bool _enviando = false;
  String? _error;

  bool get enviando => _enviando;
  String? get error => _error;
  DateTime get hoy => _hoy ?? DateTime.now();

  /// Valida las fechas, revisa que el equipo esté libre y crea la solicitud.
  /// Devuelve el préstamo creado o null (el motivo queda en [error]).
  Future<Prestamo?> enviar({
    required int equipoId,
    required DateTime? inicio,
    required DateTime? devolucion,
  }) async {
    final invalido = validarFechasPrestamo(inicio, devolucion, hoy: hoy);
    if (invalido != null) {
      _error = invalido;
      notifyListeners();
      return null;
    }
    _enviando = true;
    _error = null;
    notifyListeners();
    try {
      final ocupados = await _catalogo.ocupadosEntre(inicio!, devolucion!);
      if (ocupados.contains(equipoId)) {
        _error = 'El equipo ya está prestado en esas fechas. Elige otras.';
        return null;
      }
      return await _prestamos.solicitar(
        equipoId: equipoId,
        inicio: inicio,
        devolucion: devolucion,
      );
    } catch (error) {
      _error = mensajeDeError(error);
      return null;
    } finally {
      _enviando = false;
      notifyListeners();
    }
  }
}
