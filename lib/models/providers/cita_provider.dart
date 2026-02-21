import 'dart:math';
import 'package:mongo_dart/mongo_dart.dart';
import 'package:taller/models/cita.dart';
import 'package:flutter/material.dart';
import 'package:taller/models/providers/sede_provider.dart';
import 'package:taller/models/sede.dart';
import 'database.dart';

class CitaProvider {
  static final CitaProvider instance = CitaProvider._init();
  late final DbCollection bd = MongoDatabase.instance.collection("citas");

  CitaProvider._init();

  Future<List<Cita>> getRegistros(ObjectId usuarioId, [String estado = ""]) async {
    final results = bd
        .find(where.eq('idCliente', usuarioId))
        .map((doc) => Cita.fromJson(doc, doc['_id']));
    if (estado.isEmpty) {
      return results.toList();
    } else {
      return results
          .where(
            (cita) =>
                estado == "PENDIENTE"
                    ? cita.estado == "PENDIENTE" || cita.estado == "EN PROCESO"
                    : estado == "FINALIZADO"
                    ? cita.estado == "FINALIZADO" ||
                        cita.estado == "ELIMINADO POR EL USUARIO"
                    : cita.estado == estado,
          )
          .toList();
    }
  }

  Future<Cita?> getRegistro(ObjectId id) async {
    final doc = await bd.findOne(where.id(id));
    if (doc != null) {
      return Cita.fromJson(doc, doc['_id']);
    }
    return null;
  }

  /*
  Future<Pago> getPago(String idCita) async {
    final snapshot = await FirebaseFirestore.instance
        .collection('pagos')
        .where('idCita', isEqualTo: idCita)
        .limit(1)
        .get();
    return snapshot.docs.map((e) => Pago.fromJson(e.data(), e.id)).toList()[0];
  }
   */

  Future<void> addRegistro(Cita cita) async {
    await bd.insertOne(cita.toJson());
  }

  Future<void> updateRegistro(Cita cita, Map<String, dynamic> update) async {
    try {
      await bd.updateOne(where.eq('_id', cita.id), {
        r'$set': update,
      },);
    } catch (e) {
      print('La cita actualizada ${cita.id} contiene elementos nulos');
    }
  }

  Future<void> deleteRegistro(String id) async {
    await bd.deleteOne(where.eq('_id', id));
  }

  Future<List<TimeOfDay?>> obtenerHorariosOcupados(
    Sede sedeSeleccionada, DateTime fechaSeleccionada
  ) async {
    try {
      final horarioSede = SedeProvider.instance.getHorarioActual(sedeSeleccionada, fechaSeleccionada);
      print('Obteniendo horarios ocupados con el horario $horarioSede');
      final inicioDelDia = horarioSede[0];
      final finDelDia = horarioSede[1];

      final results =
          await bd.find({
            'idSede': sedeSeleccionada.id,
            'fecha': {r'$gte': inicioDelDia, r'$lte': finDelDia},
          }).toList();

      List<TimeOfDay?> horariosOcupados =
          results
              .map((doc) {
                if (doc['estado'] == "ELIMINADO POR EL USUARIO") {
                  return null;
                }
                DateTime dateTime = doc['fecha'];

                if (dateTime.isBefore(DateTime.now())) {
                  return null;
                }
                return TimeOfDay(hour: dateTime.hour, minute: dateTime.minute);
              })
              .where((hora) => hora != null)
              .toList();

      return horariosOcupados;
    } catch (e) {
      debugPrint('Error al obtener horarios ocupados: $e');
      return [];
    }
  }

  Future<bool> verificarCitaAgendada(
    ObjectId idCliente,
    DateTime fechaSeleccionada,
  ) async {
    try {
      final inicioDelDia = DateTime(
        fechaSeleccionada.year,
        fechaSeleccionada.month,
        fechaSeleccionada.day,
        0,
        0,
        0,
      );
      final finDelDia = DateTime(
        fechaSeleccionada.year,
        fechaSeleccionada.month,
        fechaSeleccionada.day,
        23,
        59,
        59,
        999,
      );

      final citasExistentes =
          await (bd.find({
            'idCliente': idCliente,
            'fecha': {r'$gte': inicioDelDia, r'$lte': finDelDia},
          })).toList();

      return citasExistentes.isNotEmpty;
    } catch (e) {
      print('Error al verificar cita agendada: $e');
      return false;
    }
  }

  Future<String> generarNuevoId(DateTime fecha) async {
    DateTime inicioDelDia = DateTime(fecha.year, fecha.month, fecha.day);
    DateTime finDelDia = DateTime(
      fecha.year,
      fecha.month,
      fecha.day,
      23,
      59,
      59,
    );

    List<Map<String, dynamic>> citas =
        await bd.find({
          'fecha': {r'$gte': inicioDelDia, r'$lte': finDelDia},
        }).toList();

    Set<String> idsExistentes =
        citas.map((doc) => doc['_id'].toString()).toSet();

    String nuevoId;
    Random random = Random();
    do {
      String letra = String.fromCharCode(random.nextInt(26) + 65);
      String numeros = (1000 + random.nextInt(9000)).toString();

      nuevoId = '$letra$numeros';
    } while (idsExistentes.contains(nuevoId));

    return nuevoId;
  }

  Future<void> checkAppointmentsStatus() async {
    final now = DateTime.now();

    try {
      final pendientes =
          await bd.find(where.eq('estado', 'PENDIENTE')).toList();

      print("Verificando estado: citas pendientes");
      for (var doc in pendientes) {
        final DateTime fechaCita = doc['fecha'];
        final String idCita = doc['_id'];

        if (now.difference(fechaCita).inMinutes >= 20) {
          await bd.updateOne(
            where.eq('_id', idCita),
            modify.set('estado', 'FINALIZADO'),
          );
          print("Cita $idCita cambiada a 'FINALIZADO'");
        }
      }
      print('Estado de citas verificada correctamente');
    } catch (e) {
      print('Error al monitorear citas: $e');
    }
  }
}
