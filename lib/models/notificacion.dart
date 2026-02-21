import 'package:intl/intl.dart';
import 'package:mongo_dart/mongo_dart.dart';

class Notificacion {
  ObjectId id;
  int inAppId;
  String citaId;
  DateTime fechaCita;
  ObjectId usuarioId;
  String title;
  String body;
  bool seen;
  DateTime? timestamp;

  Notificacion(this.id, this.inAppId, this.citaId, this.fechaCita, this.usuarioId, this.title, this.body, this.seen);

  factory Notificacion.fromJson(Map<String, dynamic> data, ObjectId id) {
    final notification = Notificacion(id, data["inAppId"], data["citaId"], DateFormat('dd/MM/yyyy').parse(data["fechaCita"]), data['usuarioId'], data["title"] as String,
        data["body"] as String, data["seen"] as bool);
    if (data["timestamp"] != null) {
      notification.timestamp = data["timestamp"];
    }
    return notification;
  }

  Map<String, dynamic> toJson() {
    return {
      "_id": id,
      "inAppId": inAppId,
      "citaId": citaId,
      "fechaCita": fechaCita,
      "usuarioId": usuarioId,
      "title": title,
      "body": body,
      "seen": seen,
      "timestamp": timestamp
    };
  }
}
