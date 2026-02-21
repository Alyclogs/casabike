import 'package:mongo_dart/mongo_dart.dart';

class Cita {
  String id;
  DateTime fecha;
  ObjectId idCliente;
  String nomCliente;
  ObjectId idSede;
  String nomSede;
  String? idEmpleado;
  String? nomEmpleado;
  String motivo;
  String estado;

  Cita({
    required this.id,
    required this.fecha,
    required this.idCliente,
    required this.nomCliente,
    required this.idSede,
    required this.nomSede,
    required this.motivo,
    required this.estado,
  });

  factory Cita.fromJson(Map<String, dynamic> json, String id) {
    final cita = Cita(
      id: id,
      fecha: json['fecha'] as DateTime,
      idCliente: json['idCliente'],
      nomCliente: json['nomCliente'],
      idSede: json['idSede'],
      nomSede: json['nomSede'],
      motivo: json['motivo'] as String,
      estado: json['estado'] as String,
    );
    if (json['idEmpleado'] != null && json['nomEmpleado'] != null) {
      cita.idEmpleado = json["idEmpleado"];
      cita.nomEmpleado = json["nomEmpleado"];
    }
    return cita;
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'fecha': fecha,
      'idCliente': idCliente,
      'nomCliente': nomCliente,
      'idSede': idSede,
      'nomSede': nomSede,
      'idEmpleado': idEmpleado,
      'nomEmpleado': nomEmpleado,
      'motivo': motivo,
      'estado': estado,
    };
  }

  @override
  String toString() {
    return 'Cita{id: $id, fecha: $fecha, idCliente: $idCliente, nomCliente: $nomCliente, idSede: $idSede, nomSede: $nomSede, idEmpleado: $idEmpleado, nomEmpleado: $nomEmpleado, motivo: $motivo, estado: $estado}';
  }
}
