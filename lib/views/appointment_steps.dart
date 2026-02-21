import 'package:easy_date_timeline/easy_date_timeline.dart';
import 'package:flutter/material.dart';
import 'package:taller/models/providers/cita_provider.dart';
import 'package:taller/models/providers/usuario_provider.dart';
import 'package:taller/models/sede.dart';
import '../controllers/map_controller.dart';
import 'components/horario_selector.dart';
import 'components/map_view.dart';
import 'components/motivo_selector.dart';
import 'components/moto_dropdown.dart';
import 'components/utils.dart';

  Widget buildStep1({required Function(String) onSeleccionado}) {
    return SingleChildScrollView(
        child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(height: 20),
        Text(
          "¿Cuál es el motivo de tu cita?",
          style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 20),
        SizedBox(
          height: 250,
          child: SingleChildScrollView(
            child: SelectorMotivoCita(
                onSeleccionado: (motivo) => onSeleccionado(motivo)
            ),
          ),
        ),
      ],
        ),
    );
  }

  Widget buildStep2({required Function(String, Map<String, dynamic>) onSeleccionado}) {
    return SingleChildScrollView(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            "¿Qué marca y modelo de moto tienes?",
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 20),
          MotoDropdownScreen(
            onSeleccionado: (marca, modelo) => onSeleccionado(marca, modelo)
          ),
        ],
      ),
    );
  }

  Future<bool> obtenerSedePreferida() async {
    final controller = MapController();
    final sedePref = await controller.obtenerSedePreferida();
    return sedePref != null;
  }

  Widget buildStep3(
      {required Function(Sede) onSeleccionado, required bool sedePreferidaSet, required Function(bool?) onSedePreferidaChanged}) {
    final controller = MapController();

    return Column(
      children: [
        Text(
          "Selecciona la sede más cercana",
          style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 15),
        SingleChildScrollView(
          child: Container(
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(35)),
            height: 230,
            child: MapaConMarcadores(
              onSeleccionado: (sede) => onSeleccionado(sede)
            ),
          ),
        ),
        SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Checkbox(
              value: sedePreferidaSet,
              onChanged: (value) async => onSedePreferidaChanged(value)
            ),
            Text("Guardar mi selección"),
          ],
        ),
      ],
    );
  }

  bool setToday = false;

  Widget buildStep4(
      {required BuildContext context, required Function(bool?) onSetTodayChanged, DateTime? selectedDate, required Function(DateTime) onDateChanged, required TextEditingController horaController, Sede? sedeSeleccionada, required Function(TimeOfDay) onHoraSeleccionada}) {
    return SingleChildScrollView(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            "¿En qué fecha deseas agendar tu cita?",
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Checkbox(
                value: setToday,
                onChanged: (value) => onSetTodayChanged(value)
              ),
              Text("Hoy"),
            ],
          ),
          EasyDateTimeLinePicker(
            focusedDate: selectedDate ?? DateTime.now(),
            firstDate: DateTime.now(),
            lastDate: DateTime.now().add(Duration(days: 15)),
            onDateChange: (date) => onDateChanged(date)
          ),
          SizedBox(height: 20),
          buildInputField(
            context,
            "Selecciona una hora",
            controller: horaController,
            enabled: false,
            onTap: () => selectTime(context, selectedDate, sedeSeleccionada, onHoraSeleccionada),
          ),
          SizedBox(height: 20),
        ],
      ),
    );
  }

  void selectTime(BuildContext context, DateTime? selectedDate, Sede? sedeSeleccionada, Function(TimeOfDay) onSeleccionado) {
    if (selectedDate == null) {
      return showInfoDialog(context, "Error", "Seleccione un día primero");
    } else {
      final selector = HorarioSelector(
        fechaSeleccionada: selectedDate,
        obtenerHorariosOcupados: CitaProvider.instance.obtenerHorariosOcupados,
        idCliente: UsuarioProvider.instance.usuarioActual.id,
        sedeSeleccionada: sedeSeleccionada!,
        onError: (error) => showInfoDialog(context, "Error", error),
      );

      selector.mostrar(context, (TimeOfDay seleccionado) => onSeleccionado(seleccionado));
    }
}