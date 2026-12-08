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
    this.fotoUrl,
    this.latitud,
    this.longitud,
  });

  factory Equipo.fromMap(Map<String, dynamic> fila) => Equipo(
    id: (fila['id'] as num).toInt(),
    codigo: fila['codigo'] as String,
    nombre: fila['nombre'] as String,
    categoria: fila['categoria'] as String,
    laboratorio: fila['laboratorio'] as String,
    descripcion: (fila['descripcion'] as String?) ?? '',
    estado: fila['estado'] as String,
    fotoUrl: fila['foto_url'] as String?,
    latitud: (fila['latitud'] as num?)?.toDouble(),
    longitud: (fila['longitud'] as num?)?.toDouble(),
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

  /// Foto subida a Cloudinary (URL https pública), o null.
  final String? fotoUrl;

  /// Dónde se recoge el equipo, para el mapa OSM. Ambas o ninguna.
  final double? latitud;
  final double? longitud;

  bool get habilitado => estado == estadoDisponible;

  bool get tieneUbicacion => latitud != null && longitud != null;

  String get estadoLegible => estados[estado] ?? estado;

  /// Columnas que se envían al guardar (sin id ni fecha de creación).
  Map<String, dynamic> toMap() => {
    'codigo': codigo.trim(),
    'nombre': nombre.trim(),
    'categoria': categoria.trim(),
    'laboratorio': laboratorio.trim(),
    'descripcion': descripcion.trim(),
    'estado': estado,
    'foto_url': fotoUrl,
    'latitud': latitud,
    'longitud': longitud,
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

/// Agrupa los equipos con ubicación por punto del mapa (un marcador por
/// laboratorio aunque tenga varios equipos).
Map<(double, double), List<Equipo>> agruparPorUbicacion(List<Equipo> equipos) {
  final grupos = <(double, double), List<Equipo>>{};
  for (final equipo in equipos) {
    if (!equipo.tieneUbicacion) continue;
    grupos
        .putIfAbsent((equipo.latitud!, equipo.longitud!), () => [])
        .add(equipo);
  }
  return grupos;
}
