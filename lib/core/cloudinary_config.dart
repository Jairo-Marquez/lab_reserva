/// Datos de Cloudinary para subir fotos sin firma (unsigned upload preset).
///
/// No hay ningún secreto: el cloud name y el nombre del preset son públicos.
/// El API secret de Cloudinary nunca va en la app. Se pasan al compilar,
/// en el mismo archivo que Supabase:
/// `flutter run --dart-define-from-file=config/supabase.json`
class CloudinaryConfig {
  static const cloudName = String.fromEnvironment('CLOUDINARY_CLOUD_NAME');
  static const uploadPreset = String.fromEnvironment(
    'CLOUDINARY_UPLOAD_PRESET',
  );

  static bool get estaConfigurado =>
      cloudName.isNotEmpty && uploadPreset.isNotEmpty;
}
