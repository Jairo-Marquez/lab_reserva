/// Datos de conexión a Supabase.
///
/// Se pasan al compilar, para no guardarlos en el repositorio:
/// `flutter run --dart-define-from-file=config/supabase.json`
class SupabaseConfig {
  static const url = String.fromEnvironment('SUPABASE_URL');
  static const publishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
  );

  static bool get estaConfigurado =>
      url.isNotEmpty && publishableKey.isNotEmpty;
}
