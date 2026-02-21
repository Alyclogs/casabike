import 'package:taller/models/cita.dart';
import 'package:taller/models/providers/cita_provider.dart';
import 'package:taller/models/providers/sede_provider.dart';
import 'package:taller/models/providers/usuario_provider.dart';
import 'package:taller/models/usuario.dart';
import 'package:taller/views/appointment_details_screen.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../controllers/notifications_controller.dart';
import 'new_appointment_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<StatefulWidget> createState() => HomeScreenState();
}

class HomeScreenState extends State<HomeScreen> {
  Usuario currentUser = UsuarioProvider.instance.usuarioActual;
  late List<Cita> citas = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadCitas();
  }

  Future<void> _loadCitas() async {
    try {
      await CitaProvider.instance.checkAppointmentsStatus();
      final citasList = await CitaProvider.instance.getRegistros(
        UsuarioProvider.instance.usuarioActual.id,
        "PENDIENTE",
      );
      setState(() {
        isLoading = false;
        citas = citasList;
      });
    } catch (e) {
      print('Error al cargar citas: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Text(
                  "Citas pendientes",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ],
            ),
            SizedBox(height: 30),
            Expanded(
              child: SingleChildScrollView(
                child: _listaCitas(
                  context,
                  citas.length > 2 ? citas.sublist(0, 2) : citas,
                ),
              ),
            ),
            SizedBox(height: 16),
            Container(
              width: 200,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: Theme.of(context).primaryColor,
                ),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => NewAppointmentScreen()),
                  );
                },
                child: Text(
                  'Reservar una cita',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _listaCitas(BuildContext context, List<Cita> citas) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (citas.isNotEmpty)
          ...citas.map(
            (cita) => FutureBuilder<Widget>(
              future: _buildCita(cita),
              builder: (BuildContext context, AsyncSnapshot<Widget> snapshot) {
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
        SizedBox(height: 62),
      ],
    );
  }

  Future<Widget> _buildCita(Cita cita) async {
    final sede = await SedeProvider.instance.getRegistro(cita.idSede);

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
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Cita ${cita.id}",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                            color: Color(0xff464646),
                          ),
                        ),
                        if (sede != null) ...[
                          SizedBox(height: 10),
                          Text(sede.nombre, style: TextStyle(fontSize: 11)),
                        ],
                        SizedBox(height: 20),
                        Text(cita.motivo, style: TextStyle(fontSize: 13)),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: 16),
              if (cita.estado != "FINALIZADO")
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
                      DateFormat('dd/MM/yyyy').format(cita.fecha),
                      style: TextStyle(fontSize: 11),
                    ),
                  ],
                )
              else
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      DateFormat('dd/MM/yyyy').format(cita.fecha),
                      style: TextStyle(fontSize: 11),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
