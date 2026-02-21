import 'package:mongo_dart/mongo_dart.dart';
import '../chat.dart';
import 'database.dart';

class ChatProvider {
  static final ChatProvider instance = ChatProvider._init();
  late final DbCollection bd = MongoDatabase.instance.collection("citas");

  ChatProvider._init();
  
  Future<List<Chat>> getChats(ObjectId userId) async {
    List<Chat> chats = [];
    final results = await bd.find(where.eq('user_id', userId)).toList();

    for (var result in results) {
      chats.add(Chat(result["_id"], result["title"], result["user_id"]));
    }
    return chats;
  }
}