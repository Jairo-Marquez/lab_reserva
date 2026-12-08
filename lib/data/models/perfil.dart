/// Perfil del usuario (tabla `perfiles`): nombre y rol.
class Perfil {
  const Perfil({required this.id, required this.nombre, required this.rol});

  factory Perfil.fromMap(Map<String, dynamic> fila) => Perfil(
    id: fila['id'] as String,
    nombre: fila['nombre'] as String,
    rol: fila['rol'] as String,
  );

  final String id;
  final String nombre;

  /// 'estudiante' o 'encargado'.
  final String rol;

  bool get esEncargado => rol == 'encargado';

  String get rolLegible => esEncargado ? 'Encargado' : 'Estudiante';
}
