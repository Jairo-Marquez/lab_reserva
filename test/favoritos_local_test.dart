import 'package:flutter_test/flutter_test.dart';
import 'package:lab_reserva/data/models/equipo.dart';
import 'package:lab_reserva/data/repositories/favoritos_local_repository.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

const _arduino = Equipo(
  id: 1,
  codigo: 'ELE-001',
  nombre: 'Arduino Uno',
  categoria: 'Microcontroladores',
  laboratorio: 'Laboratorio de Electrónica',
);

const _raspberry = Equipo(
  id: 5,
  codigo: 'SIS-001',
  nombre: 'Raspberry Pi 4',
  categoria: 'Microcontroladores',
  laboratorio: 'Laboratorio de Sistemas',
);

void main() {
  sqfliteFfiInit();
  late FavoritosLocalRepository repo;

  setUp(() {
    // Base SQLite real, pero en memoria: cada prueba empieza vacía.
    repo = FavoritosLocalRepository(
      fabrica: databaseFactoryFfi,
      ruta: inMemoryDatabasePath,
    );
  });

  tearDown(() => repo.cerrar());

  test('Guarda y lee favoritos por usuario', () async {
    await repo.agregar('ana', _arduino);
    await repo.agregar('ana', _raspberry);
    await repo.agregar('luis', _arduino);

    final deAna = await repo.listar('ana');
    expect(deAna.map((f) => f.nombre), ['Raspberry Pi 4', 'Arduino Uno']);
    expect(await repo.listar('luis'), hasLength(1));
  });

  test('Marcar dos veces el mismo equipo no lo duplica', () async {
    await repo.agregar('ana', _arduino);
    await repo.agregar('ana', _arduino);

    expect(await repo.listar('ana'), hasLength(1));
  });

  test('Quitar un favorito lo borra solo para ese usuario', () async {
    await repo.agregar('ana', _arduino);
    await repo.agregar('luis', _arduino);

    await repo.quitar('ana', 1);

    expect(await repo.listar('ana'), isEmpty);
    expect(await repo.listar('luis'), hasLength(1));
  });
}
