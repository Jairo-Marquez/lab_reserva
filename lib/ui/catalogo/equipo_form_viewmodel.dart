import 'package:flutter/foundation.dart';

import '../../core/errores.dart';
import '../../data/models/equipo.dart';
import '../../data/repositories/catalogo_repository.dart';
import '../../data/repositories/fotos_repository.dart';

/// Alta y edición de un equipo (solo el encargado), con su foto en
/// Cloudinary y su ubicación en el mapa.
class EquipoFormViewModel extends ChangeNotifier {
  EquipoFormViewModel(this._repositorio, this._fotos, {this.original})
    : _fotoUrl = original?.fotoUrl,
      _latitud = original?.latitud,
      _longitud = original?.longitud;

  final CatalogoRepository _repositorio;
  final FotosRepository _fotos;

  /// null para un equipo nuevo.
  final Equipo? original;

  String? _fotoUrl;
  double? _latitud;
  double? _longitud;
  bool _guardando = false;
  bool _subiendoFoto = false;
  String? _error;

  bool get esNuevo => original == null;
  bool get guardando => _guardando;
  bool get subiendoFoto => _subiendoFoto;
  bool get ocupado => _guardando || _subiendoFoto;
  bool get fotosConfiguradas => _fotos.configurado;
  String? get fotoUrl => _fotoUrl;
  double? get latitud => _latitud;
  double? get longitud => _longitud;
  String? get error => _error;

  /// Sube la foto a Cloudinary. Devuelve el error o null.
  Future<String?> subirFoto(List<int> bytes, String nombre) async {
    _subiendoFoto = true;
    notifyListeners();
    try {
      _fotoUrl = await _fotos.subir(bytes, nombre);
      return null;
    } on FotoException catch (error) {
      return error.mensaje;
    } catch (_) {
      return 'No se pudo subir la foto.';
    } finally {
      _subiendoFoto = false;
      notifyListeners();
    }
  }

  void quitarFoto() {
    _fotoUrl = null;
    notifyListeners();
  }

  void ubicar(double latitud, double longitud) {
    _latitud = latitud;
    _longitud = longitud;
    notifyListeners();
  }

  void quitarUbicacion() {
    _latitud = null;
    _longitud = null;
    notifyListeners();
  }

  /// Guarda en Supabase con la foto y la ubicación elegidas.
  /// Devuelve el equipo guardado o null si falló.
  Future<Equipo?> guardar(Equipo datos) async {
    _guardando = true;
    _error = null;
    notifyListeners();
    try {
      return await _repositorio.guardar(
        Equipo(
          id: datos.id,
          codigo: datos.codigo,
          nombre: datos.nombre,
          categoria: datos.categoria,
          laboratorio: datos.laboratorio,
          descripcion: datos.descripcion,
          estado: datos.estado,
          fotoUrl: _fotoUrl,
          latitud: _latitud,
          longitud: _longitud,
        ),
      );
    } catch (error) {
      _error = mensajeDeError(error);
      return null;
    } finally {
      _guardando = false;
      notifyListeners();
    }
  }
}
