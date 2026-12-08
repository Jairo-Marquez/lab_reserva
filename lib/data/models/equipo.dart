/// Equipo del catálogo (tabla `equipos`).
class Equipo {
  const Equipo({
    this.id,
    required this.codigo,
    required this.nombre,
    required this.categoria,
    required this.laboratorio,
    this.descripcion = '',
    this.estado = estadoDisponible,
  });

  factory Equipo.fromMap(Map<String, dynamic> fila) => Equipo(
    id: (fila['id'] as num).toInt(),
    codigo: fila['codigo'] as String,
    nombre: fila['nombre'] as String,
    categoria: fila['categoria'] as String,
    laboratorio: fila['laboratorio'] as String,
    descripcion: (fila['descripcion'] as String?) ?? '',
    estado: fila['estado'] as String,
  );

  static const estadoDisponible = 'disponible';
  static const estados = {
    'disponible': 'Disponible',
    'mantenimiento': 'En mantenimiento',
    'baja': 'De baja',
  };

  final int? id;
  final String codigo;
  final String nombre;
  final String categoria;
  final String laboratorio;
  final String descripcion;
  final String estado;

  bool get habilitado => estado == estadoDisponible;

  String get estadoLegible => estados[estado] ?? estado;

  /// Columnas que se envían al guardar (sin id ni fecha de creación).
  Map<String, dynamic> toMap() => {
    'codigo': codigo.trim(),
    'nombre': nombre.trim(),
    'categoria': categoria.trim(),
    'laboratorio': laboratorio.trim(),
    'descripcion': descripcion.trim(),
    'estado': estado,
  };
}

/// Filtra por texto (nombre, código o laboratorio) y por categoría.
List<Equipo> filtrarEquipos(
  List<Equipo> equipos, {
  String texto = '',
  String? categoria,
}) {
  final busqueda = texto.trim().toLowerCase();
  return [
    for (final equipo in equipos)
      if ((categoria == null || equipo.categoria == categoria) &&
          (busqueda.isEmpty ||
              equipo.nombre.toLowerCase().contains(busqueda) ||
              equipo.codigo.toLowerCase().contains(busqueda) ||
              equipo.laboratorio.toLowerCase().contains(busqueda)))
        equipo,
  ];
}
