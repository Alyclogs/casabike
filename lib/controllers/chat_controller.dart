import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:intl/intl.dart';
import 'package:mongo_dart/mongo_dart.dart';
import 'package:taller/controllers/email_sender.dart';
import 'package:taller/controllers/map_controller.dart';
import 'package:taller/controllers/notifications_controller.dart';
import 'package:taller/controllers/sms_sender.dart';
import 'package:taller/models/cita.dart';
import 'package:taller/models/notificacion.dart';
import 'package:taller/models/providers/chat_provider.dart';
import 'package:taller/models/providers/cita_provider.dart';
import 'package:taller/models/providers/notificacion_provider.dart';
import 'package:taller/models/providers/sede_provider.dart';
import 'package:taller/models/providers/usuario_provider.dart';
import 'package:taller/models/usuario.dart';
import 'package:flutter_chat_types/flutter_chat_types.dart' as types;
import 'package:http/http.dart' as http;
import 'package:uuid/v4.dart';
import '../models/chat.dart';
import '../models/sede.dart';

class ChatController {
  final Usuario user = UsuarioProvider.instance.usuarioActual;
  String serverUrl = dotenv.env["CHATBOT_API_URL"] as String;
  late String chatId;
  final aiUser = types.User(
    id: 'ai-c2bd0406-ebad-4d67-a966-8e9ba08c8ded',
    firstName: "Asistente IA",
    imageUrl:
        "https://res.cloudinary.com/ddytbxzsn/image/upload/v1740969791/taller/ai-logo.png",
  );

  Future<List<types.Message>> loadMessages() async {
    try {
      final response = await http.get(
        Uri.parse(
          "$serverUrl/messages?username=${user.correo}&password=${user.contrasena}&chat_id=$chatId",
        ),
      );

      if (response.statusCode == 200) {
        final decodedBody = jsonDecode(response.body);
        if (!decodedBody.containsKey("messages")) {
          print("Error: La respuesta no contiene 'messages'");
          return [];
        }

        final messages =
            (decodedBody["messages"] as List)
                .where((e) => e["author"]["id"] != "system")
                .toList();

        return messages.map((e) {
          if ((e as Map<String, dynamic>).containsKey("uri")) {
            return types.ImageMessage.fromJson(e);
          } else {
            return types.TextMessage.fromJson(e);
          }
        }).toList();
      } else {
        print("Error al cargar mensajes: ${response.statusCode}");
      }
    } catch (e) {
      print("Error al cargar mensajes: $e");
    }
    return [];
  }

  Future<void> sendMessageToAi(
    types.Message message,
    Function(String) onSent,
    Function(Object) onError,
  ) async {
    try {
      final response = await http.post(
        Uri.parse(
          "$serverUrl/send-message?username=${user.correo}&password=${user.contrasena}&chat_id=$chatId",
        ),
        headers: {"Content-Type": "application/json"},
        body: json.encode({"message": message.toJson()}),
      );

      if (response.statusCode == 200) {
        final decodedBody = jsonDecode(response.body);
        if (decodedBody.containsKey("response")) {
          onSent(decodedBody["response"]);
        } else {
          print("Error: La respuesta de la IA no contiene 'response'.");
        }
      } else {
        print("Error al enviar mensaje a la IA: ${response.statusCode}");
        onError(response.statusCode.toString());
      }
    } catch (e) {
      print("Error al enviar mensaje: $e");
      onError(e);
    }
  }

  Future<void> sendImageToAi(
    types.ImageMessage message,
    Function(String) onSent,
    Function(Object) onError,
  ) async {
    try {
      final response = await http.post(
        Uri.parse(
          "$serverUrl/send-image?username=${user.correo}&password=${user.contrasena}&chat_id=$chatId",
        ),
        headers: {"Content-Type": "application/json"},
        body: json.encode({"message": message.toJson()}),
      );

      if (response.statusCode == 200) {
        final decodedBody = jsonDecode(response.body);
        if (decodedBody.containsKey("response")) {
          onSent(decodedBody["response"]);
        } else {
          print("Error: La respuesta de la IA no contiene 'response'.");
        }
      } else {
        print("Error al enviar imagen a la IA: ${response.statusCode}");
        onError(response.statusCode.toString());
      }
    } catch (e) {
      print("Error al enviar imagen: $e");
      onError(e);
    }
  }

  Future<void> sendSysMessageToAi(
    Map<String, dynamic> message,
    Function(String) onSent,
    Function(Object) onError,
  ) async {
    try {
      final response = await http.post(
        Uri.parse(
          "$serverUrl/send-sys-message?username=${user.correo}&password=${user.contrasena}&chat_id=$chatId",
        ),
        headers: {"Content-Type": "application/json"},
        body: json.encode({"message": message}),
      );

      if (response.statusCode == 200) {
        final decodedBody = jsonDecode(response.body);
        if (decodedBody.containsKey("response")) {
          onSent(decodedBody["response"]);
        } else {
          print("Error: La respuesta de la IA no contiene 'response'.");
        }
      } else {
        print(
          "Error al enviar mensaje del sistema a la IA: ${response.statusCode}",
        );
        onError(response.statusCode.toString());
      }
    } catch (e) {
      print("Error al enviar mensaje del sistema: $e");
      onError(e);
    }
  }

  Future<List<Chat>> getChats() async {
    try {
      final chats = await ChatProvider.instance.getChats(user.id);
      return chats.toList();
    } catch (e) {
      print("Error al obtener chats: $e");
    }
    return [];
  }

  String createNewChatId() {
    return 'c-${UuidV4().generate()}';
  }

  String createNewMessageId() {
    return 'm-${UuidV4().generate()}';
  }

  String getActualDate() {
    return DateFormat("dd/MM/yyyy HH:mm").format(DateTime.now());
  }

  List<String> obtenerOpciones(String message) {
    RegExp regex = RegExp(r"\[\[opciones\]\]\((.*?)\)");
    RegExpMatch? match = regex.firstMatch(message);
    return match != null
        ? match.group(1)!.split(",").map((op) => op.trim()).toList()
        : [];
  }

  /*
  Future<void> processCommands(
    String message, {
    required Function(RegExp, String) onCommandFound,
    required Function(RegExp, List<String>) onOptionsFound,
  }) async {
    RegExp regExp = RegExp(r"\[\[([a-zA-Z_]+)\]\](?:\(([^)]*)\))?");
    RegExpMatch? match;

    regExp = RegExp(r"\[\[fecha_hora\]\]");
    match = regExp.firstMatch(message);
    if (match != null) {
      onCommandFound(regExp, getActualDate());
    }

    regExp = RegExp(r"\[\[opciones\]\]");
    match = regExp.firstMatch(message);
    if (match != null) {
      onOptionsFound(regExp, obtenerOpciones(message));
    }

    regExp = RegExp(r"\[\[ubicacion_usuario\]\]");
    match = regExp.firstMatch(message);
    if (match != null) {
      final ubicacion = await MapController().obtenerUbicacionActual();
      onCommandFound(regExp, '${ubicacion.latitude}, ${ubicacion.longitude}');
    }

    RegExp regSedesCercanas = RegExp(r"\[\[sedes_cercanas\]\]\((.*?)\)");
    match = regSedesCercanas.firstMatch(message);
    if (match != null) {
      final ubicacion = await MapController().obtenerUbicacionActual();
      final sedes = await SedeProvider.instance.getRegistros();
      List<Sede> sedesCercanas = MapController().obtenerLugaresCercanos(
        ubicacion,
        sedes,
      );
      onCommandFound(regSedesCercanas, sedesCercanas.join("\n"));
    }

    RegExp regEnviarSms = RegExp(r"\[\[enviar_sms\]\]\((.*?)\)");
    match = regEnviarSms.firstMatch(message);
    if (match != null) {
      final datos = match.group(1)?.split(',');
      final telf = datos?[0];
      final appSignature = await getAppSignature();

      if (datos != null &&
          telf != null &&
          appSignature != null) {
        final code = await sendSMS(telf, appSignature);
        onCommandFound(
          regEnviarSms,
          code != null
              ? "[[enviar_sms]]: Código enviado: $code"
              : "[[enviar_sms]]: ⚠️ Código no enviado. Verifica la información ingresada",
        );
      } else {
        onCommandFound(
          regEnviarSms,
          "[[enviar_sms]]: ⚠️ Código no enviado. Verifica la información ingresada",
        );
      }
    }

    RegExp regEnviarCorreoDetalles = RegExp(
      r"\[\[enviar_correo_detalles\]\]\((.*?)\)",
    );
    match = regEnviarCorreoDetalles.firstMatch(message);
    if (match != null) {
      final datos = match.group(1)?.split(',');
      String? idCita = datos?[0].trim();
      String? fecha = datos?[1].trim();
      String? idUsuario = datos?[2].trim();
      String? idSede = datos?[3].trim();

      if (datos != null &&
          idCita != null &&
          fecha != null &&
          idUsuario != null &&
          idSede != null) {
        final usuario = UsuarioProvider.instance.usuarioActual;
        final sede = await SedeProvider.instance.getRegistro(
          ObjectId.parse(idSede),
        );

        if (sede != null) {
          final code = await sendEmail(usuario.correo, EmailSubject.citaDetails, {
            "cita_code": idCita,
            "name": usuario.nombres[0],
            "address": sede.direccion,
            "address_url":
                "https://maps.google.com/?q=${sede.ubicacion.latitude},${sede.ubicacion.longitude}",
            "email": usuario.correo,
            "sede_name": sede.nombre,
            "date": DateFormat(
              'dd/MM/yyyy HH:mm',
            ).format(DateFormat('dd/MM/yyyy HH:mm').parse(fecha)),
          });
          onCommandFound(
            regEnviarCorreoDetalles,
            code != null
                ? "[[enviar_correo]]: Correo enviado correctamente"
                : "[[enviar_correo]]: ⚠️ Correo no enviado, verifica la información ingresada",
          );
        } else {
          onCommandFound(
            regEnviarCorreoDetalles,
            "[[enviar_correo]]: ⚠️ Datos incorrectos. Verifica la información ingresada",
          );
        }
      }
    }

    RegExp regProgramarNotificacion = RegExp(
      r"\[\[programar_notificacion\]\]\(([^)]*)\)",
    );
    match = regProgramarNotificacion.firstMatch(message);
    if (match != null) {
      final datos = match.group(1);
      final idCita = datos?[0].trim();
      final fecha = datos?[1].trim();
      final idUsuario = datos?[2].trim();
      final titulo = datos?[3].trim();
      final cuerpo = datos?[4].trim();

      if (datos != null &&
          idCita != null &&
          fecha != null &&
          idUsuario != null &&
          titulo != null &&
          cuerpo != null) {
        final appNotificationId = await NotificationProvider.instance
            .getAppNotificationId(ObjectId.parse(idUsuario));
        final notification = Notificacion(
          ObjectId(),
          appNotificationId,
          ObjectId.parse(idCita),
          DateFormat('dd/MM/yyyy HH:mm').parse(fecha).subtract(Duration(hours: 1)),
          ObjectId.parse(idUsuario),
          titulo,
          cuerpo,
          false,
        );
        await NotificationsController.instance.scheduleNotification(
          notification: notification,
        );
        print("Notificacion programada para ${notification.fechaCita}");
        onCommandFound(regProgramarNotificacion, "[[programar_notificacion]]: Notificación programada para ${notification.fechaCita}");
      } else {
        onCommandFound(regProgramarNotificacion, "[[programar_notificacion]]: No se programó la notificación. Verifica la información ingresada");
      }
    }
  }
  */

  Future<void> processCommands(
    String message, {
    required Function(RegExp, String) onCommandFound,
    required Function(RegExp, List<String>) onOptionsFound,
  }) async {
    RegExp regExp = RegExp(
      r"\[\[(.*?)\]\](?:\((.*?)\))?",
    );

    Iterable<RegExpMatch> matches = regExp.allMatches(message);

    for (var match in matches) {
      String command = match.group(1) ?? "";
      String? params = match.group(2)?.trim();

      switch (command) {
        case "fecha_actual":
          onCommandFound(regExp, getActualDate());
          break;

        case "ubicacion_usuario":
          final ubicacion = await MapController().obtenerUbicacionActual();
          onCommandFound(
            regExp,
            '${ubicacion.latitude}, ${ubicacion.longitude}',
          );
          break;

        case "sedes_cercanas":
          final ubicacion = await MapController().obtenerUbicacionActual();
          final sedes = await SedeProvider.instance.getRegistros();
          List<Sede> sedesCercanas = MapController().obtenerLugaresCercanos(
            ubicacion,
            sedes,
          );
          onCommandFound(regExp, sedesCercanas.join("\n"));
          break;

        case "enviar_sms":
          if (params != null) {
            final appSignature = await getAppSignature();
            final code = await sendSMS(params, appSignature!);
            onCommandFound(
              regExp,
              code != null ? "Código enviado: $code" : "⚠️ Código no enviado.",
            );
          }
          break;

        case "enviar_correo_detalles":
          if (params != null) {
            var args = params.split(",");
            if (args.length == 4) {
              final usuario = UsuarioProvider.instance.usuarioActual;
              final sede = await SedeProvider.instance.getRegistro(
                ObjectId.parse(args[3]),
              );
              if (sede != null) {
                final code =
                    await sendEmail(usuario.correo, EmailSubject.citaDetails, {
                      "cita_code": args[0],
                      "name": usuario.nombres[0],
                      "address": sede.direccion,
                      "date": DateFormat(
                        'dd/MM/yyyy HH:mm',
                      ).format(DateFormat('dd/MM/yyyy HH:mm').parse(args[1])),
                      "sede_name": sede.nombre,
                      "address_url": "https://maps.google.com/?q=${sede.ubicacion.latitude},${sede.ubicacion.longitude}",
                    });
                onCommandFound(
                  regExp,
                  code != null
                      ? "Correo enviado con codigo de cita: "
                      : "Error en el envío de correo.",
                );
              }
            }
          }
          break;

        case "programar_notificacion":
          if (params != null) {
            var args = params.split(",");
            if (args.length == 5) {
              final notificacion = Notificacion(
                ObjectId(),
                await NotificationProvider.instance.getAppNotificationId(
                  ObjectId.parse(args[2]),
                ),
                args[0],
                DateFormat(
                  'dd/MM/yyyy HH:mm',
                ).parse(args[1]),
                ObjectId.parse(args[2]),
                args[3],
                args[4],
                false,
              );
              notificacion.timestamp = DateFormat(
                'dd/MM/yyyy HH:mm',
              ).parse(args[1]).subtract(Duration(hours: 1));
              await NotificationsController.instance.scheduleNotification(
                notification: notificacion,
              );
              onCommandFound(regExp, "Notificación programada");
            }
            onCommandFound(
              regExp,
              "La notificación no ha sido programada, verifica la sintaxis del comando",
            );
          }
          break;

        case "agendar_cita":
          if (params != null) {
            var args = params.split(',');
            if (args.length == 4) {
              final usuario = UsuarioProvider.instance.usuarioActual;
              final sede = await SedeProvider.instance.getRegistro(
                ObjectId.parse(args[2]),
              );
              if (sede != null) {
                final cita = Cita(
                  id: await CitaProvider.instance.generarNuevoId(
                    DateFormat('dd/MM/yyyy HH:mm').parse(args[0]),
                  ),
                  fecha: DateFormat('dd/MM/yyyy HH:mm').parse(args[0]),
                  idCliente: usuario.id,
                  nomCliente: usuario.nombres[0],
                  idSede: sede.id,
                  nomSede: sede.nombre,
                  motivo: args[3],
                  estado: "PENDIENTE",
                );
                await CitaProvider.instance.addRegistro(cita);
                onCommandFound(
                  regExp,
                  "✅ Cita ID: ${cita.id} confirmada en ${sede.nombre} el ${cita.fecha} para el usuario ${usuario.nombres}.",
                );
              }
            }
            onCommandFound(
              regExp,
              "⚠️ Faltan datos para completar la cita. Verifica la sintaxis del comando o el formato de la fecha",
            );
          }
          break;

        case "opciones":
          if (params != null) {
            List<String> opciones =
                params.split(",").map((op) => op.trim()).toList();
            onOptionsFound(regExp, opciones);
          }
          break;
        default:
          onCommandFound(regExp, "");
      }
    }
  }
}
