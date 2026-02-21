import 'package:mongo_dart/mongo_dart.dart';
import 'package:taller/models/notificacion.dart';
import 'package:flutter/material.dart';
import 'package:taller/models/providers/database.dart';
import 'package:taller/models/providers/sede_provider.dart';
import '../../main.dart';
import '../../views/appointment_details_screen.dart';
import '../cita.dart';

class NotificationProvider {
  static final NotificationProvider instance = NotificationProvider._init();
  final DbCollection bd = MongoDatabase.instance.collection("notificaciones");
  NotificationProvider._init();

  Future<List<Notificacion>> getNotifications(ObjectId usuarioId) async {
    try {
      final docs = bd.find(
        where
            .eq('usuarioId', usuarioId)
            .sortBy('seen', descending: true)
            .sortBy('fecha', descending: true),
      );

      return docs
          .map((d) => Notificacion.fromJson(d, d['_id']))
          .toList();
    } catch (e) {
      print('Error while reading notifications from database');
      return [];
    }
  }

  Future<Notificacion?> getNotification(String citaId) async {
    try {
      final notificacion = await bd.findOne(where.eq('citaId', citaId));
      return Notificacion.fromJson(notificacion!, notificacion['_id']);
    } catch (e) {
      print("Error al obtener notificacion con cita $citaId");
    }
    return null;
  }

  Future<bool> unseenNotifications(ObjectId usuarioId) async {
    try {
      final docs = await getNotifications(usuarioId);
      return docs.any((n) => !n.seen);
    } catch (e) {
      return false;
    }
  }

  Future<void> addNotification(Notificacion registro) async {
    try {
      await bd.insertOne(registro.toJson());

    } catch (e) {
      print("Error adding notification to database: $e");
    }
  }

  Future<void> updateNotification(Notificacion registro, Map<String, dynamic> update) async {
    try {
      await bd.updateOne(where.id(registro.id), {
        r'$set': update,
      },);
    } catch (e) {
      print("Error updating notification from database: $e");
    }
  }

  Future<void> deleteNotification(String notificationId) async {
    try {
      await bd.deleteOne(where.id(ObjectId.parse(notificationId)));
    } catch (e) {
      print("Error updating notification from database: $e");
    }
  }

  Future<int> getAppNotificationId(ObjectId usuarioId) async {
    try {
      final notificaciones = await getNotifications(usuarioId);
      return notificaciones.isEmpty ? 1 : notificaciones.length + 1;
    } catch (e) {
      print("Error al obtener nuevo id de notificación");
    }
    return 1;
  }

  Future<void> removeOldNotifications() async {
    try {
      final now = DateTime.now();

      final List<Map<String, dynamic>> docs = await bd
          .find(where.lte('fechaCita', now))
          .toList();

      for (var doc in docs) {
        await bd.deleteOne(where.id(ObjectId.parse(doc['_id'])));
      }

      print("Notificaciones de citas pasadas eliminadas correctamente.");
    } catch (e) {
      print("Error al eliminar notificaciones antiguas: $e");
    }
  }

  Future<bool> navigateToAppointmentScreen(String appointmentId) async {
    try {
      final doc = await bd.findOne(where.eq('idCita', appointmentId));

      if (doc != null) {
        final cita = Cita.fromJson(
          doc,
          doc['_id'],
        );
        final sede = await SedeProvider.instance.getRegistro(cita.idSede);

        navigatorKey.currentState?.push(
          MaterialPageRoute(
            builder:
                (context) => AppointmentDetailsScreen(cita: cita, sede: sede!,),
          ),
        );
        return true;
      }
    } catch (e) {
      print('Failed to navigate to appointment details screen');
      return false;
    }
    return false;
  }
}
