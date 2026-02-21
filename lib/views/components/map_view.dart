import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:taller/controllers/map_controller.dart';
import 'package:taller/models/providers/sede_provider.dart';
import '../../models/sede.dart';

class MapaConMarcadores extends StatefulWidget {
  final Function(Sede) onSeleccionado;
  const MapaConMarcadores({super.key, required this.onSeleccionado});

  @override
  State<StatefulWidget> createState() => _MapaConMarcadoresState();
}

class _MapaConMarcadoresState extends State<MapaConMarcadores> {
  GoogleMapController? _mapController;
  final MapController _controller = MapController();
  List<Sede> sedes = [];
  Position? _posicionActual;
  Set<Marker> _marcadores = {};
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _obtenerUbicacionYMostrarMarcadores();
  }

  Future<void> _obtenerUbicacionYMostrarMarcadores() async {
    Position posicion = await _controller.obtenerUbicacionActual();
    print('📍 Ubicación actual: $posicion');

    final sedesList = await SedeProvider.instance.getRegistros();
    List<Sede> lugaresCercanos = _controller.obtenerLugaresCercanos(
      posicion,
      sedesList,
    );

    setState(() {
      _posicionActual = posicion;
      sedes = sedesList;
      _marcadores =
          lugaresCercanos.map((lugar) {
            return Marker(
              markerId: MarkerId(lugar.nombre),
              position: lugar.ubicacion,
              infoWindow: InfoWindow(
                title: lugar.nombre,
                snippet: "Haz clic para más información",
                onTap: () {
                  _mostrarDetalleLugar(lugar);
                  widget.onSeleccionado(lugar);
                },
              ),
            );
          }).toSet();
      isLoading = false;
    });

    // Mover la cámara cuando el mapa esté listo
    if (_mapController != null) {
      _mapController!.animateCamera(
        CameraUpdate.newLatLngZoom(
          LatLng(posicion.latitude, posicion.longitude),
          14.0,
        ),
      );
    }
  }

  void _mostrarDetalleLugar(Sede lugar) {
    final estaAbierto = SedeProvider.instance.getHorarioActual(lugar, DateTime.now()).isNotEmpty;

    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text(lugar.nombre),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: "Dirección: ",
                      ),
                      TextSpan(
                          text: lugar.direccion
                      )
                    ],
                  ),
                ),
                SizedBox(height: 10,),
                Text(estaAbierto ? "ABIERTO AHORA" : "CERRADO", style: TextStyle(color: estaAbierto ? Colors.green : Colors.redAccent),)
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text("Seleccionar"),
              ),
            ],
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return isLoading
        ? Center(child: CircularProgressIndicator())
        : GoogleMap(
          initialCameraPosition:
              _posicionActual != null
                  ? CameraPosition(
                    target: LatLng(
                      _posicionActual!.latitude,
                      _posicionActual!.longitude,
                    ),
                zoom: 10.0
                  )
                  : CameraPosition(target: LatLng(0, 0), zoom: 2),
          onMapCreated: (controller) {
            _mapController = controller;
            if (_posicionActual != null) {
              _mapController!.animateCamera(
                CameraUpdate.newLatLngZoom(
                  LatLng(_posicionActual!.latitude, _posicionActual!.longitude),
                  12.0,
                ),
              );
            }
          },
          markers: _marcadores,
        );
  }
}
