/// Préstamo de un equipo (tabla `prestamos`), con el nombre del equipo y del
/// estudiante traídos en la misma consulta.
class Prestamo {
  const Prestamo({
    required this.id,
    required this.equipoId,
    required this.equipoNombre,
    required this.equipoCodigo,
    required this.estudianteNombre,
    required this.fechaInicio,
    required this.fechaDevolucion,
    required this.estado,
  });

  factory Prestamo.fromMap(Map<String, dynamic> fila) {
    final equipo = fila['equipos'] as Map<String, dynamic>?;
    final perfil = fila['perfiles'] as Map<String, dynamic>?;
    return Prestamo(
      id: (fila['id'] as num).toInt(),
      equipoId: (fila['equipo_id'] as num).toInt(),
      equipoNombre: equipo?['nombre'] as String? ?? 'Equipo eliminado',
      equipoCodigo: equipo?['codigo'] as String? ?? '',
      estudianteNombre: perfil?['nombre'] as String? ?? '',
      fechaInicio: DateTime.parse(fila['fecha_inicio'] as String),
      fechaDevolucion: DateTime.parse(fila['fecha_devolucion'] as String),
      estado: fila['estado'] as String,
    );
  }

  static const pendiente = 'pendiente';
  static const aprobado = 'aprobado';
  static const rechazado = 'rechazado';
  static const entregado = 'entregado';
  static const devuelto = 'devuelto';

  static const estados = {
    pendiente: 'Pendiente',
    aprobado: 'Aprobado',
    rechazado: 'Rechazado',
    entregado: 'Entregado',
    devuelto: 'Devuelto',
  };

  final int id;
  final int equipoId;
  final String equipoNombre;
  final String equipoCodigo;
  final String estudianteNombre;
  final DateTime fechaInicio;
  final DateTime fechaDevolucion;
  final String estado;

  String get estadoLegible => estados[estado] ?? estado;

  /// Ya no requiere acción del encargado.
  bool get cerrado => estado == rechazado || estado == devuelto;

  /// Estados a los que el encargado puede pasar el préstamo desde el actual.
  List<String> get siguientes => switch (estado) {
    pendiente => const [aprobado, rechazado],
    aprobado => const [entregado, rechazado],
    entregado => const [devuelto],
    _ => const [],
  };
}

/// Texto del botón que lleva un préstamo a [estado].
String accionHacia(String estado) => switch (estado) {
  Prestamo.aprobado => 'Aprobar',
  Prestamo.rechazado => 'Rechazar',
  Prestamo.entregado => 'Entregar',
  Prestamo.devuelto => 'Recibir devolución',
  _ => estado,
};
