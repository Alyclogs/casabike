import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:taller/controllers/map_controller.dart';
import 'package:taller/models/cita.dart';
import 'package:taller/models/providers/notificacion_provider.dart';
import 'package:taller/models/providers/sede_provider.dart';
import '../controllers/notifications_controller.dart';
import '../models/providers/cita_provider.dart';
import '../models/providers/usuario_provider.dart';
import '../models/sede.dart';
import 'appointment_steps.dart' as steps;

class EditAppointmentScreen extends StatefulWidget {
  final Cita currentCita;
  final int step;
  const EditAppointmentScreen({
    super.key,
    required this.currentCita,
    required this.step,
  });

  @override
  State<StatefulWidget> createState() => _EditAppointmentScreenState();
}

class _EditAppointmentScreenState extends State<EditAppointmentScreen> {
  bool _sedePreferidaSet = false;
  bool setToday = false;
  bool isButtonEnabled = false;

  final currentUser = UsuarioProvider.instance.usuarioActual;
  final bd = CitaProvider.instance;
  final _horaController = TextEditingController();
  final MapController mapController = MapController();
  String? _motivo;
  DateTime? _selectedDate;
  String? _fechaSeleccionada;
  String? _horaSeleccionada;
  Sede? _sedeSeleccionada;

  @override
  void initState() {
    super.initState();
    obtenerSedePreferida();
  }

  void obtenerSedePreferida() async {
    final sedePreferidaSet = await steps.obtenerSedePreferida();
    setState(() {
      _sedePreferidaSet = sedePreferidaSet;
    });
  }

  Future<void> _updateCita() async {
    switch (widget.step) {
      case 0:
        if (_motivo != null) {
          setState(() {
            widget.currentCita.motivo = _motivo!;
          });
          await bd.updateRegistro(widget.currentCita, { "motivo": _motivo! });
        }
      case 2:
        if (_sedeSeleccionada != null) {
          setState(() {
            widget.currentCita.idSede = _sedeSeleccionada!.id;
            widget.currentCita.nomSede = _sedeSeleccionada!.nombre;
          });
          await bd.updateRegistro(widget.currentCita, { "idSede": _sedeSeleccionada!.id, "nomSede": _sedeSeleccionada!.nombre });
        }
      case 3:
        if (_fechaSeleccionada != null && _horaSeleccionada != null) {
          final DateTime fechaHora = DateFormat(
            'dd/MM/yyyy HH:mm',
          ).parse('$_fechaSeleccionada $_horaSeleccionada');
          setState(() {
            widget.currentCita.fecha = fechaHora;
          });
          final sede = await SedeProvider.instance.getRegistro(
              widget.currentCita.idSede);
          final notificacion = await NotificationProvider.instance.getNotification(widget.currentCita.id);
          if (notificacion != null) {
            setState(() {
              notificacion.fechaCita =
                  fechaHora;
              notificacion.body =
              "Tienes una cita a las $_fechaSeleccionada en la sede ${sede!
                  .nombre}";
              notificacion.timestamp = fechaHora.subtract(Duration(hours: 1));
            });

            await bd.updateRegistro(widget.currentCita, { "fecha": fechaHora });
            await NotificationsController.instance.updateNotificationScheduled(
              notification: notificacion,
            );
          }
        }
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Modificar Cita')),
      body: Padding(
        padding: EdgeInsets.only(left: 32, right: 32, bottom: 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(child:
            _getCurrentPage(),
            ),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      backgroundColor: Theme.of(context).primaryColor,
                    ),
                    onPressed: !isButtonEnabled ? null : () => _updateCita(),
                    child: Text(
                      'Modificar cita',
                      style: TextStyle(color: Colors.black),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _getCurrentPage() {
    switch (widget.step) {
      case 0:
        return steps.buildStep1(
          onSeleccionado: (motivo) {
            setState(() {
              _motivo = motivo;
              isButtonEnabled = true;
            });
          },
        );
      case 2:
        return steps.buildStep3(
          onSeleccionado: (sede) {
            setState(() {
              _sedeSeleccionada = sede;
              isButtonEnabled = true;
            });
          },
          sedePreferidaSet: _sedePreferidaSet,
          onSedePreferidaChanged: (value) async {
            if (_sedePreferidaSet) {
              await mapController.removerSedePreferida();
            } else {
              if (_sedeSeleccionada != null) {
                await mapController.guardarSedePreferida(
                  _sedeSeleccionada!.id.oid,
                );
              }
            }
            setState(() {
              _sedePreferidaSet = !_sedePreferidaSet;
            });
          },
        );
      case 3:
        return steps.buildStep4(
          context: context,
          horaController: _horaController,
          onDateChanged: (date) {
            setState(() {
              _selectedDate = date;
              _fechaSeleccionada = DateFormat('dd/MM/yyyy').format(date);
            });
          },
          onSetTodayChanged: (value) {
            setState(() {
              setToday = !setToday;
              if (setToday) {
                _selectedDate = DateTime.now();
              } else {
                _selectedDate = null;
              }
            });
          },
          onHoraSeleccionada: (TimeOfDay seleccionado) {
            setState(() {
              _horaController.text =
                  'Hora seleccionada: ${seleccionado.format(context)}';
              _horaSeleccionada = seleccionado.format(context);
              isButtonEnabled = true;
            });
          },
          sedeSeleccionada: _sedeSeleccionada,
          selectedDate: _selectedDate,
        );
      default:
        return SizedBox();
    }
  }
}
