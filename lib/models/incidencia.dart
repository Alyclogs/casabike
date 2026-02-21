import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:mongo_dart/mongo_dart.dart';

class Incidencia {
  ObjectId id;
  DateTime fecha;
  ObjectId idRecorrido;
  LatLng ubicacion;
  String descripcion;

  Incidencia(this.id, this.fecha, this.idRecorrido, this.ubicacion,
      this.descripcion);

  factory Incidencia.fromJson(Map<String, dynamic> json) {
    return Incidencia(json['_id'], json["fecha"] as DateTime, json["idRecorrido"], json["ubicacion"], json["descripcion"]);
  }
}