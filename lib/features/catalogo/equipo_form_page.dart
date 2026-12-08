import 'package:material_ui/material_ui.dart';

import '../../core/errores.dart';
import 'catalogo_repository.dart';
import 'equipo.dart';

/// Alta y edición de equipos (solo el encargado).
/// Devuelve `true` al cerrar si se guardó en Supabase.
class EquipoFormPage extends StatefulWidget {
  const EquipoFormPage({super.key, this.equipo});

  /// null para un equipo nuevo.
  final Equipo? equipo;

  @override
  State<EquipoFormPage> createState() => _EquipoFormPageState();
}

class _EquipoFormPageState extends State<EquipoFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final _codigo = TextEditingController(text: widget.equipo?.codigo);
  late final _nombre = TextEditingController(text: widget.equipo?.nombre);
  late final _categoria = TextEditingController(text: widget.equipo?.categoria);
  late final _laboratorio = TextEditingController(
    text: widget.equipo?.laboratorio,
  );
  late final _descripcion = TextEditingController(
    text: widget.equipo?.descripcion,
  );
  late String _estado = widget.equipo?.estado ?? Equipo.estadoDisponible;
  bool _guardando = false;

  @override
  void dispose() {
    for (final controlador in [
      _codigo,
      _nombre,
      _categoria,
      _laboratorio,
      _descripcion,
    ]) {
      controlador.dispose();
    }
    super.dispose();
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _guardando = true);
    try {
      await CatalogoRepository().guardar(
        Equipo(
          id: widget.equipo?.id,
          codigo: _codigo.text,
          nombre: _nombre.text,
          categoria: _categoria.text,
          laboratorio: _laboratorio.text,
          descripcion: _descripcion.text,
          estado: _estado,
        ),
      );
      if (mounted) Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(mensajeDeError(error))));
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  String? _obligatorio(String? valor) =>
      (valor == null || valor.trim().isEmpty) ? 'Campo obligatorio.' : null;

  Widget _campo(
    TextEditingController controlador,
    String etiqueta, {
    bool obligatorio = true,
    int lineas = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controlador,
        maxLines: lineas,
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(
          labelText: etiqueta,
          border: const OutlineInputBorder(),
        ),
        validator: obligatorio ? _obligatorio : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final esNuevo = widget.equipo == null;

    return Scaffold(
      appBar: AppBar(title: Text(esNuevo ? 'Nuevo equipo' : 'Editar equipo')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _campo(_codigo, 'Código de inventario (ej. ELE-005)'),
            _campo(_nombre, 'Nombre'),
            _campo(_categoria, 'Categoría'),
            _campo(_laboratorio, 'Laboratorio'),
            _campo(_descripcion, 'Descripción', obligatorio: false, lineas: 3),
            DropdownButtonFormField<String>(
              initialValue: _estado,
              decoration: const InputDecoration(
                labelText: 'Estado',
                border: OutlineInputBorder(),
              ),
              items: [
                for (final MapEntry(:key, :value) in Equipo.estados.entries)
                  DropdownMenuItem(value: key, child: Text(value)),
              ],
              onChanged: (valor) => setState(() => _estado = valor!),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _guardando ? null : _guardar,
              icon: _guardando
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.cloud_upload_outlined),
              label: const Text('Guardar en la nube'),
            ),
          ],
        ),
      ),
    );
  }
}
