import 'package:material_ui/material_ui.dart';

/// Foto de un equipo desde Cloudinary, con indicador de carga y un aviso
/// si no se puede descargar.
class FotoEquipo extends StatelessWidget {
  const FotoEquipo({super.key, required this.url, this.alto = 200});

  final String url;
  final double alto;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        height: alto,
        width: double.infinity,
        child: Image.network(
          url,
          fit: BoxFit.cover,
          loadingBuilder: (context, hijo, progreso) {
            if (progreso == null) return hijo;
            final total = progreso.expectedTotalBytes;
            return ColoredBox(
              color: colores.surfaceContainerHighest,
              child: Center(
                child: CircularProgressIndicator(
                  value: total == null
                      ? null
                      : progreso.cumulativeBytesLoaded / total,
                ),
              ),
            );
          },
          errorBuilder: (context, _, _) => ColoredBox(
            color: colores.surfaceContainerHighest,
            child: const Center(child: Text('No se pudo cargar la foto.')),
          ),
        ),
      ),
    );
  }
}
