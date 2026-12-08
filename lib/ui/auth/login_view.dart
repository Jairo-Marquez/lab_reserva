import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/validaciones.dart';
import 'login_viewmodel.dart';

/// Inicio de sesión y registro. La lógica está en [LoginViewModel].
class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final _formKey = GlobalKey<FormState>();
  final _nombre = TextEditingController();
  final _correo = TextEditingController();
  final _contrasena = TextEditingController();
  bool _ocultarContrasena = true;

  @override
  void dispose() {
    _nombre.dispose();
    _correo.dispose();
    _contrasena.dispose();
    super.dispose();
  }

  Future<void> _enviar(LoginViewModel vm) async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final ok = await vm.enviar(
      nombre: _nombre.text,
      correo: _correo.text,
      contrasena: _contrasena.text,
    );
    final error = vm.tomarError();
    if (!ok && error != null && mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error)));
    }
  }

  void _cambiarModo(LoginViewModel vm) {
    vm.cambiarModo();
    _formKey.currentState?.reset();
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final vm = context.watch<LoginViewModel>();
    final registro = vm.modoRegistro;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Icon(
                      Icons.science_outlined,
                      size: 64,
                      color: tema.colorScheme.primary,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'LabReserva',
                      textAlign: TextAlign.center,
                      style: tema.textTheme.headlineMedium,
                    ),
                    Text(
                      registro
                          ? 'Crea tu cuenta de estudiante'
                          : 'Préstamo de equipos de laboratorio',
                      textAlign: TextAlign.center,
                      style: tema.textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 32),
                    if (registro) ...[
                      TextFormField(
                        key: const Key('campo_nombre'),
                        controller: _nombre,
                        textCapitalization: TextCapitalization.words,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Nombre completo',
                          prefixIcon: Icon(Icons.person_outline),
                          border: OutlineInputBorder(),
                        ),
                        validator: validarNombre,
                      ),
                      const SizedBox(height: 16),
                    ],
                    TextFormField(
                      key: const Key('campo_correo'),
                      controller: _correo,
                      keyboardType: TextInputType.emailAddress,
                      autocorrect: false,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Correo',
                        prefixIcon: Icon(Icons.email_outlined),
                        border: OutlineInputBorder(),
                      ),
                      validator: validarCorreo,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      key: const Key('campo_contrasena'),
                      controller: _contrasena,
                      obscureText: _ocultarContrasena,
                      textInputAction: TextInputAction.done,
                      onFieldSubmitted: (_) => vm.cargando ? null : _enviar(vm),
                      decoration: InputDecoration(
                        labelText: 'Contraseña',
                        prefixIcon: const Icon(Icons.lock_outline),
                        border: const OutlineInputBorder(),
                        suffixIcon: IconButton(
                          tooltip: _ocultarContrasena
                              ? 'Mostrar contraseña'
                              : 'Ocultar contraseña',
                          icon: Icon(
                            _ocultarContrasena
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                          ),
                          onPressed: () => setState(
                            () => _ocultarContrasena = !_ocultarContrasena,
                          ),
                        ),
                      ),
                      validator: (valor) =>
                          validarContrasena(valor, esRegistro: registro),
                    ),
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: vm.cargando ? null : () => _enviar(vm),
                      child: vm.cargando
                          ? const SizedBox.square(
                              dimension: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(registro ? 'Crear cuenta' : 'Ingresar'),
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: vm.cargando ? null : () => _cambiarModo(vm),
                      child: Text(
                        registro
                            ? '¿Ya tienes cuenta? Inicia sesión'
                            : '¿No tienes cuenta? Regístrate',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
