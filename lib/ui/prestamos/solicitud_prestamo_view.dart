import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/formato.dart';
import '../../data/models/equipo.dart';
import '../catalogo/catalogo_viewmodel.dart';
import '../widgets/estado_equipo_chip.dart';
import 'prestamos_viewmodel.dart';
import 'solicitud_prestamo_viewmodel.dart';

/// Solicitud de préstamo (ruta /catalogo/equipo/:id/solicitar).
///
/// Parte de la pantalla inicial de Santiago Soria (Tarea 1): el formulario
/// con equipo, fecha de inicio y fecha de devolución, y el resumen antes de
/// confirmar. Ahora usa los equipos reales y guarda la solicitud en Supabase.
class SolicitudPrestamoView extends StatefulWidget {
  const SolicitudPrestamoView({super.key, required this.equipoId});

  final int equipoId;

  @override
  State<SolicitudPrestamoView> createState() => _SolicitudPrestamoViewState();
}

class _SolicitudPrestamoViewState extends State<SolicitudPrestamoView> {
  final _formKey = GlobalKey<FormState>();
  final _inicioKey = GlobalKey<FormFieldState<DateTime>>();
  final _devolucionKey = GlobalKey<FormFieldState<DateTime>>();

  late int _equipoId = widget.equipoId;
  ({Equipo equipo, DateTime inicio, DateTime devolucion})? _resumen;

  void _revisarSolicitud(List<Equipo> equipos) {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _resumen = (
        equipo: equipos.firstWhere((e) => e.id == _equipoId),
        inicio: _inicioKey.currentState!.value!,
        devolucion: _devolucionKey.currentState!.value!,
      );
    });
  }

  Future<void> _enviar(SolicitudPrestamoViewModel vm) async {
    final resumen = _resumen!;
    final prestamo = await vm.enviar(
      equipoId: resumen.equipo.id!,
      inicio: resumen.inicio,
      devolucion: resumen.devolucion,
    );
    if (!mounted) return;
    if (prestamo == null) {
      mostrarMensaje(context, vm.error ?? 'No se pudo enviar la solicitud.');
      return;
    }
    context.read<PrestamosViewModel>().agregar(prestamo);
    mostrarMensaje(context, 'Solicitud enviada. El encargado la revisará.');
    // Se cierra el formulario para que la pestaña Catálogo no lo conserve
    // abierto (evita enviar la misma solicitud dos veces).
    final router = GoRouter.of(context);
    router.pop();
    router.go('/prestamos');
  }

  Future<void> _elegirFecha(
    FormFieldState<DateTime> campo,
    String etiqueta,
    DateTime hoy,
  ) async {
    final primero = DateUtils.dateOnly(hoy);
    final inicial = campo.value ?? _inicioKey.currentState?.value ?? primero;
    final fecha = await showDatePicker(
      context: context,
      initialDate: inicial.isBefore(primero) ? primero : inicial,
      firstDate: primero,
      lastDate: primero.add(const Duration(days: 365)),
      initialEntryMode: DatePickerEntryMode.calendarOnly,
      helpText: etiqueta,
      cancelText: 'Cancelar',
      confirmText: 'Aceptar',
    );
    if (!campo.mounted || fecha == null) return;
    campo.didChange(fecha);
    // Si ya se mostró un error, se vuelve a validar para quitarlo al corregir.
    for (final clave in [_inicioKey, _devolucionKey]) {
      if (clave.currentState?.hasError ?? false) clave.currentState!.validate();
    }
  }

  Widget _campoFecha({
    required GlobalKey<FormFieldState<DateTime>> key,
    required String etiqueta,
    required FormFieldValidator<DateTime> validator,
    required DateTime hoy,
  }) {
    return FormField<DateTime>(
      key: key,
      validator: validator,
      builder: (campo) {
        final fecha = campo.value;
        return Semantics(
          button: true,
          child: InkWell(
            borderRadius: BorderRadius.circular(4),
            onTap: () => _elegirFecha(campo, etiqueta, hoy),
            child: InputDecorator(
              decoration: InputDecoration(
                labelText: etiqueta,
                border: const OutlineInputBorder(),
                suffixIcon: const Icon(Icons.calendar_today_outlined),
                errorText: campo.errorText,
                errorMaxLines: 2,
              ),
              child: Text(
                fecha == null ? 'Elegir fecha' : formatearFecha(fecha),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<SolicitudPrestamoViewModel>();
    final equipos = [
      for (final e in context.watch<CatalogoViewModel>().equipos)
        if (e.habilitado) e,
    ];
    final resumen = _resumen;

    return Scaffold(
      appBar: AppBar(title: const Text('Solicitud de préstamo')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Form(
                key: _formKey,
                onChanged: () {
                  if (_resumen != null) setState(() => _resumen = null);
                },
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    DropdownButtonFormField<int>(
                      initialValue: equipos.any((e) => e.id == _equipoId)
                          ? _equipoId
                          : null,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Equipo',
                        border: OutlineInputBorder(),
                      ),
                      items: [
                        for (final equipo in equipos)
                          DropdownMenuItem(
                            value: equipo.id,
                            child: Text('${equipo.nombre} (${equipo.codigo})'),
                          ),
                      ],
                      onChanged: (id) => setState(() => _equipoId = id!),
                      validator: (id) =>
                          id == null ? 'Selecciona un equipo.' : null,
                    ),
                    const SizedBox(height: 16),
                    _campoFecha(
                      key: _inicioKey,
                      etiqueta: 'Fecha de inicio',
                      hoy: vm.hoy,
                      validator: (fecha) => fecha == null
                          ? 'Selecciona la fecha de inicio.'
                          : null,
                    ),
                    const SizedBox(height: 16),
                    _campoFecha(
                      key: _devolucionKey,
                      etiqueta: 'Fecha de devolución',
                      hoy: vm.hoy,
                      validator: (fecha) {
                        if (fecha == null) {
                          return 'Selecciona la fecha de devolución.';
                        }
                        final inicio = _inicioKey.currentState?.value;
                        if (inicio != null && fecha.isBefore(inicio)) {
                          return 'La devolución debe ser el mismo día del inicio o posterior.';
                        }
                        if (inicio != null &&
                            fecha.difference(inicio).inDays > 30) {
                          return 'Un préstamo dura como máximo 30 días.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 24),
                    OutlinedButton(
                      onPressed: vm.enviando
                          ? null
                          : () => _revisarSolicitud(equipos),
                      child: const Text('Revisar solicitud'),
                    ),
                    if (resumen != null) ...[
                      const SizedBox(height: 24),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Resumen de la solicitud',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(height: 8),
                              Text('Equipo: ${resumen.equipo.nombre}'),
                              Text(
                                'Laboratorio: ${resumen.equipo.laboratorio}',
                              ),
                              Text('Inicio: ${formatearFecha(resumen.inicio)}'),
                              Text(
                                'Devolución: ${formatearFecha(resumen.devolucion)}',
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      FilledButton.icon(
                        onPressed: vm.enviando ? null : () => _enviar(vm),
                        icon: vm.enviando
                            ? const SizedBox.square(
                                dimension: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.send_outlined),
                        label: const Text('Enviar solicitud'),
                      ),
                    ],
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
