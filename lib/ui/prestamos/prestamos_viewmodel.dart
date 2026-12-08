import 'package:flutter/foundation.dart';

import '../../core/errores.dart';
import '../../data/models/prestamo.dart';
import '../../data/repositories/prestamos_repository.dart';

/// Filtros de la lista de préstamos.
enum FiltroPrestamos { pendientes, activos, historial }

/// Préstamos del usuario (estudiante) o de todos (encargado).
class PrestamosViewModel extends ChangeNotifier {
  PrestamosViewModel(this._repositorio);

  final PrestamosRepository _repositorio;

  List<Prestamo> _prestamos = const [];
  FiltroPrestamos _filtro = FiltroPrestamos.pendientes;
  bool _cargando = false;
  bool _cargado = false;
  String? _error;
  String? _usuario;

  /// Préstamo que se está actualizando, para deshabilitar sus botones.
  int? _actualizando;

  List<Prestamo> get prestamos => _prestamos;
  FiltroPrestamos get filtro => _filtro;
  bool get cargando => _cargando;
  bool get cargado => _cargado;
  String? get error => _error;
  bool actualizando(Prestamo prestamo) => _actualizando == prestamo.id;

  List<Prestamo> get visibles => filtrarPrestamos(_prestamos, _filtro);

  int cuantos(FiltroPrestamos filtro) =>
      filtrarPrestamos(_prestamos, filtro).length;

  Future<void> cargarPara(String usuarioId) async {
    if (_usuario == usuarioId && (_cargado || _cargando)) return;
    if (_usuario != usuarioId) {
      _prestamos = const [];
      _cargado = false;
      _filtro = FiltroPrestamos.pendientes;
    }
    _usuario = usuarioId;
    await cargar();
  }

  Future<void> cargar() async {
    _cargando = true;
    _error = null;
    notifyListeners();
    try {
      _prestamos = await _repositorio.listar();
      _cargado = true;
    } catch (error) {
      _error = mensajeDeError(error);
    } finally {
      _cargando = false;
      notifyListeners();
    }
  }

  void filtrar(FiltroPrestamos filtro) {
    _filtro = filtro;
    notifyListeners();
  }

  /// Agrega la solicitud recién creada sin volver a consultar la nube.
  void agregar(Prestamo prestamo) {
    _prestamos = [prestamo, ..._prestamos];
    _filtro = FiltroPrestamos.pendientes;
    notifyListeners();
  }

  /// Encargado: aprueba, rechaza, entrega o recibe. Devuelve el error o null.
  Future<String?> cambiarEstado(Prestamo prestamo, String estado) async {
    _actualizando = prestamo.id;
    notifyListeners();
    try {
      final nuevo = await _repositorio.cambiarEstado(prestamo.id, estado);
      _prestamos = [for (final p in _prestamos) p.id == nuevo.id ? nuevo : p];
      return null;
    } catch (error) {
      return mensajeDeError(error);
    } finally {
      _actualizando = null;
      notifyListeners();
    }
  }
}

/// Pendientes: esperan respuesta. Activos: aprobados o entregados.
/// Historial: rechazados o devueltos.
List<Prestamo> filtrarPrestamos(
  List<Prestamo> prestamos,
  FiltroPrestamos filtro,
) => [
  for (final p in prestamos)
    if (switch (filtro) {
      FiltroPrestamos.pendientes => p.estado == Prestamo.pendiente,
      FiltroPrestamos.activos =>
        p.estado == Prestamo.aprobado || p.estado == Prestamo.entregado,
      FiltroPrestamos.historial => p.cerrado,
    })
      p,
];
