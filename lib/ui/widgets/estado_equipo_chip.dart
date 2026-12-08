import 'package:material_ui/material_ui.dart';

import '../../data/models/equipo.dart';

/// Etiqueta de estado: mantenimiento/baja, o disponibilidad en las fechas.
class EstadoEquipoChip extends StatelessWidget {
  const EstadoEquipoChip({super.key, required this.equipo, this.ocupado});

  final Equipo equipo;

  /// null si no se consultaron fechas.
  final bool? ocupado;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    final (String texto, Color fondo, Color frente) = !equipo.habilitado
        ? (
            equipo.estadoLegible,
            colores.surfaceContainerHighest,
            colores.onSurfaceVariant,
          )
        : ocupado == true
        ? ('Ocupado', colores.errorContainer, colores.onErrorContainer)
        : ('Disponible', colores.primaryContainer, colores.onPrimaryContainer);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: fondo,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        texto,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(color: frente),
      ),
    );
  }
}

/// Mensaje de carga fallida con botón para reintentar.
class ErrorConReintento extends StatelessWidget {
  const ErrorConReintento({
    super.key,
    required this.mensaje,
    required this.onReintentar,
  });

  final String mensaje;
  final VoidCallback onReintentar;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off_outlined, size: 48),
            const SizedBox(height: 12),
            Text(mensaje, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: onReintentar,
              child: const Text('Reintentar'),
            ),
          ],
        ),
      ),
    );
  }
}

void mostrarMensaje(BuildContext context, String mensaje) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(mensaje)));
}
