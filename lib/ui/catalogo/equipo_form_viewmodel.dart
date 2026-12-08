import 'package:flutter/foundation.dart';

import '../../core/errores.dart';
import '../../data/models/equipo.dart';
import '../../data/repositories/catalogo_repository.dart';

/// Alta y edición de un equipo (solo el encargado).
class EquipoFormViewModel extends ChangeNotifier {
  EquipoFormViewModel(this._repositorio, {this.original});

  final CatalogoRepository _repositorio;

  /// null para un equipo nuevo.
  final Equipo? original;

  bool _guardando = false;
  String? _error;

  bool get esNuevo => original == null;
  bool get guardando => _guardando;
  String? get error => _error;

  /// Guarda en Supabase. Devuelve el equipo guardado o null si falló.
  Future<Equipo?> guardar(Equipo equipo) async {
    _guardando = true;
    _error = null;
    notifyListeners();
    try {
      return await _repositorio.guardar(equipo);
    } catch (error) {
      _error = mensajeDeError(error);
      return null;
    } finally {
      _guardando = false;
      notifyListeners();
    }
  }
}
