import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../data/models/equipo.dart';
import '../catalogo/catalogo_viewmodel.dart';
import '../widgets/estado_equipo_chip.dart';
import 'mapa_osm.dart';

/// Pestaña del mapa (ruta /mapa): dónde se recoge cada equipo.
/// Un marcador por laboratorio con el número de equipos; al tocarlo se
/// listan y se puede abrir la ficha.
class MapaView extends StatelessWidget {
  const MapaView({super.key});

  void _mostrarEquipos(BuildContext context, List<Equipo> equipos) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (hoja) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.only(bottom: 16),
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                equipos.first.laboratorio,
                style: Theme.of(hoja).textTheme.titleMedium,
              ),
            ),
            for (final equipo in equipos)
              ListTile(
                leading: const Icon(Icons.memory),
                title: Text(equipo.nombre),
                subtitle: Text(equipo.codigo),
                trailing: EstadoEquipoChip(equipo: equipo),
                onTap: () {
                  Navigator.pop(hoja);
                  context.go('/catalogo/equipo/${equipo.id}');
                },
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<CatalogoViewModel>();
    final grupos = agruparPorUbicacion(vm.equipos);
    final sinUbicacion = vm.equipos.where((e) => !e.tieneUbicacion).length;

    return Scaffold(
      appBar: AppBar(title: const Text('Mapa de laboratorios')),
      body: Column(
        children: [
          if (vm.cargando) const LinearProgressIndicator(),
          if (vm.cargado)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: Text(
                grupos.isEmpty
                    ? 'Ningún equipo tiene ubicación todavía.'
                    : 'Toca un marcador para ver los equipos del laboratorio.'
                          '${sinUbicacion > 0 ? ' $sinUbicacion sin ubicación.' : ''}',
              ),
            ),
          Expanded(
            child: MapaOsm(
              zoom: 18,
              marcadores: [
                for (final MapEntry(key: (lat, lng), value: equipos)
                    in grupos.entries)
                  pin(
                    LatLng(lat, lng),
                    texto: '${equipos.length}',
                    onTap: () => _mostrarEquipos(context, equipos),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
