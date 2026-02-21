import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:mongo_dart/mongo_dart.dart' as mongo;
import 'package:taller/models/providers/recorrido_provider.dart';
import 'package:taller/models/providers/usuario_provider.dart';
import 'package:taller/models/recorrido.dart';
import 'package:geocoding/geocoding.dart';

class SeguimientoRecorridoScreen extends StatefulWidget {
  const SeguimientoRecorridoScreen({super.key});

  @override
  State<StatefulWidget> createState() => _SeguimientoRecorridoScreenState();
}

class _SeguimientoRecorridoScreenState
    extends State<SeguimientoRecorridoScreen> {
  final Completer<GoogleMapController> _controller = Completer();
  final List<LatLng> _recorrido = [];
  Position? _posicionActual;
  String _calleActual = "Cargando ubicación...";
  String _puntoInicial = "N/A";
  String _puntoFinal = "N/A";
  double _velocidad = 0.0;
  double _distanciaRecorrida = 0.0;
  final Stopwatch _cronometro = Stopwatch();
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _iniciarSeguimiento();
  }

  Future<String> obtenerDireccion(LatLng coordenadas) async {
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(
        coordenadas.latitude,
        coordenadas.longitude,
      );

      if (placemarks.isNotEmpty) {
        Placemark lugar = placemarks.first;
        return "${lugar.street}, ${lugar.locality}, ${lugar.country}";
      } else {
        return "Dirección no encontrada";
      }
    } catch (e) {
      print("Error obteniendo dirección: $e");
      return "Error obteniendo dirección";
    }
  }

  Future<void> _iniciarSeguimiento() async {
    bool servicioHabilitado = await Geolocator.isLocationServiceEnabled();
    if (!servicioHabilitado) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Por favor, activa el GPS.")),
      );
      return;
    }

    LocationPermission permiso = await Geolocator.checkPermission();
    if (permiso == LocationPermission.denied) {
      permiso = await Geolocator.requestPermission();
      if (permiso == LocationPermission.denied) {
        return;
      }
    }

    _cronometro.start();
    _timer = Timer.periodic(Duration(seconds: 1), (_) => _actualizarTiempo());

    Geolocator.getPositionStream(
      locationSettings: LocationSettings(
        accuracy: LocationAccuracy.best,
        distanceFilter: 5,
      ),
    ).listen((Position position) async {
      if (_posicionActual != null) {
        double distancia = Geolocator.distanceBetween(_posicionActual!.latitude, _posicionActual!.longitude, position.latitude, position.longitude,
        );
        _distanciaRecorrida += distancia / 1000;
      }

      _posicionActual = position;
      String nuevaCalle = await obtenerDireccion(LatLng(position.latitude, position.longitude),);

      setState(() {
        _calleActual = nuevaCalle;
        _recorrido.add(LatLng(position.latitude, position.longitude));

        if (_puntoInicial == "N/A") {
          _puntoInicial = nuevaCalle;
        }
      });

      _actualizarMapa();
    });
  }

  void _actualizarTiempo() {
    setState(() {});
  }

  Future<void> _actualizarMapa() async {
    final GoogleMapController controller = await _controller.future;
    if (_posicionActual != null) {
      controller.animateCamera(
        CameraUpdate.newLatLng(LatLng(_posicionActual!.latitude, _posicionActual!.longitude),),
      );
      final calleActual = await obtenerDireccion(
        LatLng(_posicionActual!.latitude, _posicionActual!.longitude),);
      setState(() {
        _calleActual = calleActual;
      });
    }
  }

  void _detenerSeguimiento() async {
    _cronometro.stop();
    _timer?.cancel();
    setState(() {
      _puntoFinal = _calleActual;
    });

    if (_cronometro.elapsed.inMinutes >= 1 && _distanciaRecorrida > 0.015) {

      final recorrido = Recorrido(
        mongo.ObjectId(),
        DateTime.now(),
        UsuarioProvider.instance.usuarioActual.id, _distanciaRecorrida, _velocidad, _cronometro.elapsed.inMinutes, _puntoInicial, _puntoFinal,);
      recorrido.ruta = _recorrido;

      await RecorridoProvider.instance.addRegistro(recorrido);

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Recorrido guardado con éxito.")));
    }
    Navigator.pop(context);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Seguimiento de recorrido")),
      body: Stack(
        children: [
          GoogleMap(
            initialCameraPosition: CameraPosition(
              target:
                  _posicionActual != null
                      ? LatLng(
                        _posicionActual!.latitude,
                        _posicionActual!.longitude,
                      )
                      : LatLng(0, 0),
              zoom: 16,
            ),
            myLocationEnabled: true,
            polylines: {
              Polyline(
                polylineId: PolylineId("recorrido"),
                color: Colors.blue,
                width: 5,
                points: _recorrido,
              ),
            },
            onMapCreated: (GoogleMapController controller) {
              _controller.complete(controller);
            },
          ),

          Positioned(
            bottom: 100,
            left: 20,
            right: 20,
            child: Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withAlpha(200),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                children: [
                  Text(
                    "En $_calleActual",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _datoInfo(
                        "Velocidad",
                        "${_velocidad.toStringAsFixed(1)} km/h",
                      ),
                      _datoInfo(
                        "Distancia",
                        "${_distanciaRecorrida.toStringAsFixed(2)} km",
                      ),
                      _datoInfo(
                        "Tiempo",
                        "${_cronometro.elapsed.inMinutes} min",
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Botón para detener seguimiento
          Positioned(
            bottom: 40,
            left: 20,
            right: 20,
            child: ElevatedButton(
              onPressed: _detenerSeguimiento,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                padding: EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                "Detener seguimiento",
                style: TextStyle(color: Colors.white, fontSize: 18),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _datoInfo(String titulo, String valor) {
    return Column(
      children: [
        Text(
          titulo,
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
        ),
        Text(valor, style: TextStyle(fontSize: 16)),
      ],
    );
  }
}
