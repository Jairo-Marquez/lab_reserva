import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/formato.dart';
import '../../data/models/equipo.dart';
import '../sesion/sesion_viewmodel.dart';
import '../widgets/estado_equipo_chip.dart';
import 'catalogo_viewmodel.dart';

/// Pantalla principal: catálogo de equipos con búsqueda, filtro por
/// categoría y consulta de disponibilidad por fechas.
class CatalogoView extends StatefulWidget {
  const CatalogoView({super.key});

  @override
  State<CatalogoView> createState() => _CatalogoViewState();
}

class _CatalogoViewState extends State<CatalogoView> {
  late final _busqueda = TextEditingController(
    text: context.read<CatalogoViewModel>().texto,
  );

  @override
  void dispose() {
    _busqueda.dispose();
    super.dispose();
  }

  Future<void> _elegirRango(CatalogoViewModel vm) async {
    final hoy = DateUtils.dateOnly(DateTime.now());
    final rango = await showDateRangePicker(
      context: context,
      firstDate: hoy,
      lastDate: hoy.add(const Duration(days: 365)),
      initialDateRange: vm.rango,
      helpText: 'Fechas del préstamo',
      saveText: 'Consultar',
      cancelText: 'Cancelar',
    );
    if (rango == null) return;
    final error = await vm.consultarRango(rango);
    if (error != null && mounted) mostrarMensaje(context, error);
  }

  Future<void> _cerrarSesion() async {
    try {
      await context.read<SesionViewModel>().cerrarSesion();
    } catch (_) {
      if (mounted) mostrarMensaje(context, 'No se pudo cerrar la sesión.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final sesion = context.watch<SesionViewModel>();
    final vm = context.watch<CatalogoViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Catálogo de equipos'),
        actions: [
          IconButton(
            tooltip: 'Cerrar sesión',
            icon: const Icon(Icons.logout),
            onPressed: _cerrarSesion,
          ),
        ],
      ),
      floatingActionButton: sesion.esEncargado
          ? FloatingActionButton.extended(
              onPressed: () => context.push('/catalogo/nuevo'),
              icon: const Icon(Icons.add),
              label: const Text('Agregar equipo'),
            )
          : null,
      body: _cuerpo(context, sesion, vm),
    );
  }

  Widget _cuerpo(
    BuildContext context,
    SesionViewModel sesion,
    CatalogoViewModel vm,
  ) {
    final perfil = sesion.perfil;
    final errorPerfil = sesion.error;
    if (perfil == null && errorPerfil != null) {
      return ErrorConReintento(
        mensaje: errorPerfil,
        onReintentar: sesion.cargarPerfil,
      );
    }
    final error = vm.error;
    if (!vm.cargado && error != null) {
      return ErrorConReintento(mensaje: error, onReintentar: vm.cargar);
    }
    if (perfil == null || !vm.cargado) {
      return const Center(child: CircularProgressIndicator());
    }

    final tema = Theme.of(context);
    final visibles = vm.visibles;
    final rango = vm.rango;

    return RefreshIndicator(
      onRefresh: vm.cargar,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
        children: [
          Text('Hola, ${perfil.nombre}', style: tema.textTheme.titleLarge),
          Text(perfil.rolLegible, style: tema.textTheme.bodyMedium),
          const SizedBox(height: 16),
          TextField(
            controller: _busqueda,
            onChanged: vm.buscar,
            decoration: InputDecoration(
              hintText: 'Buscar por nombre, código o laboratorio',
              prefixIcon: const Icon(Icons.search),
              border: const OutlineInputBorder(),
              suffixIcon: vm.texto.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Borrar búsqueda',
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _busqueda.clear();
                        vm.buscar('');
                      },
                    ),
            ),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                ChoiceChip(
                  label: const Text('Todas'),
                  selected: vm.categoria == null,
                  onSelected: (_) => vm.filtrarCategoria(null),
                ),
                for (final categoria in vm.categorias) ...[
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: Text(categoria),
                    selected: vm.categoria == categoria,
                    onSelected: (_) => vm.filtrarCategoria(categoria),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          Card.outlined(
            child: ListTile(
              leading: const Icon(Icons.date_range),
              title: Text(
                rango == null
                    ? 'Consultar disponibilidad por fechas'
                    : '${formatearFecha(rango.start)} – ${formatearFecha(rango.end)}',
              ),
              subtitle: rango == null
                  ? null
                  : const Text('Disponibilidad para esas fechas'),
              onTap: () => _elegirRango(vm),
              trailing: rango == null
                  ? const Icon(Icons.chevron_right)
                  : IconButton(
                      tooltip: 'Quitar fechas',
                      icon: const Icon(Icons.close),
                      onPressed: vm.quitarRango,
                    ),
            ),
          ),
          const SizedBox(height: 8),
          if (vm.cargando) const LinearProgressIndicator(),
          if (visibles.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 48),
              child: Text(
                vm.equipos.isEmpty
                    ? 'Todavía no hay equipos en el catálogo.'
                    : 'Ningún equipo coincide con la búsqueda.',
                textAlign: TextAlign.center,
              ),
            ),
          for (final equipo in visibles)
            TarjetaEquipo(
              equipo: equipo,
              ocupado: vm.ocupado(equipo),
              onTap: () => context.push('/catalogo/equipo/${equipo.id}'),
            ),
        ],
      ),
    );
  }
}

class TarjetaEquipo extends StatelessWidget {
  const TarjetaEquipo({
    super.key,
    required this.equipo,
    required this.ocupado,
    required this.onTap,
  });

  final Equipo equipo;
  final bool? ocupado;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          foregroundImage: equipo.fotoUrl == null
              ? null
              : NetworkImage(equipo.fotoUrl!),
          child: const Icon(Icons.memory),
        ),
        title: Text(equipo.nombre),
        subtitle: Text(
          '${equipo.codigo} · ${equipo.categoria}\n${equipo.laboratorio}',
        ),
        isThreeLine: true,
        trailing: EstadoEquipoChip(equipo: equipo, ocupado: ocupado),
      ),
    );
  }
}
