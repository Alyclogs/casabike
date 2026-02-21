import 'package:mongo_dart/mongo_dart.dart';
import 'package:taller/models/providers/database.dart';
import '../recorrido.dart';

class RecorridoProvider {
  static final RecorridoProvider instance = RecorridoProvider._init();
  late final DbCollection bd = MongoDatabase.instance.collection("recorridos");

  RecorridoProvider._init();

  Future<List<Recorrido>> getRegistros(ObjectId usuarioId) async {
    return bd.find(where.eq('idUsuario', usuarioId)).map((doc) =>
            Recorrido.fromJson(doc))
        .toList();
  }

  Future<Recorrido?> getRegistro(ObjectId id) async {
    final doc = await bd.findOne(where.id(id));
    return Recorrido.fromJson(doc!);
  }

  Future<void> addRegistro(Recorrido recorrido) async {
    await bd.insertOne(recorrido.toJson());
  }

  Future<void> updateRegistro(Recorrido recorrido, Map<String, dynamic> update) async {
    await bd.replaceOne(where.id(recorrido.id), {
      r'$set': update,
    },);
  }

  Future<void> deleteRegistro(ObjectId id) async {
    await bd.deleteOne(where.id(id));
  }
}
