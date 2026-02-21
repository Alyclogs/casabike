import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:mongo_dart/mongo_dart.dart';
import 'package:taller/models/seleccionable.dart';

class Sede implements Seleccionable {
  final ObjectId id;
  @override
  final String nombre;
  final Map<String, String> horario;
  final String direccion;
  final LatLng ubicacion;
  @override
  late String foto = "";

  Sede(this.id, this.nombre, this.horario, this.direccion, this.ubicacion);

  factory Sede.fromJson(Map<String, dynamic> data, ObjectId id) {
    final Sede sede = Sede(id, data["nombre"] as String, Map<String, String>.from(data["horario"] as Map<String, dynamic>),
        data["direccion"], LatLng.fromJson(data["ubicacion"]) ?? data["ubicacion"]);
    sede.foto = data["foto"] as String;
    return sede;
  }

  Map<String, dynamic> toJson() {
    return {
      "_id": id,
      "nombre": nombre,
      "horario": horario,
      "direccion": direccion,
      "ubicacion": ubicacion,
      "foto": foto
    };
  }

  @override
  String toString() {
    return 'Sede{id: $id, nombre: $nombre, horario: $horario, direccion: $direccion, ubicacion: $ubicacion, foto: $foto}';
  }

  @override
  String get titulo => direccion;
}
