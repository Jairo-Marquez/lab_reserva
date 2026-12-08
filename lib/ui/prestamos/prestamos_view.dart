import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/formato.dart';
import '../../data/models/prestamo.dart';
import '../sesion/sesion_viewmodel.dart';
import '../widgets/estado_equipo_chip.dart';
import 'prestamos_viewmodel.dart';

/// Pestaña de préstamos (ruta /prestamos).
/// Estudiante: sus solicitudes. Encargado: todas, con acciones para
/// aprobar, rechazar, entregar y recibir la devolución.
class PrestamosView extends StatelessWidget {
  const PrestamosView({super.key});

  Future<void> _cambiar(
    BuildContext context,
    PrestamosViewModel vm,
    Prestamo prestamo,
    String estado,
  ) async {
    final error = await vm.cambiarEstado(prestamo, estado);
    if (!context.mounted) return;
    mostrarMensaje(
      context,
      error ??
          '${prestamo.equipoNombre}: ${Prestamo.estados[estado]!.toLowerCase()}.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final esEncargado = context.watch<SesionViewModel>().esEncargado;
    final vm = context.watch<PrestamosViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: Text(esEncargado ? 'Solicitudes de préstamo' : 'Mis préstamos'),
      ),
      body: _cuerpo(context, vm, esEncargado),
    );
  }

  Widget _cuerpo(
    BuildContext context,
    PrestamosViewModel vm,
    bool esEncargado,
  ) {
    final error = vm.error;
    if (!vm.cargado && error != null) {
      return ErrorConReintento(mensaje: error, onReintentar: vm.cargar);
    }
    if (!vm.cargado) return const Center(child: CircularProgressIndicator());

    final visibles = vm.visibles;
    return RefreshIndicator(
      onRefresh: vm.cargar,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          SegmentedButton<FiltroPrestamos>(
            showSelectedIcon: false,
            segments: [
              for (final (filtro, nombre) in const [
                (FiltroPrestamos.pendientes, 'Pendientes'),
                (FiltroPrestamos.activos, 'Activos'),
                (FiltroPrestamos.historial, 'Historial'),
              ])
                ButtonSegment(
                  value: filtro,
                  label: Text('$nombre (${vm.cuantos(filtro)})'),
                ),
            ],
            selected: {vm.filtro},
            onSelectionChanged: (s) => vm.filtrar(s.first),
          ),
          const SizedBox(height: 8),
          if (vm.cargando) const LinearProgressIndicator(),
          if (visibles.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 48),
              child: Text(switch (vm.filtro) {
                FiltroPrestamos.pendientes =>
                  esEncargado ? 'No hay solicitudes por revisar.' : 'No tienes solicitudes pendientes. Pide un equipo desde el catálogo.',
                FiltroPrestamos.activos => 'No hay préstamos activos.',
                FiltroPrestamos.historial => 'Todavía no hay historial.',
              }, textAlign: TextAlign.center),
            ),
          for (final prestamo in visibles)
            _TarjetaPrestamo(
              prestamo: prestamo,
              esEncargado: esEncargado,
              ocupado: vm.actualizando(prestamo),
              onCambiar: (estado) => _cambiar(context, vm, prestamo, estado),
            ),
        ],
      ),
    );
  }
}

class _TarjetaPrestamo extends StatelessWidget {
  const _TarjetaPrestamo({
    required this.prestamo,
    required this.esEncargado,
    required this.ocupado,
    required this.onCambiar,
  });

  final Prestamo prestamo;
  final bool esEncargado;
  final bool ocupado;
  final ValueChanged<String> onCambiar;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final colores = tema.colorScheme;
    final (Color fondo, Color frente) = switch (prestamo.estado) {
      Prestamo.pendiente => (
        colores.tertiaryContainer,
        colores.onTertiaryContainer,
      ),
      Prestamo.rechazado => (colores.errorContainer, colores.onErrorContainer),
      Prestamo.devuelto => (
        colores.surfaceContainerHighest,
        colores.onSurfaceVariant,
      ),
      _ => (colores.primaryContainer, colores.onPrimaryContainer),
    };

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    prestamo.equipoNombre,
                    style: tema.textTheme.titleMedium,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: fondo,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    prestamo.estadoLegible,
                    style: tema.textTheme.labelMedium?.copyWith(color: frente),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '${prestamo.equipoCodigo} · del ${formatearFecha(prestamo.fechaInicio)} '
              'al ${formatearFecha(prestamo.fechaDevolucion)}',
            ),
            if (esEncargado) Text('Solicita: ${prestamo.estudianteNombre}'),
            if (esEncargado && prestamo.siguientes.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  for (final estado in prestamo.siguientes)
                    estado == Prestamo.rechazado
                        ? OutlinedButton(
                            onPressed: ocupado ? null : () => onCambiar(estado),
                            child: Text(accionHacia(estado)),
                          )
                        : FilledButton.tonal(
                            onPressed: ocupado ? null : () => onCambiar(estado),
                            child: Text(accionHacia(estado)),
                          ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
