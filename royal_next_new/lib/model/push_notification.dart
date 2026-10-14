import 'dart:core';

class Notification1 {
  final int id;
  final String title;
  final String body;
  final int read;

  Notification1({required this.id, required this.title, required this.body, required this.read});

  Notification1.fromMap(Map<String, dynamic> res)
      : id = res["id"],
        title = res["title"],
        body = res["body"],
        read = res["read"];

  Map<String, Object> toMap() {
    return {"id": id, "title": title, "body": body, "read": read};
  }
}
