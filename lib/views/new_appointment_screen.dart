import 'package:mongo_dart/mongo_dart.dart' as mongo;
import 'package:taller/controllers/map_controller.dart';
import 'package:taller/controllers/notifications_controller.dart';
import 'package:taller/controllers/sms_sender.dart';
import 'package:taller/models/cita.dart';
import 'package:taller/models/notificacion.dart';
import 'package:taller/models/providers/cita_provider.dart';
import 'package:taller/models/providers/notificacion_provider.dart';
import 'package:taller/models/providers/usuario_provider.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:taller/models/user_motorcycle_data.dart';
import 'package:taller/views/success_page.dart';
import '../models/sede.dart';
import 'appointment_steps.dart' as steps;
import 'package:step_progress/step_progress.dart';

class NewAppointmentScreen extends StatefulWidget {
  const NewAppointmentScreen({super.key});

  @override
  NewAppointmentScreenState createState() => NewAppointmentScreenState();
}

class NewAppointmentScreenState extends State<NewAppointmentScreen> {
  final StepProgressController _stepProgressController = StepProgressController(
    totalSteps: 4,
  );
  final PageController _pageController = PageController();
  final MapController mapController = MapController();
  int _currentStep = 0;
  final int _totalSteps = 4;
  bool isLoading = true;
  bool isNextButtonEnabled = false;
  bool isBackButtonEnabled = false;
  bool sedePreferidaSet = false;

  final currentUser = UsuarioProvider.instance.usuarioActual;
  final bd = CitaProvider.instance;
  final _horaController = TextEditingController();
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
    sedePreferidaSet = await steps.obtenerSedePreferida();
  }

  void _goToNextStep() {
    if (_currentStep < _totalSteps) {
      setState(() {
        isNextButtonEnabled = false;
        _currentStep += 1;
        _stepProgressController.nextStep();
      });
    } else {
      setState(() {
        isNextButtonEnabled = false;
      });
    }
  }

  void _goToPreviousStep() {
    if (_currentStep > 0) {
      setState(() {
        isNextButtonEnabled = false;
        _currentStep -= 1;
        _stepProgressController.previousStep();
      });
    } else {
      setState(() {
        isBackButtonEnabled = false;
      });
    }
  }

  Future<void> _agendarCita() async {
    if (_sedeSeleccionada == null &&
        _motivo != null &&
        _fechaSeleccionada != null &&
        _horaSeleccionada != null) {
      return;
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder:
              (context) => SmsSenderScreen(
                telephoneNumber: currentUser.telefono,
                onVerified: () async {
                  final DateTime fechaHora = DateFormat(
                    'dd/MM/yyyy HH:mm',
                  ).parse('$_fechaSeleccionada $_horaSeleccionada');
                  final appointment = Cita(
                    id: await bd.generarNuevoId(fechaHora),
                    fecha: fechaHora,
                    idCliente: currentUser.id,
                    nomCliente: currentUser.nombres,
                    idSede: _sedeSeleccionada!.id,
                    nomSede: _sedeSeleccionada!.nombre,
                    motivo: _motivo!,
                    estado: "PENDIENTE",
                  );
                  final notificacion = Notificacion(
                    mongo.ObjectId(),
                    await NotificationProvider.instance.getAppNotificationId(
                      currentUser.id,
                    ),
                    appointment.id,
                    fechaHora,
                    currentUser.id,
                    "Cita en 1 hora",
                    "Tienes una cita a las $_fechaSeleccionada en la sede ${_sedeSeleccionada!.nombre}",
                    false,
                  );
                  notificacion.timestamp = fechaHora.subtract(Duration(hours: 1));

                  await NotificationsController.instance.scheduleNotification(
                    notification: notificacion,
                  );
                  await bd.addRegistro(appointment);

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => SuccessPage(cita: appointment),
                    ),
                  );
                },
              ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Nueva Cita')),
      body: Padding(
        padding: EdgeInsets.only(left: 32, right: 32, bottom: 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Align(
              alignment: Alignment.topCenter,
              child: StepProgress(
                controller: _stepProgressController,
                theme: StepProgressThemeData(
                  activeForegroundColor: Theme.of(context).primaryColor,
                ),
                width: 200,
                stepSize: 22,
                totalSteps: 4,
                padding: const EdgeInsets.symmetric(horizontal: 24),
                onStepChanged: (int currentIndex) {},
              ),
            ),
            SizedBox(height: 32),
            Expanded(
              child: PageView.builder(
                physics: NeverScrollableScrollPhysics(),
                controller: _pageController,
                onPageChanged: (index) {
                  setState(() {
                    _currentStep = index;
                  });
                },
                itemBuilder: (context, index) {
                  return _getCurrentPage();
                },
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      backgroundColor: Theme.of(context).primaryColor,
                    ),
                    onPressed:
                        !isNextButtonEnabled
                            ? null
                            : _currentStep == 0
                            ? () async {
                              final datosMoto = await UsuarioProvider.instance
                                  .getDatosDeMoto(
                                    UsuarioProvider.instance.usuarioActual,
                                  );

                              if (datosMoto != null) {
                                _goToNextStep();
                                _goToNextStep();
                              }
                            }
                            : _currentStep != _totalSteps - 1
                            ? () => _goToNextStep()
                            : () async => _agendarCita(),
                    child: Text(
                      _currentStep != _totalSteps - 1
                          ? 'Siguiente'
                          : 'Agendar cita',
                      style: TextStyle(color: Colors.black),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 15),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      side: BorderSide(
                        color: Theme.of(context).primaryColor,
                        width: 3,
                      ),
                    ),
                    onPressed:
                        !isBackButtonEnabled
                            ? null
                            : _currentStep == 2
                            ? () async {
                              final datosMoto = await UsuarioProvider.instance
                                  .getDatosDeMoto(
                                    UsuarioProvider.instance.usuarioActual,
                                  );

                              if (datosMoto != null) {
                                _goToPreviousStep();
                                _goToPreviousStep();
                              }
                            }
                            : () => _goToPreviousStep(),
                    child: Text(
                      'Anterior',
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
    switch (_currentStep) {
      case 0:
        return steps.buildStep1(onSeleccionado: (motivo) {
            setState(() {
              _motivo = motivo;
              isNextButtonEnabled = true;
            });},);
      case 1:
        return steps.buildStep2(onSeleccionado: (marca, modelo) async {
            setState(() {
              isNextButtonEnabled = true;
            });
            await UsuarioProvider.instance.addDatosDeMoto(
              UserMotorcycleData(mongo.ObjectId(), UsuarioProvider.instance.usuarioActual.id, "", "", marca, modelo,
              ),);},);
      case 2:
        return steps.buildStep3(onSeleccionado: (sede) {
            setState(() {
              _sedeSeleccionada = sede;
              isNextButtonEnabled = true;
            });},
          sedePreferidaSet: sedePreferidaSet, onSedePreferidaChanged: (value) async {
            if (sedePreferidaSet) {
              await mapController.removerSedePreferida();
            } else {
              if (_sedeSeleccionada != null) {
                await mapController.guardarSedePreferida(_sedeSeleccionada!.id.oid,);
              }}
            setState(() {
              sedePreferidaSet = !sedePreferidaSet;
            });},);
      case 3:
        return steps.buildStep4(context: context, horaController: _horaController, onDateChanged: (date) {
            setState(() {
              _selectedDate = date;
              _fechaSeleccionada = DateFormat('dd/MM/yyyy').format(date);
            });
          }, onSetTodayChanged: (value) {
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
              isNextButtonEnabled = true;
            });
          },
          sedeSeleccionada: _sedeSeleccionada,
          selectedDate: _selectedDate,
        );
      default:
        return SizedBox();
    }
  }

  bool setToday = false;
}
