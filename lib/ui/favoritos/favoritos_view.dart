import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/formato.dart';
import '../widgets/estado_equipo_chip.dart';
import 'favoritos_viewmodel.dart';

/// Pestaña de favoritos (ruta /favoritos). Lee la base local SQLite,
/// así que funciona sin conexión.
class FavoritosView extends StatelessWidget {
  const FavoritosView({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<FavoritosViewModel>();

    return Scaffold(
      appBar: AppBar(title: const Text('Favoritos')),
      body: !vm.cargado
          ? const Center(child: CircularProgressIndicator())
          : vm.favoritos.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Text(
                  vm.error ??
                      'Marca equipos con el corazón en su ficha para '
                          'tenerlos a mano aquí, incluso sin Internet.',
                  textAlign: TextAlign.center,
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  'Guardados en este teléfono. Desliza para quitar.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 8),
                for (final favorito in vm.favoritos)
                  Dismissible(
                    key: ValueKey(favorito.equipoId),
                    direction: DismissDirection.endToStart,
                    background: Container(
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.only(right: 24),
                      color: Theme.of(context).colorScheme.errorContainer,
                      child: const Icon(Icons.delete_outline),
                    ),
                    onDismissed: (_) async {
                      await vm.quitar(favorito.equipoId);
                      if (context.mounted) {
                        mostrarMensaje(context, 'Quitado de favoritos.');
                      }
                    },
                    child: Card(
                      child: ListTile(
                        leading: const CircleAvatar(
                          child: Icon(Icons.favorite),
                        ),
                        title: Text(favorito.nombre),
                        subtitle: Text(
                          '${favorito.codigo} · ${favorito.laboratorio}\n'
                          'Guardado el ${formatearFecha(favorito.guardadoEn)}',
                        ),
                        isThreeLine: true,
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () =>
                            context.go('/catalogo/equipo/${favorito.equipoId}'),
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}
