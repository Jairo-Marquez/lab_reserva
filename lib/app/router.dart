import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/repositories/auth_repository.dart';
import '../data/repositories/catalogo_repository.dart';
import '../data/repositories/fotos_repository.dart';
import '../data/repositories/prestamos_repository.dart';
import '../ui/auth/login_view.dart';
import '../ui/auth/login_viewmodel.dart';
import '../ui/catalogo/catalogo_view.dart';
import '../ui/catalogo/catalogo_viewmodel.dart';
import '../ui/catalogo/equipo_detalle_view.dart';
import '../ui/catalogo/equipo_form_view.dart';
import '../ui/catalogo/equipo_form_viewmodel.dart';
import '../ui/favoritos/favoritos_view.dart';
import '../ui/favoritos/favoritos_viewmodel.dart';
import '../ui/mapa/mapa_view.dart';
import '../ui/prestamos/prestamos_view.dart';
import '../ui/prestamos/prestamos_viewmodel.dart';
import '../ui/prestamos/solicitud_prestamo_view.dart';
import '../ui/prestamos/solicitud_prestamo_viewmodel.dart';
import '../ui/sesion/sesion_viewmodel.dart';

/// Rutas de la app.
///
/// - Sin sesión solo se puede abrir /login (acceso protegido).
/// - Con sesión, una barra inferior cambia entre las pestañas.
/// - Alta y edición de equipos son solo del encargado; pedir un préstamo,
///   solo del estudiante.
GoRouter crearRouter(SesionViewModel sesion) {
  return GoRouter(
    initialLocation: '/catalogo',
    refreshListenable: sesion,
    redirect: (context, estado) {
      final ruta = estado.matchedLocation;
      final enLogin = ruta == '/login';
      if (!sesion.autenticado) return enLogin ? null : '/login';
      if (enLogin) return '/catalogo';
      if (sesion.perfil == null) return null;
      final soloEncargado =
          ruta == '/catalogo/nuevo' || ruta.endsWith('/editar');
      if (soloEncargado && !sesion.esEncargado) return '/catalogo';
      if (ruta.endsWith('/solicitar') && sesion.esEncargado) return '/catalogo';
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
      StatefulShellRoute.indexedStack(
        builder: (context, estado, navegacion) =>
            _ConPestanas(navegacion: navegacion),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/catalogo',
                builder: (context, _) => const CatalogoView(),
                routes: [
                  GoRoute(
                    path: 'nuevo',
                    builder: (context, _) => ChangeNotifierProvider(
                      create: (context) => EquipoFormViewModel(
                        context.read<CatalogoRepository>(),
                        context.read<FotosRepository>(),
                      ),
                      child: const EquipoFormView(),
                    ),
                  ),
                  GoRoute(
                    path: 'equipo/:id',
                    builder: (context, estado) =>
                        EquipoDetalleView(equipoId: _id(estado)),
                    routes: [
                      GoRoute(
                        path: 'editar',
                        builder: (context, estado) => ChangeNotifierProvider(
                          create: (context) => EquipoFormViewModel(
                            context.read<CatalogoRepository>(),
                            context.read<FotosRepository>(),
                            original: context.read<CatalogoViewModel>().equipo(
                              _id(estado),
                            ),
                          ),
                          child: const EquipoFormView(),
                        ),
                      ),
                      GoRoute(
                        path: 'solicitar',
                        builder: (context, estado) => ChangeNotifierProvider(
                          create: (context) => SolicitudPrestamoViewModel(
                            context.read<PrestamosRepository>(),
                            context.read<CatalogoRepository>(),
                          ),
                          child: SolicitudPrestamoView(equipoId: _id(estado)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/mapa', builder: (context, _) => const MapaView()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/prestamos',
                builder: (context, _) => const PrestamosView(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/favoritos',
                builder: (context, _) => const FavoritosView(),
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

int _id(GoRouterState estado) => int.parse(estado.pathParameters['id']!);

/// Barra inferior con las pestañas. Al entrar un usuario carga sus datos
/// de la nube (catálogo y préstamos).
class _ConPestanas extends StatefulWidget {
  const _ConPestanas({required this.navegacion});

  final StatefulNavigationShell navegacion;

  @override
  State<_ConPestanas> createState() => _ConPestanasState();
}

class _ConPestanasState extends State<_ConPestanas> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final usuario = context.read<AuthRepository>().usuarioId;
      if (usuario == null || !mounted) return;
      context.read<CatalogoViewModel>().cargarPara(usuario);
      context.read<PrestamosViewModel>().cargarPara(usuario);
      context.read<FavoritosViewModel>().cargarPara(usuario);
    });
  }

  @override
  Widget build(BuildContext context) {
    final navegacion = widget.navegacion;
    final pendientes = context.select<PrestamosViewModel, int>(
      (vm) => vm.cuantos(FiltroPrestamos.pendientes),
    );
    return Scaffold(
      body: navegacion,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navegacion.currentIndex,
        onDestinationSelected: (i) => navegacion.goBranch(
          i,
          initialLocation: i == navegacion.currentIndex,
        ),
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.inventory_2_outlined),
            selectedIcon: Icon(Icons.inventory_2),
            label: 'Catálogo',
          ),
          const NavigationDestination(
            icon: Icon(Icons.map_outlined),
            selectedIcon: Icon(Icons.map),
            label: 'Mapa',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: pendientes > 0,
              label: Text('$pendientes'),
              child: const Icon(Icons.assignment_outlined),
            ),
            selectedIcon: const Icon(Icons.assignment),
            label: 'Préstamos',
          ),
          const NavigationDestination(
            icon: Icon(Icons.favorite_outline),
            selectedIcon: Icon(Icons.favorite),
            label: 'Favoritos',
          ),
        ],
      ),
    );
  }
}
