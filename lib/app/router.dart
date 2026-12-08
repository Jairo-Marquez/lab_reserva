import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/repositories/auth_repository.dart';
import '../data/repositories/catalogo_repository.dart';
import '../ui/auth/login_view.dart';
import '../ui/auth/login_viewmodel.dart';
import '../ui/catalogo/catalogo_view.dart';
import '../ui/catalogo/catalogo_viewmodel.dart';
import '../ui/catalogo/equipo_detalle_view.dart';
import '../ui/catalogo/equipo_form_view.dart';
import '../ui/catalogo/equipo_form_viewmodel.dart';
import '../ui/sesion/sesion_viewmodel.dart';

/// Rutas de la app. Sin sesión solo se puede abrir /login; con sesión,
/// /login lleva al catálogo. Alta y edición de equipos son solo del encargado.
GoRouter crearRouter(SesionViewModel sesion) {
  return GoRouter(
    initialLocation: '/catalogo',
    refreshListenable: sesion,
    redirect: (context, estado) {
      final enLogin = estado.matchedLocation == '/login';
      if (!sesion.autenticado) return enLogin ? null : '/login';
      if (enLogin) return '/catalogo';
      final soloEncargado =
          estado.matchedLocation == '/catalogo/nuevo' ||
          estado.matchedLocation.endsWith('/editar');
      if (soloEncargado && sesion.perfil != null && !sesion.esEncargado) {
        return '/catalogo';
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, _) => ChangeNotifierProvider(
          create: (context) => LoginViewModel(context.read<AuthRepository>()),
          child: const LoginView(),
        ),
      ),
      GoRoute(
        path: '/catalogo',
        builder: (context, _) => const _ConCatalogo(child: CatalogoView()),
        routes: [
          GoRoute(
            path: 'nuevo',
            builder: (context, _) => ChangeNotifierProvider(
              create: (context) =>
                  EquipoFormViewModel(context.read<CatalogoRepository>()),
              child: const EquipoFormView(),
            ),
          ),
          GoRoute(
            path: 'equipo/:id',
            builder: (context, estado) => _ConCatalogo(
              child: EquipoDetalleView(
                equipoId: int.parse(estado.pathParameters['id']!),
              ),
            ),
            routes: [
              GoRoute(
                path: 'editar',
                builder: (context, estado) {
                  final id = int.parse(estado.pathParameters['id']!);
                  final equipo = context.read<CatalogoViewModel>().equipo(id);
                  return ChangeNotifierProvider(
                    create: (context) => EquipoFormViewModel(
                      context.read<CatalogoRepository>(),
                      original: equipo,
                    ),
                    child: const EquipoFormView(),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    ],
    errorBuilder: (context, estado) => Scaffold(
      appBar: AppBar(),
      body: const Center(child: Text('Página no encontrada.')),
    ),
  );
}

/// Pide al catálogo que se cargue para el usuario con sesión iniciada
/// (por ejemplo al abrir la ficha de un equipo directamente).
class _ConCatalogo extends StatefulWidget {
  const _ConCatalogo({required this.child});

  final Widget child;

  @override
  State<_ConCatalogo> createState() => _ConCatalogoState();
}

class _ConCatalogoState extends State<_ConCatalogo> {
  @override
  void initState() {
    super.initState();
    final usuario = context.read<AuthRepository>().usuarioId;
    if (usuario != null) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => context.read<CatalogoViewModel>().cargarPara(usuario),
      );
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
