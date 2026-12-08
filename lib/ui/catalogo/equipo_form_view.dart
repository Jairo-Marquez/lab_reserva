import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/validaciones.dart';
import '../../data/models/equipo.dart';
import '../mapa/mapa_osm.dart';
import '../widgets/estado_equipo_chip.dart';
import '../widgets/foto_equipo.dart';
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

  Future<void> _elegirFoto(EquipoFormViewModel vm, ImageSource origen) async {
    final XFile? imagen;
    try {
      imagen = await ImagePicker().pickImage(
        source: origen,
        maxWidth: 1600,
        imageQuality: 80,
      );
    } catch (_) {
      if (mounted) {
        mostrarMensaje(context, 'No se pudo abrir la cámara o la galería.');
      }
      return;
    }
    if (imagen == null) return;
    final error = await vm.subirFoto(await imagen.readAsBytes(), imagen.name);
    if (mounted) {
      mostrarMensaje(context, error ?? 'Foto subida a Cloudinary.');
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
            _SeccionFoto(vm: vm, onElegir: (origen) => _elegirFoto(vm, origen)),
            const SizedBox(height: 24),
            _SeccionUbicacion(vm: vm),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: vm.ocupado ? null : () => _guardar(vm),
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

class _SeccionFoto extends StatelessWidget {
  const _SeccionFoto({required this.vm, required this.onElegir});

  final EquipoFormViewModel vm;
  final ValueChanged<ImageSource> onElegir;

  @override
  Widget build(BuildContext context) {
    final url = vm.fotoUrl;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Foto (Cloudinary)',
          style: Theme.of(context).textTheme.titleSmall,
        ),
        const SizedBox(height: 8),
        if (!vm.fotosConfiguradas)
          const Text('Cloudinary no está configurado en esta compilación.')
        else ...[
          if (url != null) FotoEquipo(url: url, alto: 180),
          if (vm.subiendoFoto) ...[
            const SizedBox(height: 8),
            const LinearProgressIndicator(),
            const SizedBox(height: 4),
            const Text('Subiendo foto a Cloudinary...'),
          ],
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: vm.ocupado
                    ? null
                    : () => onElegir(ImageSource.camera),
                icon: const Icon(Icons.photo_camera_outlined),
                label: const Text('Tomar foto'),
              ),
              OutlinedButton.icon(
                onPressed: vm.ocupado
                    ? null
                    : () => onElegir(ImageSource.gallery),
                icon: const Icon(Icons.photo_library_outlined),
                label: const Text('Galería'),
              ),
              if (url != null)
                TextButton(
                  onPressed: vm.ocupado ? null : vm.quitarFoto,
                  child: const Text('Quitar foto'),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class _SeccionUbicacion extends StatelessWidget {
  const _SeccionUbicacion({required this.vm});

  final EquipoFormViewModel vm;

  @override
  Widget build(BuildContext context) {
    final lat = vm.latitud;
    final lng = vm.longitud;
    final punto = lat == null || lng == null ? null : LatLng(lat, lng);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Ubicación para recogerlo',
          style: Theme.of(context).textTheme.titleSmall,
        ),
        Text(
          punto == null
              ? 'Toca el mapa para marcar el laboratorio.'
              : '${punto.latitude.toStringAsFixed(5)}, '
                    '${punto.longitude.toStringAsFixed(5)}',
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: SizedBox(
            height: 240,
            child: MapaOsm(
              centro: punto ?? centroCampus,
              onTap: (p) => vm.ubicar(p.latitude, p.longitude),
              marcadores: [if (punto != null) pin(punto)],
            ),
          ),
        ),
        if (punto != null)
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: vm.quitarUbicacion,
              child: const Text('Quitar ubicación'),
            ),
          ),
      ],
    );
  }
}
