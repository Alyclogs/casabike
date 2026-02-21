import 'package:mongo_dart/mongo_dart.dart';
import 'package:taller/models/providers/database.dart';
import 'package:taller/models/sede.dart';

class SedeProvider{
  static final SedeProvider instance = SedeProvider._init();
  final DbCollection bd = MongoDatabase.instance.collection("sedes");
  late Sede sedeActual;

  SedeProvider._init();

  Future<List<Sede>> getRegistros() async {
    return await bd.find().map((doc) => Sede.fromJson(doc, doc['_id'])).toList();
  }

  Future<Sede?> getRegistro(ObjectId id) async {
    final doc = await bd.findOne(where.id(id));
    return doc != null ? Sede.fromJson(doc, doc['_id']) : null;
  }

  Future<Sede?> getRegistroFromNombre(String nombre) async {
    final doc = await bd.findOne(where.eq('nombre', nombre));
    return doc != null ? Sede.fromJson(doc, doc['_id']) : null;
  }

  Future<void> addRegistro(Sede sede) async {
    await bd.insertOne(sede.toJson());
  }

  Future<void> updateRegistro(ObjectId id, Map<String, dynamic> update) async {
    await bd.updateOne(where.id(id), {
      r'$set': update,
    },);
  }

  Future<void> deleteRegistro(ObjectId id) async {
    await bd.deleteOne(where.id(id));
  }

  List<DateTime> getHorarioActual(
      Sede sedeSeleccionada, DateTime fechaSeleccionada) {

    final disponibilidad = sedeSeleccionada.horario;

    const diasReversoMap = ['lun', 'mar', 'mier', 'jue', 'vier', 'sab', 'dom'];
    final String diaActual = diasReversoMap[fechaSeleccionada.weekday - 1];

    final String? rangoHorario = disponibilidad[diaActual];
    if (rangoHorario == null || rangoHorario.toLowerCase() == "no definido") {
      return [];
    }
    final horas = rangoHorario.split('-');
    if (horas.length != 2) return [];

    DateTime parseFecha(String hora) {
      final partes = hora.split(':').map(int.parse).toList();
      return DateTime(fechaSeleccionada.year, fechaSeleccionada.month, fechaSeleccionada.day, partes[0], partes[1]);
    }

    return [
      parseFecha(horas[0]),
      parseFecha(horas[1]),
    ];
  }
}