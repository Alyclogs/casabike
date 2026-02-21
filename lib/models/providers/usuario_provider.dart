import 'package:mongo_dart/mongo_dart.dart';
import 'package:taller/models/providers/database.dart';
import 'package:taller/models/user_motorcycle_data.dart';
import 'package:taller/models/usuario.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UsuarioProvider {
  static final UsuarioProvider instance = UsuarioProvider._init();
  final DbCollection bd = MongoDatabase.instance.collection("usuarios");
  late Usuario usuarioActual;

  UsuarioProvider._init();

  Future<List<Usuario>> getRegistros() async {
    final registros = await bd
        .find()
        .map((doc) => Usuario.fromJson(doc, doc['_id']))
        .toList();


    return registros;
  }

  Future<Usuario?> getSesion(String sessionId) async {
    final doc = await bd.findOne(where.id(ObjectId.parse(sessionId)));

    
    return doc != null ? Usuario.fromJson(doc, doc['_id']) : null;
  }

  Future<Usuario?> getRegistro(String telefono) async {
    final doc = await bd.findOne(where.eq('telefono', telefono));
    print('Usuario encontrado con el numero $telefono: $doc');
    return doc != null ? Usuario.fromJson(doc, doc['_id']) : null;
  }

  Future<Usuario?> getRegistroPorEmail(String email) async {
    final doc = await bd.findOne(where.eq('correo', email));
    return doc != null ? Usuario.fromJson(doc, doc['_id']) : null;
  }

  Future<void> addRegistro(Usuario usuario) async {
    await bd.insertOne(usuario.toJson());

    
  }

  Future<void> updateRegistro(Usuario usuario, Map<String, dynamic> update) async {
      await bd.updateOne(where.id(usuario.id), {
        r'$set': update,
      },);
  }

  Future<void> deleteRegistro(String id) async {
    await bd.deleteOne(where.id(ObjectId.parse(id)));
  }

  Future<bool> validarUsuario(String correo, String pass) async {
    final registro = await bd.findOne({"correo": correo, "contrasena": pass});
    
    return registro != null;
  }

  Future<Usuario?> getUsuario(String correo, String pass) async {
    final registro = await bd.findOne({"correo": correo, "contrasena": pass});
    
    return registro != null ? Usuario.fromJson(registro, registro['_id']) : null;
  }

  Future<void> addDatosDeMoto(UserMotorcycleData data) async {
    try {
      final collection = MongoDatabase.instance.collection("datos_motos");
      await collection.insertOne(data.toJson());
      
    } catch (e) {
      print("Error al añadir datos de moto: $e");
    }
  }

  Future<UserMotorcycleData?> getDatosDeMoto(Usuario usuario) async {
    final collection = MongoDatabase.instance.collection("datos_motos");
    final registro = await collection.findOne(
      where.eq('idUsuario', usuario.id),
    );
    
    return registro != null
        ? UserMotorcycleData.fromJson(registro, registro['_id'])
        : null;
  }

  Future<void> guardarToken(String userId, String token) async {
    final collection = MongoDatabase.instance.collection("tokens");

    await collection.insertOne({
      'userId': userId,
      'token': token,
      'createdAt': DateTime.now().toUtc(),
    });

    
  }

  Future<void> guardarSesion(String id) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('usuario_id', id);
  }

  Future<String?> obtenerSesionGuardada() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('usuario_id');
  }

  Future<void> cerrarSesion() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('usuario_id');
  }
}
