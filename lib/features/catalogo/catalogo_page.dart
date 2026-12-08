import 'package:material_ui/material_ui.dart';

import '../../core/errores.dart';
import '../../core/formato.dart';
import '../auth/auth_service.dart';
import '../perfil/perfil.dart';
import 'catalogo_repository.dart';
import 'equipo.dart';
import 'equipo_detalle_page.dart';
import 'equipo_form_page.dart';

/// Pantalla principal: catálogo de equipos con búsqueda, filtro por
/// categoría y consulta de disponibilidad por fechas.
class CatalogoPage extends StatefulWidget {
  const CatalogoPage({super.key, required this.authService});

  final AuthService authService;

  @override
  State<CatalogoPage> createState() => _CatalogoPageState();
}

class _CatalogoPageState extends State<CatalogoPage> {
  final _repositorio = CatalogoRepository();
  final _perfiles = PerfilRepository();
  final _busqueda = TextEditingController();

  Perfil? _perfil;
  List<Equipo> _equipos = const [];
  String? _categoria;
  DateTimeRange? _rango;
  Set<int>? _ocupados;
  bool _cargando = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  @override
  void dispose() {
    _busqueda.dispose();
    super.dispose();
  }

  Future<void> _cargar() async {
    setState(() {
      _cargando = true;
      _error = null;
    });
    try {
      final resultados = await Future.wait([
        _perfiles.obtenerActual(),
        _repositorio.listar(),
      ]);
      final rango = _rango;
      final ocupados = rango == null
          ? null
          : await _repositorio.ocupadosEntre(rango.start, rango.end);
      if (!mounted) return;
      setState(() {
        _perfil = resultados[0] as Perfil;
        _equipos = resultados[1] as List<Equipo>;
        _ocupados = ocupados;
        if (_categoria != null &&
            !_equipos.any((e) => e.categoria == _categoria)) {
          _categoria = null;
        }
      });
    } catch (error) {
      if (mounted) setState(() => _error = mensajeDeError(error));
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  Future<void> _elegirRango() async {
    final hoy = DateUtils.dateOnly(DateTime.now());
    final rango = await showDateRangePicker(
      context: context,
      firstDate: hoy,
      lastDate: hoy.add(const Duration(days: 365)),
      initialDateRange: _rango,
      helpText: 'Fechas del préstamo',
      saveText: 'Consultar',
      cancelText: 'Cancelar',
    );
    if (rango == null) return;
    setState(() => _rango = rango);
    await _consultarDisponibilidad();
  }

  Future<void> _consultarDisponibilidad() async {
    final rango = _rango;
    if (rango == null) return;
    try {
      final ocupados = await _repositorio.ocupadosEntre(rango.start, rango.end);
      if (mounted) setState(() => _ocupados = ocupados);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(mensajeDeError(error))));
    }
  }

  void _quitarRango() => setState(() {
    _rango = null;
    _ocupados = null;
  });

  Future<void> _abrirFormulario([Equipo? equipo]) async {
    final guardado = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => EquipoFormPage(equipo: equipo)),
    );
    if (guardado == true) await _cargar();
  }

  Future<void> _abrirDetalle(Equipo equipo) async {
    final cambio = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => EquipoDetallePage(
          equipo: equipo,
          esEncargado: _perfil?.esEncargado ?? false,
          rango: _rango,
          ocupado: _ocupados?.contains(equipo.id),
        ),
      ),
    );
    if (cambio == true) await _cargar();
  }

  Future<void> _cerrarSesion() async {
    try {
      await widget.authService.cerrarSesion();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(mensajeDeError(error))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final perfil = _perfil;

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
      floatingActionButton: (perfil?.esEncargado ?? false)
          ? FloatingActionButton.extended(
              onPressed: () => _abrirFormulario(),
              icon: const Icon(Icons.add),
              label: const Text('Agregar equipo'),
            )
          : null,
      body: _construirCuerpo(context),
    );
  }

  Widget _construirCuerpo(BuildContext context) {
    if (_cargando && _perfil == null) {
      return const Center(child: CircularProgressIndicator());
    }
    final error = _error;
    if (error != null && _perfil == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.cloud_off_outlined, size: 48),
              const SizedBox(height: 12),
              Text(error, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              FilledButton(onPressed: _cargar, child: const Text('Reintentar')),
            ],
          ),
        ),
      );
    }

    final tema = Theme.of(context);
    final perfil = _perfil!;
    final categorias = {for (final e in _equipos) e.categoria}.toList()..sort();
    final visibles = filtrarEquipos(
      _equipos,
      texto: _busqueda.text,
      categoria: _categoria,
    );
    final rango = _rango;

    return RefreshIndicator(
      onRefresh: _cargar,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
        children: [
          Text('Hola, ${perfil.nombre}', style: tema.textTheme.titleLarge),
          Text(perfil.rolLegible, style: tema.textTheme.bodyMedium),
          const SizedBox(height: 16),
          TextField(
            controller: _busqueda,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: 'Buscar por nombre, código o laboratorio',
              prefixIcon: const Icon(Icons.search),
              border: const OutlineInputBorder(),
              suffixIcon: _busqueda.text.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Borrar búsqueda',
                      icon: const Icon(Icons.clear),
                      onPressed: () => setState(_busqueda.clear),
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
                  selected: _categoria == null,
                  onSelected: (_) => setState(() => _categoria = null),
                ),
                for (final categoria in categorias) ...[
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: Text(categoria),
                    selected: _categoria == categoria,
                    onSelected: (_) => setState(() => _categoria = categoria),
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
              onTap: _elegirRango,
              trailing: rango == null
                  ? const Icon(Icons.chevron_right)
                  : IconButton(
                      tooltip: 'Quitar fechas',
                      icon: const Icon(Icons.close),
                      onPressed: _quitarRango,
                    ),
            ),
          ),
          const SizedBox(height: 8),
          if (_cargando) const LinearProgressIndicator(),
          if (visibles.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 48),
              child: Text(
                _equipos.isEmpty
                    ? 'Todavía no hay equipos en el catálogo.'
                    : 'Ningún equipo coincide con la búsqueda.',
                textAlign: TextAlign.center,
              ),
            ),
          for (final equipo in visibles)
            _TarjetaEquipo(
              equipo: equipo,
              ocupado: _ocupados?.contains(equipo.id),
              onTap: () => _abrirDetalle(equipo),
            ),
        ],
      ),
    );
  }
}

class _TarjetaEquipo extends StatelessWidget {
  const _TarjetaEquipo({
    required this.equipo,
    required this.ocupado,
    required this.onTap,
  });

  final Equipo equipo;

  /// null si no se consultaron fechas.
  final bool? ocupado;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        onTap: onTap,
        leading: const CircleAvatar(child: Icon(Icons.memory)),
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

/// Etiqueta de estado: mantenimiento/baja, o disponibilidad en las fechas.
class EstadoEquipoChip extends StatelessWidget {
  const EstadoEquipoChip({super.key, required this.equipo, this.ocupado});

  final Equipo equipo;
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
