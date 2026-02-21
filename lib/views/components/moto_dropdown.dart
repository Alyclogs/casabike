import 'package:flutter/material.dart';
import 'package:taller/controllers/motorcycle_controller.dart';

class MotoDropdownScreen extends StatefulWidget {
  final Function(String, Map<String, dynamic>) onSeleccionado;
  const MotoDropdownScreen({super.key, required this.onSeleccionado});

  @override
  State<MotoDropdownScreen> createState() => _MotoDropdownScreenState();
}

class _MotoDropdownScreenState extends State<MotoDropdownScreen> {
  final MotorcycleController motoController = MotorcycleController();
  final inputController = TextEditingController();

  Map<String, List<Map<String, dynamic>>> motos = {};
  Map<String, bool> expandedState = {};
  String querySearch = "";
  bool isLoading = false;

  void _buscarMotos(String query) async {
    setState(() => isLoading = true);

    final motosList = await motoController.buscarMarcasModelos(query);

    setState(() {
      motos = motosList;
      isLoading = false;
      print("📌 Motos encontradas: $motos");
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        TextField(
          controller: inputController,
          decoration: InputDecoration(
            hintText: "Busca marca o modelo...",
            prefixIcon: Icon(Icons.search),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          ),
          onChanged: (query) {
            setState(() {
              querySearch = query;
            });
            if (query.length >= 3) {
              _buscarMotos(query);
            } else {
              setState(() => motos.clear());
            }
          },
        ),
        const SizedBox(height: 10),
        if (isLoading && querySearch.isNotEmpty)
          const Center(child: CircularProgressIndicator())
        else
          buildDropdownMenu(),
      ],
    );
  }

  Widget buildDropdownMenu() {
    List<Widget> items = [];

    if (motos.isEmpty && querySearch.isNotEmpty && querySearch.length >= 3) {
      final datos = querySearch.split(' ');
      if (datos.length > 1) {
        items.add(_buildMenuItem(datos[0], {"model": datos.where((e) => e != datos[0]).join(' ')}, true));
      }
    }

    motos.forEach((marca, modelos) {
      bool isExpanded = expandedState[marca] ?? true;
      items.add(_buildMenu(marca, isExpanded));

      if (isExpanded) {
        for (var modelo in modelos) {
          items.add(_buildMenuItem(marca, modelo, false));
        }
      }
    });

    return SizedBox(
        height: 250, child: ListView(shrinkWrap: true, children: items));
  }

  Widget _buildMenu(String marca, bool isExpanded) {
    return GestureDetector(
      onTap: () => setState(() => expandedState[marca] = !isExpanded),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Icon(
              isExpanded
                  ? Icons.keyboard_arrow_down
                  : Icons.keyboard_arrow_right,
            ),
            const SizedBox(width: 10),
            Text(
              marca,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuItem(String marca, Map<String, dynamic> modelo, bool notInRegister) {
    return GestureDetector(
      onTap: () {
        setState(() {
          inputController.text = "$marca ${modelo["model"]}";
          inputController.text = inputController.text.trim();
        });
        widget.onSeleccionado(marca, modelo);
      },
      child: Padding(
        padding: const EdgeInsets.only(left: 30, bottom: 5),
        child: Text(notInRegister ? "$marca ${modelo["model"]}" : modelo["model"], style: const TextStyle(fontSize: 13)),
      ),
    );
  }
}
