import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:flutter_chat_types/flutter_chat_types.dart' as types;
import 'package:mongo_dart/mongo_dart.dart';

class Usuario {
  final ObjectId id;
  final String nombres;
  final String apellidos;
  final String rol;
  String contrasena = "";
  String correo = "";
  String telefono = "";
  String foto = "";

  Usuario({
    required this.id,
    required this.nombres,
    required this.apellidos,
    required this.rol,
    required this.correo,
    required this.contrasena
  });

  factory Usuario.fromJson(Map<String, dynamic> data, ObjectId id) {
    Usuario usuario = Usuario(
      id: id,
      nombres: data["nombres"],
      apellidos: data["apellidos"],
      rol: data["rol"],
      correo: data["correo"],
      contrasena: data["contrasena"]
    );
    usuario.telefono = data["telefono"] ?? "";
    usuario.foto = data["foto"] ?? "";
    return usuario;
  }

  Map<String, dynamic> toJson() {
    return {
      "_id": id,
      "nombres": nombres,
      "apellidos": apellidos,
      "rol": rol,
      "correo": correo,
      "telefono": telefono,
      "contrasena": contrasena,
      "foto": foto,
    };
  }

  types.User toUserType() {
    return types.User(
      id: id.oid,
      firstName: nombres,
      lastName: apellidos,
      imageUrl: foto,
    );
  }

  static String encryptPassword(String password) {
    final bytes = utf8.encode(password);
    final hash = sha256.convert(bytes);
    return hash.toString();
  }

  @override
  String toString() {
    return 'Usuario{id: $id, nombres: $nombres, apellidos: $apellidos, rol: $rol, contrasena: $contrasena, correo: $correo, telefono: $telefono, foto: $foto}';
  }
}
