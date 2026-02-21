import 'package:flutter/material.dart';
import 'package:taller/views/components/utils.dart';

class SelectorMotivoCita extends StatefulWidget {
  final Function(String) onSeleccionado;
  const SelectorMotivoCita({super.key, required this.onSeleccionado});

  @override
  State<StatefulWidget> createState() => SelectorMotivoCitaState();
}

class SelectorMotivoCitaState extends State<SelectorMotivoCita> {
  final GlobalKey<FormState> _formKey = GlobalKey();
  final motivoController = TextEditingController();
  String? motivoSeleccionado;

  List<String> motivos = [
    "Revisión técnica general",
    "Mantenimiento preventivo",
    "Cambio de aceite",
    "Revisión de frenos",
    "Ajuste de cadena o transmisión",
    "Cambio de llantas",
    "Problema con la batería",
    "Fallas en el arranque",
    "Pérdida de potencia del motor",
    "Revisión del sistema eléctrico",
    "Cambio de bujías",
    "Ajuste de suspensión",
    "Fugas de líquidos (aceite, refrigerante, frenos)",
    "Ruido o vibraciones extrañas",
    "Diagnóstico general",
    "Inspección pre-viaje",
    "Instalación de accesorios",
    "Revisión de luces y señales",
    "Problema con el embrague",
    "Escaneo de sensores y ECU",
    "Otros (describir el problema)",
  ];

  void describirProblema() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          contentPadding: EdgeInsets.all(15),
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(35)),
          ),
          title: Text("Describe el problema"),
          content: Form(key: _formKey, child: buildInputField(
            context,
            "Comienza a escribir...",
            controller: motivoController,
            caps: TextCapitalization.sentences,
            validator: true,
            maxLength: 100,
            multiline: true,
          ),),
          actions: [
            TextButton(
              onPressed: () {
                if (_formKey.currentState!.validate()) {
                  _formKey.currentState!.save();
                  setState(() {
                    motivoSeleccionado = motivoController.text;
                  });
                  widget.onSeleccionado(motivoController.text);
                }
              },
              child: Text("Listo"),
            ),
          ],
        );
      },
    );
  }

  Widget buildMotivo(String motivo) {
    bool isSelected = motivoSeleccionado == motivo;

    return Container(
      margin: EdgeInsets.symmetric(vertical: 5),
      padding: EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: isSelected ? Theme.of(context).primaryColor : null,
        borderRadius: BorderRadius.circular(15),
        border: Border.fromBorderSide(BorderSide(color: Colors.grey)),
      ),
      child: ListTile(
        title: Text(
          motivo,
          style:
              isSelected
              ? Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: Colors.white)
                  : Theme.of(context).textTheme.bodyMedium,
        ),
        onTap: () {
          setState(() {
              motivoSeleccionado = motivo;
            isSelected = true;
          });
          if (motivo == "Otros (describir el problema)") {
            describirProblema();
          } else {
            widget.onSeleccionado(motivo);
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(children: [...motivos.map((motivo) => buildMotivo(motivo))]);
  }
}
