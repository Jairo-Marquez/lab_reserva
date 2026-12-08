import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/validaciones.dart';
import '../../data/models/equipo.dart';
import '../widgets/estado_equipo_chip.dart';
import 'catalogo_viewmodel.dart';
import 'equipo_form_viewmodel.dart';

/// Alta (/catalogo/nuevo) y edición (/catalogo/equipo/:id/editar) de equipos.
class EquipoFormView extends StatefulWidget {
  const EquipoFormView({super.key});

  @override
  State<EquipoFormView> createState() => _EquipoFormViewState();
}

class _EquipoFormViewState extends State<EquipoFormView> {
  final _formKey = GlobalKey<FormState>();
  late final Equipo? _original = context.read<EquipoFormViewModel>().original;
  late final _codigo = TextEditingController(text: _original?.codigo);
  late final _nombre = TextEditingController(text: _original?.nombre);
  late final _categoria = TextEditingController(text: _original?.categoria);
  late final _laboratorio = TextEditingController(text: _original?.laboratorio);
  late final _descripcion = TextEditingController(text: _original?.descripcion);
  late String _estado = _original?.estado ?? Equipo.estadoDisponible;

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

  Future<void> _guardar(EquipoFormViewModel vm) async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final guardado = await vm.guardar(
      Equipo(
        id: _original?.id,
        codigo: _codigo.text.toUpperCase(),
        nombre: _nombre.text,
        categoria: _categoria.text,
        laboratorio: _laboratorio.text,
        descripcion: _descripcion.text,
        estado: _estado,
      ),
    );
    if (!mounted) return;
    if (guardado == null) {
      mostrarMensaje(context, vm.error ?? 'No se pudo guardar.');
      return;
    }
    await context.read<CatalogoViewModel>().cargar();
    if (mounted) {
      mostrarMensaje(context, 'Equipo guardado en la nube.');
      context.pop();
    }
  }

  Widget _campo(
    TextEditingController controlador,
    String etiqueta, {
    FormFieldValidator<String>? validator = validarObligatorio,
    int lineas = 1,
    TextCapitalization mayusculas = TextCapitalization.sentences,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controlador,
        maxLines: lineas,
        textCapitalization: mayusculas,
        decoration: InputDecoration(
          labelText: etiqueta,
          border: const OutlineInputBorder(),
        ),
        validator: validator,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<EquipoFormViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: Text(vm.esNuevo ? 'Nuevo equipo' : 'Editar equipo'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _campo(
              _codigo,
              'Código de inventario (ej. ELE-005)',
              validator: (v) => validarCodigoEquipo(v?.toUpperCase()),
              mayusculas: TextCapitalization.characters,
            ),
            _campo(_nombre, 'Nombre'),
            _campo(_categoria, 'Categoría'),
            _campo(_laboratorio, 'Laboratorio'),
            _campo(_descripcion, 'Descripción', validator: null, lineas: 3),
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
              onPressed: vm.guardando ? null : () => _guardar(vm),
              icon: vm.guardando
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
