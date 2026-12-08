import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../core/cloudinary_config.dart';

/// Error al subir una foto, con un mensaje para el usuario.
class FotoException implements Exception {
  const FotoException(this.mensaje);

  final String mensaje;

  @override
  String toString() => mensaje;
}

/// Sube fotos de equipos a Cloudinary con un upload preset sin firma.
/// La app solo conoce el cloud name y el preset; el API secret no se usa.
class FotosRepository {
  FotosRepository({
    http.Client? cliente,
    String cloudName = CloudinaryConfig.cloudName,
    String uploadPreset = CloudinaryConfig.uploadPreset,
  }) : _cliente = cliente ?? http.Client(),
       // ignore: prefer_initializing_formals
       _cloudName = cloudName,
       // ignore: prefer_initializing_formals
       _uploadPreset = uploadPreset;

  final http.Client _cliente;
  final String _cloudName;
  final String _uploadPreset;

  static const tamanoMaximo = 5 * 1024 * 1024;

  bool get configurado => _cloudName.isNotEmpty && _uploadPreset.isNotEmpty;

  /// Sube la imagen y devuelve su URL https en Cloudinary.
  Future<String> subir(List<int> bytes, String nombreArchivo) async {
    if (!configurado) {
      throw const FotoException(
        'Falta configurar Cloudinary (CLOUDINARY_CLOUD_NAME y '
        'CLOUDINARY_UPLOAD_PRESET).',
      );
    }
    if (bytes.isEmpty) throw const FotoException('La imagen está vacía.');
    if (bytes.length > tamanoMaximo) {
      throw const FotoException('La imagen pesa más de 5 MB.');
    }

    final pedido =
        http.MultipartRequest(
            'POST',
            Uri.https('api.cloudinary.com', '/v1_1/$_cloudName/image/upload'),
          )
          ..fields['upload_preset'] = _uploadPreset
          ..fields['folder'] = 'lab_reserva/equipos'
          ..files.add(
            http.MultipartFile.fromBytes(
              'file',
              bytes,
              filename: nombreArchivo,
            ),
          );

    final http.Response respuesta;
    try {
      respuesta = await http.Response.fromStream(
        await _cliente.send(pedido).timeout(const Duration(seconds: 60)),
      );
    } on TimeoutException {
      throw const FotoException('La subida tardó demasiado. Reintenta.');
    } catch (_) {
      throw const FotoException(
        'Sin conexión con Cloudinary. Revisa tu Internet.',
      );
    }

    Map<String, dynamic> cuerpo;
    try {
      cuerpo = jsonDecode(respuesta.body) as Map<String, dynamic>;
    } catch (_) {
      cuerpo = const {};
    }
    if (respuesta.statusCode != 200) {
      final detalle = (cuerpo['error'] as Map?)?['message'];
      throw FotoException(
        'Cloudinary rechazó la foto: ${detalle ?? respuesta.statusCode}.',
      );
    }
    return cuerpo['secure_url'] as String;
  }
}
