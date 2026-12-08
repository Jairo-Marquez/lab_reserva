import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../catalogo/catalogo_page.dart';
import 'auth_service.dart';
import 'login_page.dart';

/// Muestra el login o el catálogo según haya sesión iniciada.
/// La sesión se guarda en el dispositivo, así que al reabrir la app
/// el usuario sigue conectado.
class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  final _servicio = AuthService();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AuthState>(
      stream: _servicio.cambios,
      builder: (context, snapshot) {
        final sesion = snapshot.data?.session ?? _servicio.sesionActual;
        if (sesion == null) return LoginPage(servicio: _servicio);
        return CatalogoPage(
          key: ValueKey(sesion.user.id),
          authService: _servicio,
        );
      },
    );
  }
}
