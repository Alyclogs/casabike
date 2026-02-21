import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:mongo_dart/mongo_dart.dart';

class Recorrido {
  ObjectId id;
  DateTime fecha;
  ObjectId idUsuario;
  double distancia;
  double velocidad;
  int duracion;
  String puntoInicial;
  String puntoFinal;
  List<LatLng>? ruta;

  Recorrido(
    this.id,
    this.fecha,
    this.idUsuario,
    this.distancia,
    this.velocidad,
    this.duracion,
    this.puntoInicial,
    this.puntoFinal, {
    this.ruta,
  });

  factory Recorrido.fromJson(Map<String, dynamic> json) {
    return Recorrido(
      json["_id"],
      json["fecha"] as DateTime,
      json["idUsuario"],
      json["distancia"],
      json["velocidad"],
      json["duracion"],
      json["puntoInicial"] as String,
      json["puntoFinal"] as String,
      ruta: List<LatLng>.from(json["ruta"]),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "_id": id,
      "fecha": fecha,
      "idUsuario": idUsuario,
      "distancia": distancia,
      "velocidad": velocidad,
      "duracion": duracion,
      "puntoInicial": puntoInicial,
      "puntoFinal": puntoFinal,
      "ruta": ruta
    };
  }
}
