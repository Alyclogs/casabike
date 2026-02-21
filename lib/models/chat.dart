class Chat {
  final String id;
  final String title;
  final String userId;

  Chat(this.id, this.title, this.userId);

  factory Chat.fromJson(Map<String, dynamic> data) {
    return Chat(data["id"] as String, data["title"] as String, data["user_id"] as String);
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "title": title,
      "user_id": userId
    };
  }
}