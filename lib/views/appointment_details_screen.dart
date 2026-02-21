import 'package:taller/models/cita.dart';
import 'package:taller/models/sede.dart';
import 'package:taller/views/components/utils.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class AppointmentDetailsScreen extends StatelessWidget {
  final Cita cita;
  final Sede sede;

  const AppointmentDetailsScreen({super.key, required this.cita, required this.sede});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          title: Text("Detalles de cita"),
        ),
        body: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                buildInfoRow("ID de Cita: ", cita.id, size: 18),
                SizedBox(
                  height: 42,
                ),
                buildInfoRow("Fecha y hora de la cita: ",
                    DateFormat('dd-MM-yyyy HH:mm').format(cita.fecha)),
                SizedBox(
                  height: 15,
                ),
                buildInfoRow("Sede: ", '${sede.nombre} (${sede.direccion})'),
                SizedBox(
                  height: 15,
                ),
                buildInfoRow("Motivo: ", cita.motivo),
                SizedBox(
                  height: 15,
                ),
                buildInfoRow("Estado: ", cita.estado,
                    otherComponent: Container(
                      padding: EdgeInsets.all(12),
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(15.0),
                          border: Border.fromBorderSide(BorderSide(
                              color: cita.estado == "PENDIENTE" || cita.estado == "EN PROCESO"
                                  ? Colors.yellow
                                  : cita.estado == "FINALIZADO"
                                      ? Colors.greenAccent
                                      : Colors.red))),
                      child: Text(
                        cita.estado,
                        style: TextStyle(
                            color: cita.estado == "PENDIENTE" || cita.estado == "EN PROCESO"
                                ? Colors.yellow
                                : cita.estado == "FINALIZADO"
                                    ? Colors.greenAccent
                                    : Colors.red),
                      ),
                    )),
              ],
            ),
          ),
        ));
  }
}
