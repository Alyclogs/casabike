import 'package:mongo_dart/mongo_dart.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class MongoDatabase {
  static final _username = dotenv.env["MONGO_USERNAME"];
  static final _password = dotenv.env["MONGO_PASSWORD"];
  static late final Db instance;

  MongoDatabase._();

  static Future<void> initDatabase() async {
    instance = await Db.create("mongodb+srv://$_username:$_password@cluster0.7d31h.mongodb.net/test?retryWrites=true&w=majority&appName=Cluster0");
    await instance.open();
  }
}