import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:taller/models/sede.dart';

class MapController {

  Future<Position> obtenerUbicacionActual() async {
    bool servicioHabilitado = await Geolocator.isLocationServiceEnabled();
    if (!servicioHabilitado) {
      return Future.error("El servicio de ubicación está deshabilitado");
    }

    LocationPermission permiso = await Geolocator.checkPermission();
    if (permiso == LocationPermission.denied) {
      permiso = await Geolocator.requestPermission();
      if (permiso == LocationPermission.deniedForever) {
        return Future.error("Los permisos de ubicación fueron denegados permanentemente");
      }
    }

    final LocationSettings locationSettings = LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 100,
    );

    return await Geolocator.getCurrentPosition(locationSettings: locationSettings);
  }

  List<Sede> obtenerLugaresCercanos(Position posicion, List<Sede> sedes) {
    sedes.sort((a, b) {
      double distanciaA = Geolocator.distanceBetween(
        posicion.latitude, posicion.longitude,
        a.ubicacion.latitude, a.ubicacion.longitude,
      );
      double distanciaB = Geolocator.distanceBetween(
        posicion.latitude, posicion.longitude,
        b.ubicacion.latitude, b.ubicacion.longitude,
      );
      return distanciaA.compareTo(distanciaB);
    });

    return sedes.take(3).toList();
  }

  Future<void> guardarSedePreferida(String idSede) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('sede', idSede);
  }

  Future<String?> obtenerSedePreferida() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('sede');
  }

  Future<void> removerSedePreferida() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('sede');
  }
}