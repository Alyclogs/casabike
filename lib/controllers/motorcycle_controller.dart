import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';

class MotorcycleController {
  final String _apikey = dotenv.env["NINJA_API_KEY"] ?? "";
  final List<String> marcas = [
    "Honda", "Wanxin", "Bajaj", "Zongshen", "Ronco", "Yamaha", "Kawasaki",
    "Ssenda", "Pulsar", "Lifan", "KTM", "Nexus", "Italika", "RTM", "Haojue"
  ];

  final Map<String, List<Map<String, dynamic>>> _cacheModelos = {};

  Future<List<Map<String, dynamic>>> getModelosCached(String marca) async {
    if (_cacheModelos.containsKey(marca)) {
      return _cacheModelos[marca]!;
    }

    try {
      final response = await http.get(
        Uri.parse('https://api.api-ninjas.com/v1/motorcycles?make=$marca'),
        headers: {'X-Api-Key': _apikey},
      );

      if (response.statusCode == 200) {
        List<Map<String, dynamic>> modelos = (jsonDecode(response.body) as List)
            .map((e) => e as Map<String, dynamic>)
            .toList();

        _cacheModelos[marca] = modelos;
        return modelos;
      }
    } catch (e) {
      print("❌ Error al obtener modelos de $marca: $e");
    }

    return [];
  }

  Future<Map<String, List<Map<String, dynamic>>>> buscarMarcasModelos(String query) async {
    if (query.length < 3) return {};

    Map<String, List<Map<String, dynamic>>> resultados = {};
    final tokens = query.split(' ').where((t) => t.trim().isNotEmpty).toList();
    List<String> matchedMarcas = [];

    for (var token in tokens) {
      var coincidencias = marcas
          .where((m) => m.toLowerCase().contains(token.toLowerCase())).toList();

      matchedMarcas.addAll(coincidencias);
    }
    matchedMarcas = matchedMarcas.toSet().toList();

    if (matchedMarcas.isNotEmpty) {
      for (var marca in matchedMarcas) {
        final List<Map<String, dynamic>> modelos = await getModelosCached(marca);

        if (tokens.length > 1) {
          final restoDeQuery = tokens.where((t) => !matchedMarcas.contains(t));

          for (var word in restoDeQuery) {
            final List<Map<String, dynamic>> modelosFiltrados =
            modelos.where((m) => (m["model"] as String).toLowerCase().startsWith(word.toLowerCase())).toList();

            if (modelosFiltrados.isNotEmpty) {
              resultados[marca] = modelosFiltrados;
            }
          }
        } else {
          resultados[marca] = modelos;
        }
      }
    }
    return resultados;
  }
}