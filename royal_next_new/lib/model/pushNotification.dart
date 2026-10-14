import 'dart:convert';

pushModel pushModelFromJson(String str) => pushModel.fromJson(json.decode(str));

String pushModelToJson(pushModel data) => json.encode(data.toJson());

class pushModel {
  pushModel({
    required this.title,
    required this.body,
  });

  String title;
  String body;

  factory pushModel.fromJson(Map<String, dynamic> json) => pushModel(
        title: json["title"],
        body: json["body"],
      );

  Map<String, dynamic> toJson() => {
        "title": title,
        "body": body,
      };
}
