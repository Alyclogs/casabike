import 'package:mongo_dart/mongo_dart.dart';

class Empleado {
  final ObjectId id;
  final ObjectId idUsuario;
  final String nombre;
  final String rol;
  late String foto = "";

  Empleado({
    required this.id,
    required this.idUsuario,
    required this.nombre,
    required this.rol
  });

  factory Empleado.fromJson(Map<String, dynamic> data, ObjectId id) {
    final Empleado empleado = Empleado(
      id: id,
      idUsuario: data["idUsuario"],
      nombre: data["nombre"] as String,
      rol: data["cargo"] as String,
    );
    empleado.foto = data["foto"] as String;
    return empleado;
  }

  Map<String, dynamic> toJson() {
    return {
      "_id": id,
      "idUsuario": idUsuario,
      "nombre": nombre,
      "rol": rol,
      "foto": foto,
    };
  }
}
