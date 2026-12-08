import 'package:flutter/foundation.dart';

import '../../data/models/equipo.dart';
import '../../data/repositories/favoritos_local_repository.dart';

/// Favoritos del usuario guardados en la base local.
class FavoritosViewModel extends ChangeNotifier {
  FavoritosViewModel(this._repositorio);

  final FavoritosLocalRepository _repositorio;

  List<Favorito> _favoritos = const [];
  String? _usuario;
  bool _cargado = false;
  String? _error;

  List<Favorito> get favoritos => _favoritos;
  bool get cargado => _cargado;
  String? get error => _error;

  bool esFavorito(int? equipoId) =>
      _favoritos.any((f) => f.equipoId == equipoId);

  Future<void> cargarPara(String usuarioId) async {
    if (_usuario == usuarioId && _cargado) return;
    _usuario = usuarioId;
    _cargado = false;
    _error = null;
    notifyListeners();
    try {
      _favoritos = await _repositorio.listar(usuarioId);
    } catch (_) {
      _favoritos = const [];
      _error = 'No se pudo leer la base local del teléfono.';
    } finally {
      _cargado = true;
      notifyListeners();
    }
  }

  /// Marca o desmarca el equipo. Devuelve el mensaje para el usuario.
  Future<String> alternar(Equipo equipo) async {
    final usuario = _usuario;
    if (usuario == null) return 'Inicia sesión para guardar favoritos.';
    try {
      if (esFavorito(equipo.id)) {
        await _repositorio.quitar(usuario, equipo.id!);
        _favoritos = [
          for (final f in _favoritos)
            if (f.equipoId != equipo.id) f,
        ];
        return 'Quitado de favoritos.';
      }
      final nuevo = await _repositorio.agregar(usuario, equipo);
      _favoritos = [nuevo, ..._favoritos];
      return 'Guardado en favoritos de este teléfono.';
    } catch (_) {
      return 'No se pudo guardar en la base local.';
    } finally {
      notifyListeners();
    }
  }

  Future<void> quitar(int equipoId) async {
    final usuario = _usuario;
    if (usuario == null) return;
    await _repositorio.quitar(usuario, equipoId);
    _favoritos = [
      for (final f in _favoritos)
        if (f.equipoId != equipoId) f,
    ];
    notifyListeners();
  }
}
