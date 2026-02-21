import 'package:mongo_dart/mongo_dart.dart';
import 'package:taller/models/providers/database.dart';
import '../empleado.dart';

class EmpleadoProvider {
  static final EmpleadoProvider instance = EmpleadoProvider._init();
  late final DbCollection bd = MongoDatabase.instance.collection("empleados");

  EmpleadoProvider._init();

  Future<List<Empleado>> getRegistros() async {
    return bd.find().map((doc) =>
            Empleado.fromJson(doc, doc["_id"]))
        .toList();
  }

  Future<Empleado?> getRegistro(ObjectId id) async {
    final doc = await bd.findOne(where.id(id));
    return Empleado.fromJson(doc!, doc['_id']);
  }

  Future<List<DateTime>?> getHorarioActual(
      ObjectId id, DateTime fechaSeleccionada) async {
    final doc = await bd.findOne(where.id(id));
    if (doc == null) return null;

    final disponibilidad = Map<String, String>.from(
        doc["disponibilidad"] as Map<String, dynamic>);

    const diasReversoMap = ['lun', 'mar', 'mier', 'jue', 'vier', 'sab', 'dom'];
    final String diaActual = diasReversoMap[fechaSeleccionada.weekday - 1];

    final String? rangoHorario = disponibilidad[diaActual];
    if (rangoHorario == null || rangoHorario.toLowerCase() == "no definido") {
      return null;
    }
    final horas = rangoHorario.split('-');
    if (horas.length != 2) return null;

    DateTime parseFecha(String hora) {
      final partes = hora.split(':').map(int.parse).toList();
      return DateTime(fechaSeleccionada.year, fechaSeleccionada.month, fechaSeleccionada.day, partes[0], partes[1]);
    }

    return [
      parseFecha(horas[0]),
      parseFecha(horas[1]),
    ];
  }

  Future<void> addRegistro(Empleado empleado) async {
    await bd.insertOne(empleado.toJson());
  }

  Future<void> updateRegistro(Empleado empleado, Map<String, dynamic> update) async {
    await bd.updateOne(where.id(empleado.id), {
      r'$set': update,
    },);
  }

  Future<void> deleteRegistro(ObjectId id) async {
    await bd.deleteOne(where.id(id));
  }
}
