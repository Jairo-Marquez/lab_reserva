import 'package:material_ui/material_ui.dart';

class SolicitudPrestamoPage extends StatefulWidget {
  const SolicitudPrestamoPage({super.key});

  @override
  State<SolicitudPrestamoPage> createState() => _SolicitudPrestamoPageState();
}

class _SolicitudPrestamoPageState extends State<SolicitudPrestamoPage> {
  static const _equipos = ['Arduino Uno', 'Multímetro digital'];

  final _formKey = GlobalKey<FormState>();
  final _equipoKey = GlobalKey<FormFieldState<String>>();
  final _inicioKey = GlobalKey<FormFieldState<DateTime>>();
  final _devolucionKey = GlobalKey<FormFieldState<DateTime>>();

  ({String equipo, DateTime inicio, DateTime devolucion})? _resumen;

  String _formatearFecha(DateTime fecha) {
    final dia = fecha.day.toString().padLeft(2, '0');
    final mes = fecha.month.toString().padLeft(2, '0');
    return '$dia/$mes/${fecha.year}';
  }

  void _revisarSolicitud() {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _resumen = (
        equipo: _equipoKey.currentState!.value!,
        inicio: _inicioKey.currentState!.value!,
        devolucion: _devolucionKey.currentState!.value!,
      );
    });
  }

  Future<void> _elegirFecha(
    FormFieldState<DateTime> campo,
    String etiqueta,
  ) async {
    final fecha = await showDatePicker(
      context: context,
      initialDate:
          campo.value ?? _inicioKey.currentState?.value ?? DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime(2100, 12, 31),
      initialEntryMode: DatePickerEntryMode.calendarOnly,
      helpText: etiqueta,
      cancelText: 'Cancelar',
      confirmText: 'Aceptar',
    );

    if (campo.mounted && fecha != null) campo.didChange(fecha);
  }

  Widget _campoFecha({
    required GlobalKey<FormFieldState<DateTime>> key,
    required String etiqueta,
    required FormFieldValidator<DateTime> validator,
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
            onTap: () => _elegirFecha(campo, etiqueta),
            child: InputDecorator(
              decoration: InputDecoration(
                labelText: etiqueta,
                border: const OutlineInputBorder(),
                suffixIcon: const Icon(Icons.calendar_today_outlined),
                errorText: campo.errorText,
                errorMaxLines: 2,
              ),
              child: Text(
                fecha == null ? 'Elegir fecha' : _formatearFecha(fecha),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final resumen = _resumen;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text('Solicitud de préstamo'),
      ),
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
                    DropdownButtonFormField<String>(
                      key: _equipoKey,
                      decoration: const InputDecoration(
                        labelText: 'Equipo',
                        border: OutlineInputBorder(),
                      ),
                      items: [
                        for (final equipo in _equipos)
                          DropdownMenuItem(value: equipo, child: Text(equipo)),
                      ],
                      onChanged: (_) {},
                      validator: (equipo) =>
                          equipo == null ? 'Selecciona un equipo.' : null,
                    ),
                    const SizedBox(height: 16),
                    _campoFecha(
                      key: _inicioKey,
                      etiqueta: 'Fecha de inicio',
                      validator: (fecha) => fecha == null
                          ? 'Selecciona la fecha de inicio.'
                          : null,
                    ),
                    const SizedBox(height: 16),
                    _campoFecha(
                      key: _devolucionKey,
                      etiqueta: 'Fecha de devolución',
                      validator: (fecha) {
                        if (fecha == null) {
                          return 'Selecciona la fecha de devolución.';
                        }
                        final inicio = _inicioKey.currentState?.value;
                        if (inicio != null && fecha.isBefore(inicio)) {
                          return 'La devolución debe ser el mismo día del inicio o posterior.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: _revisarSolicitud,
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
                                'Solicitud de ejemplo',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(height: 8),
                              Text('Equipo: ${resumen.equipo}'),
                              Text(
                                'Inicio: ${_formatearFecha(resumen.inicio)}',
                              ),
                              Text(
                                'Devolución: ${_formatearFecha(resumen.devolucion)}',
                              ),
                            ],
                          ),
                        ),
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
