import 'package:taller/controllers/date_formatter.dart';
import 'package:taller/models/providers/cita_provider.dart';
import 'package:taller/models/providers/sede_provider.dart';
import 'package:taller/models/providers/usuario_provider.dart';
import 'package:taller/models/sede.dart';
import 'package:taller/models/usuario.dart';
import 'package:taller/views/components/loading_screen.dart';
import 'package:taller/views/components/utils.dart';
import 'package:taller/views/edit_appointment_screen.dart';
import 'package:taller/views/new_appointment_screen.dart';
import 'package:taller/views/resultado_cita_screen.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../controllers/notifications_controller.dart';
import '../models/cita.dart';
import 'appointment_details_screen.dart';

class AppointmentsScreen extends StatefulWidget {
  final int initialIndex;

  const AppointmentsScreen({super.key, this.initialIndex = 0});

  @override
  State<StatefulWidget> createState() => _AppointmentsScreenState();
}

class _AppointmentsScreenState extends State<AppointmentsScreen>
    with SingleTickerProviderStateMixin {
  DateFormatter dateFormatter = DateFormatter();
  CitaProvider bd = CitaProvider.instance;
  Usuario usuarioActual = UsuarioProvider.instance.usuarioActual;
  late List<Cita> citasPendientes = [];
  late List<Cita> citasFinalizadas = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadCitas();
  }

  Future<void> _loadCitas() async {
    try {
      await CitaProvider.instance.checkAppointmentsStatus();
      citasPendientes = await bd.getRegistros(usuarioActual.id, "PENDIENTE");
      citasFinalizadas = await bd.getRegistros(usuarioActual.id, "FINALIZADO");
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    } catch (e) {
      print('Error al cargar citas: $e');
    }
  }

  void _showDeleteDialog(Cita cita) async {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Precaución'),
          content: Text('¿Está seguro de que desea eliminar la cita?'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text('Cancelar'),
            ),
            TextButton(
              onPressed: () async {
                loadingScreen(context);
                await bd.deleteRegistro(cita.id);
                await _loadCitas();
                Navigator.of(context).pop();
                Navigator.of(context).pop();

                cita.estado = "ELIMINADO POR EL USUARIO";
                await CitaProvider.instance.updateRegistro(cita, { "estado": cita.estado });
                showInfoDialog(
                  context,
                  """Se ha eliminado la cita, para consultar el estado de tu reembolso, por favor envía un mensaje al siguiente correo con el código ${cita.id}
                    """,
                  'aquirozag@ucvvirtual.edu.pe',
                  onClickLink:
                      () async => await launchUrl(
                        Uri(
                          scheme: 'mailto',
                          path: 'aquirozag@ucvvirtual.edu.pe',
                        ),
                      ),
                );
              },
              child: Text('Aceptar'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        body: Column(
          children: [
            TabBar(
              indicatorColor: Theme.of(context).primaryColor,
              labelColor: Theme.of(context).primaryColor,
              unselectedLabelColor: Colors.grey,
              dividerColor: Colors.grey[400],
              tabs: [
                Tab(child: Text('Citas pendientes')),
                Tab(child: Text('Historial de citas')),
              ],
            ),
            Expanded(
              child: TabBarView(
                children: [
                  isLoading
                      ? Center(child: CircularProgressIndicator())
                      : _listaCitas(context, citasPendientes),
                  isLoading
                      ? Center(child: CircularProgressIndicator())
                      : _listaCitas(context, citasFinalizadas),
                ],
              ),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => NewAppointmentScreen()),
            );
          },
          backgroundColor: Theme.of(context).primaryColor,
          shape: CircleBorder(),
          child: const Icon(Icons.add, color: Colors.white),
        ),
      ),
    );
  }

  Widget _listaCitas(BuildContext context, List<Cita> citas) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(32),
      child: Column(
        children: [
          if (citas.isNotEmpty)
            ...citas.map(
              (cita) => FutureBuilder<Widget>(
                future: _buildCita(cita),
                builder: (
                  BuildContext context,
                  AsyncSnapshot<Widget> snapshot,
                ) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return Center(child: CircularProgressIndicator());
                  } else if (snapshot.hasError) {
                    return Center(child: Text('Error: ${snapshot.error}'));
                  } else {
                    return snapshot.data ?? SizedBox();
                  }
                },
              ),
            )
          else
            Center(child: Text("No hay citas para mostrar")),
        ],
      ),
    );
  }

  Future<Widget> _buildCita(Cita cita) async {
    final Sede? sede = await SedeProvider.instance.getRegistro(cita.idSede);

    return GestureDetector(
      onTap:
          () => Navigator.push(
            context,
            MaterialPageRoute(
              builder:
                  (context) => AppointmentDetailsScreen(
                    cita: cita,
                    sede: sede!,
                  ),
            ),
          ),
      child: Card(
        margin: EdgeInsets.symmetric(vertical: 10.0),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        elevation: 3,
        color: Colors.white,
        child: Container(
          padding: EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Cita ${cita.id}',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                          color: Color(0xff0c4454),
                        ),
                      ),
                      SizedBox(height: 10),
                      Text(cita.nomSede, style: TextStyle(fontSize: 11)),
                      SizedBox(height: 20),
                      Text(cita.motivo, style: TextStyle(fontSize: 13)),
                    ],
                  ),
                  if (cita.estado == "PENDIENTE")
                    PopupMenuButton<String>(
                      padding: EdgeInsets.all(6),
                      color: Colors.white,
                      iconColor: Colors.grey[700],
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(25),
                      ),
                      onSelected: (value) async {
                        if (value == 'modificar_${cita.id}_motivo') {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder:
                                  (context) =>
                                  EditAppointmentScreen(
                                    currentCita: cita,
                                    step: 0,
                                  ),
                            ),
                          );
                          setState(() {});
                        } else if (value == 'modificar_${cita.id}_sede') {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder:
                                  (context) =>
                                  EditAppointmentScreen(
                                    currentCita: cita,
                                    step: 2,
                                  ),
                            ),
                          );
                          setState(() {});
                        } else if (value == 'modificar_${cita.id}_fecha') {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder:
                                  (context) =>
                                  EditAppointmentScreen(
                                    currentCita: cita,
                                    step: 3,
                                  ),
                            ),
                          );
                          setState(() {});
                        } else if (value == 'eliminar_${cita.id}') {
                          _showDeleteDialog(cita);
                        }
                      },
                      itemBuilder:
                          (BuildContext context) => <PopupMenuEntry<String>>[
                            PopupMenuItem(
                              value: 'modificar_${cita.id}_motivo',
                              child: Text(
                                'Modificar motivo',
                                style: TextStyle(color: Colors.grey[700]),
                              ),
                            ),
                            PopupMenuItem(
                              value: 'modificar_${cita.id}_sede',
                              child: Text(
                                'Modificar sede',
                                style: TextStyle(color: Colors.grey[700]),
                              ),
                            ),
                            PopupMenuItem(
                              value: 'modificar_${cita.id}_fecha',
                              child: Text(
                                'Modificar fecha',
                                style: TextStyle(color: Colors.grey[700]),
                              ),
                            ),
                            PopupMenuItem(
                              value: 'eliminar_${cita.id}',
                              child: Text(
                                'Eliminar cita',
                                style: TextStyle(color: Colors.grey[700]),
                              ),
                            ),
                          ],
                    ),
                ],
              ),
              SizedBox(height: 16),
              if (cita.estado != "FINALIZADO" &&
                  cita.estado != "EN PROCESO" &&
                  cita.estado != "ELIMINADO POR EL USUARIO")
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      NotificationsController
                              .instance
                              .isNotificationPermsGranted
                          ? "Alerta activada"
                          : "Alerta desactivada",
                      style: TextStyle(fontSize: 11),
                    ),
                    Text(
                      dateFormatter.formatStringDate(cita.fecha),
                      style: TextStyle(fontSize: 11),
                    ),
                  ],
                )
              else
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      dateFormatter.formatStringDate(cita.fecha),
                      style: TextStyle(fontSize: 11),
                    ),
                  ],
                ),
              if (cita.estado == "FINALIZADO")
                Container(
                  width: double.infinity,
                  margin: EdgeInsets.only(top: 6),
                  child: OutlinedButton(
                    onPressed:
                        () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder:
                                (context) =>
                                    ResultadoCitaScreen(citaSeleccionada: cita),
                          ),
                        ),
                    style: OutlinedButton.styleFrom(
                      padding: EdgeInsets.all(12),
                      side: BorderSide(
                        width: 1,
                        color: Theme.of(context).primaryColor,
                      ),
                      overlayColor: Theme.of(context).primaryColor,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.arrow_forward_ios,
                          color: Theme.of(context).primaryColor,
                          size: 11,
                        ),
                        SizedBox(width: 8),
                        Text(
                          "Ver resultado",
                          style: TextStyle(
                            fontSize: 11,
                            color: Theme.of(context).primaryColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
