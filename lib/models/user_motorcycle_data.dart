import 'package:mongo_dart/mongo_dart.dart';

class UserMotorcycleData {
  ObjectId id;
  ObjectId idUsuario;
  String tipoMotociclista;
  String tipoMoto;
  String marca;
  Map<String, dynamic> modelo;
  String? anioFabricacion;
  String? tipoMotor;
  double? kilometraje;

  UserMotorcycleData(
    this.id,
    this.idUsuario,
    this.tipoMotociclista,
    this.tipoMoto,
    this.marca,
    this.modelo
  );

  factory UserMotorcycleData.fromJson(Map<String, dynamic> json, ObjectId id) {
    final motorcycleData = UserMotorcycleData(
      id,
      json["idUsuario"],
      json["tipoMotociclista"],
      json["tipoMoto"],
      json["marca"],
      json["modelo"],
    );
    if (json["anioFabricacion"] != null) motorcycleData.anioFabricacion = json["anioFabricacion"];
    if (json["tipoMotor"] != null) motorcycleData.tipoMotor = json["tipoMotor"];
    if (json["kilometraje"] != null) motorcycleData.kilometraje = json["kilometraje"];
    return motorcycleData;
  }

  Map<String, dynamic> toJson() {
    return {
      "_id": id,
      "idUsuario": idUsuario,
      "tipoMotociclista": tipoMotociclista,
      "tipoMoto": tipoMoto,
      "marca": marca,
      "modelo": modelo,
      "anioFabricacion": anioFabricacion,
      "tipoMotor": tipoMotor,
      "kilometraje": kilometraje,
    };
  }
}
