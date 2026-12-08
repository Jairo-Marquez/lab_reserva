import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart' show DateTimeRange;

import '../../core/errores.dart';
import '../../data/models/equipo.dart';
import '../../data/repositories/catalogo_repository.dart';

/// Estado del catálogo: equipos, búsqueda, filtro y disponibilidad por fechas.
/// Lo comparten la lista, la ficha y el mapa.
class CatalogoViewModel extends ChangeNotifier {
  CatalogoViewModel(this._repositorio);

  final CatalogoRepository _repositorio;

  List<Equipo> _equipos = const [];
  String _texto = '';
  String? _categoria;
  DateTimeRange? _rango;
  Set<int>? _ocupados;
  bool _cargando = false;
  bool _cargado = false;
  String? _error;
  String? _usuario;

  List<Equipo> get equipos => _equipos;
  String get texto => _texto;
  String? get categoria => _categoria;
  DateTimeRange? get rango => _rango;
  bool get cargando => _cargando;
  bool get cargado => _cargado;
  String? get error => _error;

  List<String> get categorias =>
      ({for (final e in _equipos) e.categoria}.toList()..sort());

  List<Equipo> get visibles =>
      filtrarEquipos(_equipos, texto: _texto, categoria: _categoria);

  Equipo? equipo(int id) {
    for (final e in _equipos) {
      if (e.id == id) return e;
    }
    return null;
  }

  /// null si no se consultaron fechas.
  bool? ocupado(Equipo equipo) => _ocupados?.contains(equipo.id);

  /// Carga el catálogo la primera vez que entra cada usuario.
  Future<void> cargarPara(String usuarioId) async {
    if (_usuario == usuarioId && (_cargado || _cargando)) return;
    if (_usuario != usuarioId) _reiniciar();
    _usuario = usuarioId;
    await cargar();
  }

  void _reiniciar() {
    _equipos = const [];
    _texto = '';
    _categoria = null;
    _rango = null;
    _ocupados = null;
    _cargado = false;
    _error = null;
  }

  Future<void> cargar() async {
    _cargando = true;
    _error = null;
    notifyListeners();
    try {
      _equipos = await _repositorio.listar();
      final rango = _rango;
      _ocupados = rango == null
          ? null
          : await _repositorio.ocupadosEntre(rango.start, rango.end);
      if (_categoria != null &&
          !_equipos.any((e) => e.categoria == _categoria)) {
        _categoria = null;
      }
      _cargado = true;
    } catch (error) {
      _error = mensajeDeError(error);
    } finally {
      _cargando = false;
      notifyListeners();
    }
  }

  void buscar(String texto) {
    _texto = texto;
    notifyListeners();
  }

  void filtrarCategoria(String? categoria) {
    _categoria = categoria;
    notifyListeners();
  }

  /// Consulta qué equipos están ocupados en el rango. Devuelve el error,
  /// si lo hubo, para mostrarlo sin perder la lista.
  Future<String?> consultarRango(DateTimeRange rango) async {
    _rango = rango;
    notifyListeners();
    try {
      _ocupados = await _repositorio.ocupadosEntre(rango.start, rango.end);
      return null;
    } catch (error) {
      return mensajeDeError(error);
    } finally {
      notifyListeners();
    }
  }

  void quitarRango() {
    _rango = null;
    _ocupados = null;
    notifyListeners();
  }

  /// Elimina un equipo (solo el encargado). Devuelve el error o null.
  Future<String?> eliminar(Equipo equipo) async {
    try {
      await _repositorio.eliminar(equipo.id!);
      _equipos = [
        for (final e in _equipos)
          if (e.id != equipo.id) e,
      ];
      notifyListeners();
      return null;
    } catch (error) {
      return mensajeDeError(error);
    }
  }
}
