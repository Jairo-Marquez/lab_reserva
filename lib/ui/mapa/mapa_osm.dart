import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

/// Campus Tiquipaya de Univalle (según OpenStreetMap).
const centroCampus = LatLng(-17.3314, -66.2257);

/// Mapa OpenStreetMap con flutter_map y la atribución visible que pide OSM.
class MapaOsm extends StatelessWidget {
  const MapaOsm({
    super.key,
    this.centro = centroCampus,
    this.zoom = 17,
    this.marcadores = const [],
    this.onTap,
    this.interactivo = true,
    this.controlador,
  });

  final LatLng centro;
  final double zoom;
  final List<Marker> marcadores;
  final void Function(LatLng punto)? onTap;
  final bool interactivo;
  final MapController? controlador;

  @override
  Widget build(BuildContext context) {
    return FlutterMap(
      mapController: controlador,
      options: MapOptions(
        initialCenter: centro,
        initialZoom: zoom,
        minZoom: 3,
        maxZoom: 19,
        onTap: onTap == null ? null : (_, punto) => onTap!(punto),
        interactionOptions: InteractionOptions(
          flags: interactivo ? InteractiveFlag.all : InteractiveFlag.none,
        ),
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.example.lab_reserva',
        ),
        MarkerLayer(markers: marcadores),
        SimpleAttributionLayer.singleLink(
          text: '© OpenStreetMap contributors',
          alignment: Alignment.bottomLeft,
          onTap: () =>
              launchUrl(Uri.parse('https://openstreetmap.org/copyright')),
        ),
      ],
    );
  }
}

/// Pin del mapa.
Marker pin(LatLng punto, {Color? color, String? texto, VoidCallback? onTap}) =>
    Marker(
      point: punto,
      width: 44,
      height: 44,
      alignment: Alignment.topCenter,
      child: GestureDetector(
        onTap: onTap,
        child: Stack(
          alignment: Alignment.topCenter,
          children: [
            Icon(
              Icons.location_on,
              size: 44,
              color: color ?? Colors.red.shade700,
            ),
            if (texto != null)
              Positioned(
                top: 6,
                child: Container(
                  width: 20,
                  height: 20,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    texto,
                    style: TextStyle(
                      color: color ?? Colors.red.shade700,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
