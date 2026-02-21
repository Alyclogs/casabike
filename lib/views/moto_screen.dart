import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:taller/models/providers/recorrido_provider.dart';
import 'package:taller/models/providers/usuario_provider.dart';
import 'package:taller/models/user_motorcycle_data.dart';
import 'package:taller/views/new_recorrido_screen.dart';
import 'package:taller/views/onboarding_screen.dart';
import '../models/recorrido.dart';

class MotoScreen extends StatefulWidget {
  const MotoScreen({super.key});

  @override
  State<MotoScreen> createState() => _MotoScreenState();
}

class _MotoScreenState extends State<MotoScreen> {
  List<Recorrido> _recorridos = [];
  List<FlSpot> _weeklyData = [];
  List<FlSpot> _lastWeekData = [];
  final collection = RecorridoProvider.instance;
  UserMotorcycleData? _datosDeMoto;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    List<Recorrido> recorridos = await collection.getRegistros(
      UsuarioProvider.instance.usuarioActual.id,
    );
    UserMotorcycleData? datosDeMoto = await UsuarioProvider.instance
        .getDatosDeMoto(UsuarioProvider.instance.usuarioActual);

    if (mounted) {
      setState(() {
        _recorridos = recorridos;
        _datosDeMoto = datosDeMoto;
        _generateChartData();
        isLoading = false;
      });
    }
  }

  void _generateChartData() {
    _weeklyData = List.generate(
      7,
      (index) => FlSpot(
        index.toDouble(),
        _recorridos.length > index ? _recorridos[index].distancia : 0,
      ),
    );
    _lastWeekData = List.generate(
      7,
      (index) => FlSpot(
        index.toDouble(),
        _recorridos.length > index + 7 ? _recorridos[index + 7].distancia : 0,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Moto del Usuario',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              if (isLoading)
                                Center(child: CircularProgressIndicator())
                              else if (_datosDeMoto != null) ...[
                                Text('Marca: ${_datosDeMoto!.marca}'),
                                Text(
                                  'Modelo: ${_datosDeMoto!.modelo["model"] ?? "N/A"}',
                                ),
                                Text(
                                  'Año: ${_datosDeMoto!.anioFabricacion ?? "N/A"}',
                                ),
                                Text(
                                  'Motor: ${_datosDeMoto!.modelo["engine"] ?? "N/A"}',
                                  overflow: TextOverflow.visible,
                                ),
                              ] else ...[
                                const Text(
                                  'No has agregado datos sobre tu moto.',
                                ),
                                const SizedBox(height: 15),
                                ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 16,
                                      horizontal: 8,
                                    ),
                                    backgroundColor:
                                    Theme.of(context).primaryColor,
                                  ),
                                  child: const Text(
                                    "Agregar datos de moto",
                                    style: TextStyle(color: Colors.white),
                                  ),
                                  onPressed:
                                      () => Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder:
                                          (context) => OnboardingScreen(
                                        action: 'addData',
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        SizedBox(width: 10),
                        Column(
                          children: [
                            ClipRect(
                              child: Image.asset(
                                'assets/moto.png',
                                height: 100,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    height: 200,
                    child:
                        isLoading
                        ? Center(child: CircularProgressIndicator())
                        : _recorridos.isEmpty
                            ? const Center(child: Text('No has hecho recorridos'),)
                            : LineChart(
                              LineChartData(
                                gridData: FlGridData(show: false),
                                titlesData: FlTitlesData(show: false),
                                borderData: FlBorderData(show: false),
                                lineBarsData: [
                                  LineChartBarData(
                                    spots: _weeklyData,
                                    isCurved: true,
                                    color: Colors.red,
                                  ),
                                  LineChartBarData(
                                    spots: _lastWeekData,
                                    isCurved: true,
                                    color: Colors.blue,
                                  ),
                                ],
                              ),
                            ),
                  ),
                  const SizedBox(height: 16),
                  if (_recorridos.isNotEmpty) ...[
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _recorridos.length,
                      itemBuilder: (context, index) {
                        final recorrido = _recorridos[index];
                        return Container(
                          margin: const EdgeInsets.symmetric(vertical: 8),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Recorrido ${index + 1}', style: const TextStyle(fontWeight: FontWeight.bold,),),
                              Text('Distancia: ${recorrido.distancia} km'),
                              Text('Velocidad: ${recorrido.velocidad} km/h'),
                            ],),);},),
                  ],
                ],
              ),
            ),
          ),
          ElevatedButton(
            onPressed:
                () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (context) => SeguimientoRecorridoScreen(),),),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFF5757),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: const Padding(
              padding: EdgeInsets.symmetric(vertical: 12, horizontal: 32),
              child: Text(
                'Nuevo Recorrido',
                style: TextStyle(color: Colors.white, fontSize: 16),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
