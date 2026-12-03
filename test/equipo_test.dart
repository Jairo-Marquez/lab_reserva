import 'package:flutter_test/flutter_test.dart';
import 'package:lab_reserva/core/formato.dart';
import 'package:lab_reserva/features/catalogo/equipo.dart';

void main() {
  const arduino = Equipo(
    id: 1,
    codigo: 'ELE-001',
    nombre: 'Arduino Uno',
    categoria: 'Microcontroladores',
    laboratorio: 'Laboratorio de Electrónica',
  );
  const router = Equipo(
    id: 2,
    codigo: 'RED-001',
    nombre: 'Router Cisco',
    categoria: 'Redes',
    laboratorio: 'Laboratorio de Redes',
    estado: 'mantenimiento',
  );
  const equipos = [arduino, router];

  test('Equipo.fromMap lee una fila de Supabase', () {
    final equipo = Equipo.fromMap({
      'id': 7,
      'codigo': 'SIS-001',
      'nombre': 'Raspberry Pi 4',
      'categoria': 'Microcontroladores',
      'laboratorio': 'Laboratorio de Sistemas',
      'descripcion': null,
      'estado': 'disponible',
      'creado_en': '2026-12-02T15:00:00Z',
    });

    expect(equipo.id, 7);
    expect(equipo.descripcion, '');
    expect(equipo.habilitado, isTrue);
  });

  test('toMap no envía id y recorta espacios', () {
    const equipo = Equipo(
      codigo: ' ELE-009 ',
      nombre: 'Protoboard',
      categoria: 'Electrónica',
      laboratorio: 'Lab 1',
    );

    expect(equipo.toMap().containsKey('id'), isFalse);
    expect(equipo.toMap()['codigo'], 'ELE-009');
  });

  test('filtrarEquipos busca por texto y categoría', () {
    expect(filtrarEquipos(equipos, texto: 'ardu'), [arduino]);
    expect(filtrarEquipos(equipos, texto: 'red-001'), [router]);
    expect(filtrarEquipos(equipos, texto: 'laboratorio'), equipos);
    expect(filtrarEquipos(equipos, categoria: 'Redes'), [router]);
    expect(filtrarEquipos(equipos, texto: 'ardu', categoria: 'Redes'), isEmpty);
  });

  test('El estado legible y el formato de fechas', () {
    expect(router.estadoLegible, 'En mantenimiento');
    expect(router.habilitado, isFalse);
    expect(formatearFecha(DateTime(2026, 12, 7)), '07/12/2026');
    expect(fechaIso(DateTime(2026, 1, 5)), '2026-01-05');
  });
}
