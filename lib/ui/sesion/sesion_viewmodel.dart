import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../core/errores.dart';
import '../../data/models/perfil.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/perfil_repository.dart';

/// Estado de la sesión: quién inició sesión y con qué rol.
/// El router lo escucha para proteger las rutas.
class SesionViewModel extends ChangeNotifier {
  SesionViewModel(this._auth, this._perfiles) {
    _suscripcion = _auth.cambios.listen((_) => _alCambiarSesion());
    _alCambiarSesion();
  }

  final AuthRepository _auth;
  final PerfilRepository _perfiles;
  late final StreamSubscription<void> _suscripcion;

  Perfil? _perfil;
  String? _error;
  bool _cargandoPerfil = false;

  bool get autenticado => _auth.usuarioId != null;
  Perfil? get perfil => _perfil;
  bool get esEncargado => _perfil?.esEncargado ?? false;
  bool get cargandoPerfil => _cargandoPerfil;
  String? get error => _error;

  Future<void> _alCambiarSesion() async {
    final id = _auth.usuarioId;
    if (id == null) {
      _perfil = null;
      _error = null;
      notifyListeners();
      return;
    }
    if (_perfil?.id == id) return;
    await cargarPerfil();
  }

  Future<void> cargarPerfil() async {
    _cargandoPerfil = true;
    _error = null;
    notifyListeners();
    try {
      _perfil = await _perfiles.obtenerActual();
    } catch (error) {
      _error = mensajeDeError(error);
    } finally {
      _cargandoPerfil = false;
      notifyListeners();
    }
  }

  Future<void> cerrarSesion() => _auth.cerrarSesion();

  @override
  void dispose() {
    _suscripcion.cancel();
    super.dispose();
  }
}
