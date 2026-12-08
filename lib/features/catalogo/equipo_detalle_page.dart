import 'package:material_ui/material_ui.dart';

import '../../core/errores.dart';
import '../../core/formato.dart';
import 'catalogo_page.dart';
import 'catalogo_repository.dart';
import 'equipo.dart';
import 'equipo_form_page.dart';

/// Ficha de un equipo. El encargado puede editarlo o eliminarlo.
/// Devuelve `true` al cerrar si el equipo cambió.
class EquipoDetallePage extends StatefulWidget {
  const EquipoDetallePage({
    super.key,
    required this.equipo,
    required this.esEncargado,
    this.rango,
    this.ocupado,
  });

  final Equipo equipo;
  final bool esEncargado;
  final DateTimeRange? rango;
  final bool? ocupado;

  @override
  State<EquipoDetallePage> createState() => _EquipoDetallePageState();
}

class _EquipoDetallePageState extends State<EquipoDetallePage> {
  Equipo get _equipo => widget.equipo;

  Future<void> _editar() async {
    final guardado = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => EquipoFormPage(equipo: _equipo)),
    );
    if (guardado == true && mounted) Navigator.of(context).pop(true);
  }

  Future<void> _eliminar() async {
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar equipo'),
        content: Text('¿Eliminar «${_equipo.nombre}» del catálogo?'),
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
    if (confirmado != true || !mounted) return;
    try {
      await CatalogoRepository().eliminar(_equipo.id!);
      if (mounted) Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(mensajeDeError(error))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final rango = widget.rango;

    return Scaffold(
      appBar: AppBar(
        title: Text(_equipo.nombre),
        actions: [
          if (widget.esEncargado) ...[
            IconButton(
              tooltip: 'Editar',
              icon: const Icon(Icons.edit_outlined),
              onPressed: _editar,
            ),
            IconButton(
              tooltip: 'Eliminar',
              icon: const Icon(Icons.delete_outline),
              onPressed: _eliminar,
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
                child: Text(
                  _equipo.nombre,
                  style: tema.textTheme.headlineSmall,
                ),
              ),
              EstadoEquipoChip(equipo: _equipo, ocupado: widget.ocupado),
            ],
          ),
          const SizedBox(height: 16),
          _Dato(icono: Icons.qr_code, titulo: 'Código', valor: _equipo.codigo),
          _Dato(
            icono: Icons.category_outlined,
            titulo: 'Categoría',
            valor: _equipo.categoria,
          ),
          _Dato(
            icono: Icons.location_on_outlined,
            titulo: 'Laboratorio',
            valor: _equipo.laboratorio,
          ),
          _Dato(
            icono: Icons.info_outline,
            titulo: 'Estado',
            valor: _equipo.estadoLegible,
          ),
          if (_equipo.descripcion.isNotEmpty)
            _Dato(
              icono: Icons.notes,
              titulo: 'Descripción',
              valor: _equipo.descripcion,
            ),
          if (rango != null && _equipo.habilitado)
            _Dato(
              icono: Icons.date_range,
              titulo:
                  'Del ${formatearFecha(rango.start)} al ${formatearFecha(rango.end)}',
              valor: widget.ocupado == true
                  ? 'Ya está prestado en esas fechas.'
                  : 'Libre en esas fechas.',
            ),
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
