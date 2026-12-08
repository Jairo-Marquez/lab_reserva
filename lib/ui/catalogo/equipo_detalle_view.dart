import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/formato.dart';
import '../favoritos/favoritos_viewmodel.dart';
import '../mapa/mapa_osm.dart';
import '../widgets/foto_equipo.dart';
import '../sesion/sesion_viewmodel.dart';
import '../widgets/estado_equipo_chip.dart';
import 'catalogo_viewmodel.dart';

/// Ficha de un equipo (ruta /catalogo/equipo/:id).
/// El encargado puede editarlo o eliminarlo.
class EquipoDetalleView extends StatelessWidget {
  const EquipoDetalleView({super.key, required this.equipoId});

  final int equipoId;

  Future<void> _eliminar(BuildContext context, CatalogoViewModel vm) async {
    final equipo = vm.equipo(equipoId)!;
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar equipo'),
        content: Text('¿Eliminar «${equipo.nombre}» del catálogo?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (confirmado != true || !context.mounted) return;
    final error = await vm.eliminar(equipo);
    if (!context.mounted) return;
    if (error != null) {
      mostrarMensaje(context, error);
    } else {
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<CatalogoViewModel>();
    final esEncargado = context.watch<SesionViewModel>().esEncargado;
    final equipo = vm.equipo(equipoId);

    if (equipo == null) {
      return Scaffold(
        appBar: AppBar(),
        body: vm.cargando
            ? const Center(child: CircularProgressIndicator())
            : const Center(child: Text('El equipo ya no existe.')),
      );
    }

    final tema = Theme.of(context);
    final esFavorito = context.watch<FavoritosViewModel>().esFavorito(equipoId);
    final rango = vm.rango;
    final ocupado = vm.ocupado(equipo);

    return Scaffold(
      floatingActionButton: !esEncargado && equipo.habilitado
          ? FloatingActionButton.extended(
              onPressed: () =>
                  context.push('/catalogo/equipo/$equipoId/solicitar'),
              icon: const Icon(Icons.assignment_add),
              label: const Text('Solicitar préstamo'),
            )
          : null,
      appBar: AppBar(
        title: Text(equipo.nombre),
        actions: [
          IconButton(
            tooltip: esFavorito
                ? 'Quitar de favoritos'
                : 'Guardar en favoritos',
            icon: Icon(esFavorito ? Icons.favorite : Icons.favorite_outline),
            onPressed: () async {
              final mensaje = await context.read<FavoritosViewModel>().alternar(
                equipo,
              );
              if (context.mounted) mostrarMensaje(context, mensaje);
            },
          ),
          if (esEncargado) ...[
            IconButton(
              tooltip: 'Editar',
              icon: const Icon(Icons.edit_outlined),
              onPressed: () =>
                  context.push('/catalogo/equipo/$equipoId/editar'),
            ),
            IconButton(
              tooltip: 'Eliminar',
              icon: const Icon(Icons.delete_outline),
              onPressed: () => _eliminar(context, vm),
            ),
          ],
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              Expanded(
                child: Text(equipo.nombre, style: tema.textTheme.headlineSmall),
              ),
              EstadoEquipoChip(equipo: equipo, ocupado: ocupado),
            ],
          ),
          const SizedBox(height: 16),
          if (equipo.fotoUrl case final url?) ...[
            FotoEquipo(url: url),
            const SizedBox(height: 8),
          ],
          _Dato(icono: Icons.qr_code, titulo: 'Código', valor: equipo.codigo),
          _Dato(
            icono: Icons.category_outlined,
            titulo: 'Categoría',
            valor: equipo.categoria,
          ),
          _Dato(
            icono: Icons.location_on_outlined,
            titulo: 'Laboratorio',
            valor: equipo.laboratorio,
          ),
          _Dato(
            icono: Icons.info_outline,
            titulo: 'Estado',
            valor: equipo.estadoLegible,
          ),
          if (equipo.descripcion.isNotEmpty)
            _Dato(
              icono: Icons.notes,
              titulo: 'Descripción',
              valor: equipo.descripcion,
            ),
          if (rango != null && equipo.habilitado)
            _Dato(
              icono: Icons.date_range,
              titulo:
                  'Del ${formatearFecha(rango.start)} al ${formatearFecha(rango.end)}',
              valor: ocupado == true
                  ? 'Ya está prestado en esas fechas.'
                  : 'Libre en esas fechas.',
            ),
          if (equipo.tieneUbicacion) ...[
            const SizedBox(height: 8),
            Text('Dónde recogerlo', style: tema.textTheme.titleSmall),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(
                height: 200,
                child: MapaOsm(
                  centro: LatLng(equipo.latitud!, equipo.longitud!),
                  zoom: 18,
                  interactivo: false,
                  marcadores: [pin(LatLng(equipo.latitud!, equipo.longitud!))],
                ),
              ),
            ),
          ],
          // Espacio para que el botón flotante no tape el contenido.
          const SizedBox(height: 80),
        ],
      ),
    );
  }
}

class _Dato extends StatelessWidget {
  const _Dato({required this.icono, required this.titulo, required this.valor});

  final IconData icono;
  final String titulo;
  final String valor;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icono),
      title: Text(titulo),
      subtitle: Text(valor),
    );
  }
}
