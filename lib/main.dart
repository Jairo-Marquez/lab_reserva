import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/supabase_config.dart';
import 'features/auth/auth_gate.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (SupabaseConfig.estaConfigurado) {
    await Supabase.initialize(
      url: SupabaseConfig.url,
      publishableKey: SupabaseConfig.publishableKey,
    );
  }
  runApp(const LabReservaApp());
}

class LabReservaApp extends StatelessWidget {
  const LabReservaApp({super.key, this.inicio});

  /// Pantalla inicial; las pruebas la reemplazan para no depender de Supabase.
  final Widget? inicio;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LabReserva',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1E5AA8)),
      ),
      home:
          inicio ??
          (SupabaseConfig.estaConfigurado
              ? const AuthGate()
              : const _ConfiguracionFaltante()),
    );
  }
}

class _ConfiguracionFaltante extends StatelessWidget {
  const _ConfiguracionFaltante();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Falta la configuración de Supabase.\n\n'
            'Ejecuta la app con:\n'
            'flutter run --dart-define-from-file=config/supabase.json',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
