import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app/router.dart';
import 'core/supabase_config.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/catalogo_repository.dart';
import 'data/repositories/favoritos_local_repository.dart';
import 'data/repositories/fotos_repository.dart';
import 'data/repositories/perfil_repository.dart';
import 'data/repositories/prestamos_repository.dart';
import 'ui/catalogo/catalogo_viewmodel.dart';
import 'ui/favoritos/favoritos_viewmodel.dart';
import 'ui/prestamos/prestamos_viewmodel.dart';
import 'ui/sesion/sesion_viewmodel.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (!SupabaseConfig.estaConfigurado) {
    runApp(const _ConfiguracionFaltante());
    return;
  }
  await Supabase.initialize(
    url: SupabaseConfig.url,
    publishableKey: SupabaseConfig.publishableKey,
  );
  runApp(
    MultiProvider(
      providers: [
        // Capa de datos (Repository).
        Provider<AuthRepository>(create: (_) => SupabaseAuthRepository()),
        Provider(create: (_) => PerfilRepository()),
        Provider(create: (_) => CatalogoRepository()),
        Provider(create: (_) => PrestamosRepository()),
        Provider(create: (_) => FavoritosLocalRepository()),
        Provider(create: (_) => FotosRepository()),
        // Estado compartido entre pantallas (ViewModel).
        ChangeNotifierProvider(
          create: (context) => SesionViewModel(
            context.read<AuthRepository>(),
            context.read<PerfilRepository>(),
          ),
        ),
        ChangeNotifierProvider(
          create: (context) =>
              CatalogoViewModel(context.read<CatalogoRepository>()),
        ),
        ChangeNotifierProvider(
          create: (context) =>
              PrestamosViewModel(context.read<PrestamosRepository>()),
        ),
        ChangeNotifierProvider(
          create: (context) =>
              FavoritosViewModel(context.read<FavoritosLocalRepository>()),
        ),
      ],
      child: const LabReservaApp(),
    ),
  );
}

final temaLabReserva = ThemeData(
  colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1E5AA8)),
);

class LabReservaApp extends StatefulWidget {
  const LabReservaApp({super.key});

  @override
  State<LabReservaApp> createState() => _LabReservaAppState();
}

class _LabReservaAppState extends State<LabReservaApp> {
  late final GoRouter _router = crearRouter(context.read<SesionViewModel>());

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'LabReserva',
      debugShowCheckedModeBanner: false,
      theme: temaLabReserva,
      routerConfig: _router,
    );
  }
}

class _ConfiguracionFaltante extends StatelessWidget {
  const _ConfiguracionFaltante();

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      home: Scaffold(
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
      ),
    );
  }
}
