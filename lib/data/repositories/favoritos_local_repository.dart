import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/equipo.dart';

/// Equipo marcado como favorito, guardado en el teléfono.
class Favorito {
  const Favorito({
    required this.equipoId,
    required this.codigo,
    required this.nombre,
    required this.laboratorio,
    required this.guardadoEn,
  });

  factory Favorito.fromMap(Map<String, Object?> fila) => Favorito(
    equipoId: fila['equipo_id']! as int,
    codigo: fila['codigo']! as String,
    nombre: fila['nombre']! as String,
    laboratorio: fila['laboratorio']! as String,
    guardadoEn: DateTime.parse(fila['guardado_en']! as String),
  );

  final int equipoId;
  final String codigo;
  final String nombre;
  final String laboratorio;
  final DateTime guardadoEn;
}

/// Base local SQLite (sqflite). Guarda los equipos favoritos de cada usuario
/// en el dispositivo, así la lista se ve aunque no haya Internet.
/// La nube (Supabase) guarda el catálogo y los préstamos; aquí solo queda
/// lo que es personal de este teléfono.
class FavoritosLocalRepository {
  FavoritosLocalRepository({DatabaseFactory? fabrica, String? ruta})
    : _fabrica = fabrica ?? databaseFactory,
      // ignore: prefer_initializing_formals
      _ruta = ruta;

  final DatabaseFactory _fabrica;
  final String? _ruta;
  Future<Database>? _base;

  Future<Database> get _db => _base ??= _abrir();

  Future<Database> _abrir() async {
    final ruta =
        _ruta ?? p.join(await _fabrica.getDatabasesPath(), 'lab_reserva.db');
    return _fabrica.openDatabase(
      ruta,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (db, _) => db.execute('''
          CREATE TABLE favoritos (
            usuario_id  TEXT    NOT NULL,
            equipo_id   INTEGER NOT NULL,
            codigo      TEXT    NOT NULL,
            nombre      TEXT    NOT NULL,
            laboratorio TEXT    NOT NULL,
            guardado_en TEXT    NOT NULL,
            PRIMARY KEY (usuario_id, equipo_id)
          )
        '''),
      ),
    );
  }

  /// Favoritos del usuario, los más recientes primero.
  Future<List<Favorito>> listar(String usuarioId) async {
    final filas = await (await _db).query(
      'favoritos',
      where: 'usuario_id = ?',
      whereArgs: [usuarioId],
      orderBy: 'guardado_en DESC',
    );
    return filas.map(Favorito.fromMap).toList();
  }

  Future<Favorito> agregar(String usuarioId, Equipo equipo) async {
    final favorito = Favorito(
      equipoId: equipo.id!,
      codigo: equipo.codigo,
      nombre: equipo.nombre,
      laboratorio: equipo.laboratorio,
      guardadoEn: DateTime.now(),
    );
    await (await _db).insert('favoritos', {
      'usuario_id': usuarioId,
      'equipo_id': favorito.equipoId,
      'codigo': favorito.codigo,
      'nombre': favorito.nombre,
      'laboratorio': favorito.laboratorio,
      'guardado_en': favorito.guardadoEn.toIso8601String(),
    }, conflictAlgorithm: ConflictAlgorithm.replace);
    return favorito;
  }

  Future<void> quitar(String usuarioId, int equipoId) async {
    await (await _db).delete(
      'favoritos',
      where: 'usuario_id = ? AND equipo_id = ?',
      whereArgs: [usuarioId, equipoId],
    );
  }

  Future<void> cerrar() async => (await _base)?.close();
}
