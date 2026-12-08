import 'package:flutter_test/flutter_test.dart';
import 'package:lab_reserva/data/models/prestamo.dart';
import 'package:lab_reserva/ui/prestamos/prestamos_viewmodel.dart';

Prestamo _prestamo(int id, String estado) => Prestamo.fromMap({
  'id': id,
  'equipo_id': 1,
  'fecha_inicio': '2026-12-08',
  'fecha_devolucion': '2026-12-10',
  'estado': estado,
  'equipos': {'nombre': 'Arduino Uno', 'codigo': 'ELE-001'},
  'perfiles': {'nombre': 'Ana Pérez'},
});

void main() {
  test('Lee un préstamo con su equipo y estudiante', () {
    final p = _prestamo(7, 'pendiente');

    expect(p.id, 7);
    expect(p.equipoNombre, 'Arduino Uno');
    expect(p.estudianteNombre, 'Ana Pérez');
    expect(p.fechaDevolucion, DateTime(2026, 12, 10));
    expect(p.estadoLegible, 'Pendiente');
  });

  test('El encargado solo puede avanzar el préstamo por pasos válidos', () {
    expect(_prestamo(1, 'pendiente').siguientes, ['aprobado', 'rechazado']);
    expect(_prestamo(1, 'aprobado').siguientes, ['entregado', 'rechazado']);
    expect(_prestamo(1, 'entregado').siguientes, ['devuelto']);
    expect(_prestamo(1, 'devuelto').siguientes, isEmpty);
    expect(_prestamo(1, 'rechazado').siguientes, isEmpty);
  });

  test('Los filtros separan pendientes, activos e historial', () {
    final todos = [
      _prestamo(1, 'pendiente'),
      _prestamo(2, 'aprobado'),
      _prestamo(3, 'entregado'),
      _prestamo(4, 'devuelto'),
      _prestamo(5, 'rechazado'),
    ];

    List<int> ids(FiltroPrestamos f) => [
      for (final p in filtrarPrestamos(todos, f)) p.id,
    ];

    expect(ids(FiltroPrestamos.pendientes), [1]);
    expect(ids(FiltroPrestamos.activos), [2, 3]);
    expect(ids(FiltroPrestamos.historial), [4, 5]);
  });
}
