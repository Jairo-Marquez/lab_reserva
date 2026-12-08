import 'package:flutter/foundation.dart';

import '../../core/errores.dart';
import '../../data/repositories/auth_repository.dart';

/// Lógica del inicio de sesión y del registro.
class LoginViewModel extends ChangeNotifier {
  LoginViewModel(this._auth);

  final AuthRepository _auth;

  bool _modoRegistro = false;
  bool _cargando = false;
  String? _error;

  bool get modoRegistro => _modoRegistro;
  bool get cargando => _cargando;

  /// Último error para mostrar al usuario; la vista lo consume una vez.
  String? tomarError() {
    final error = _error;
    _error = null;
    return error;
  }

  void cambiarModo() {
    _modoRegistro = !_modoRegistro;
    notifyListeners();
  }

  /// Devuelve true si se inició sesión o se creó la cuenta.
  /// El router detecta la sesión nueva y abre el catálogo.
  Future<bool> enviar({
    required String nombre,
    required String correo,
    required String contrasena,
  }) async {
    _cargando = true;
    _error = null;
    notifyListeners();
    try {
      if (_modoRegistro) {
        await _auth.registrarse(
          nombre: nombre,
          correo: correo,
          contrasena: contrasena,
        );
      } else {
        await _auth.iniciarSesion(correo: correo, contrasena: contrasena);
      }
      return true;
    } catch (error) {
      _error = mensajeDeError(error);
      return false;
    } finally {
      _cargando = false;
      notifyListeners();
    }
  }
}
