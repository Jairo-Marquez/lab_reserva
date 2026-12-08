import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lab_reserva/data/models/equipo.dart';
import 'package:lab_reserva/data/repositories/fotos_repository.dart';

Equipo _equipo(int id, String lab, double? lat, double? lng) => Equipo(
  id: id,
  codigo: 'ELE-00$id',
  nombre: 'Equipo $id',
  categoria: 'Medición',
  laboratorio: lab,
  latitud: lat,
  longitud: lng,
);

void main() {
  group('Cloudinary', () {
    test('Sube con el preset sin firma y devuelve la URL https', () async {
      late http.MultipartRequest enviado;
      final cliente = MockClient.streaming((pedido, cuerpo) async {
        enviado = pedido as http.MultipartRequest;
        await cuerpo.drain<void>();
        return http.StreamedResponse(
          Stream.value(
            utf8.encode(
              jsonEncode({
                'secure_url':
                    'https://res.cloudinary.com/demo/image/upload/v1/a.jpg',
              }),
            ),
          ),
          200,
        );
      });
      final repo = FotosRepository(
        cliente: cliente,
        cloudName: 'demo',
        uploadPreset: 'lab_reserva',
      );

      final url = await repo.subir([1, 2, 3], 'foto.jpg');

      expect(url, 'https://res.cloudinary.com/demo/image/upload/v1/a.jpg');
      expect(
        enviado.url.toString(),
        'https://api.cloudinary.com/v1_1/demo/image/upload',
      );
      expect(enviado.fields['upload_preset'], 'lab_reserva');
      expect(enviado.fields.containsKey('api_secret'), isFalse);
    });

    test('Un rechazo de Cloudinary se explica al usuario', () async {
      final cliente = MockClient(
        (_) async => http.Response(
          jsonEncode({
            'error': {'message': 'Upload preset not found'},
          }),
          400,
        ),
      );
      final repo = FotosRepository(
        cliente: cliente,
        cloudName: 'demo',
        uploadPreset: 'no_existe',
      );

      expect(
        () => repo.subir([1], 'foto.jpg'),
        throwsA(
          isA<FotoException>().having(
            (e) => e.mensaje,
            'mensaje',
            contains('Upload preset not found'),
          ),
        ),
      );
    });

    test('Sin configuración no intenta subir', () {
      final repo = FotosRepository(cloudName: '', uploadPreset: '');
      expect(repo.configurado, isFalse);
      expect(() => repo.subir([1], 'a.jpg'), throwsA(isA<FotoException>()));
    });
  });

  test(
    'El mapa agrupa los equipos por laboratorio y omite los sin ubicación',
    () {
      final grupos = agruparPorUbicacion([
        _equipo(1, 'Electrónica', -17.33, -66.22),
        _equipo(2, 'Electrónica', -17.33, -66.22),
        _equipo(3, 'Redes', -17.34, -66.23),
        _equipo(4, 'Sistemas', null, null),
      ]);

      expect(grupos, hasLength(2));
      expect(grupos[(-17.33, -66.22)]!.map((e) => e.id), [1, 2]);
    },
  );
}
