// To parse this JSON data, do
//
//     final serverResponse = serverResponseFromJson(jsonString);

import 'dart:convert';

ServerResponse serverResponseFromJson(String str) =>
    ServerResponse.fromJson(json.decode(str));

String serverResponseToJson(ServerResponse data) => json.encode(data.toJson());

class ServerResponse {
  ServerResponse({
    required this.message,
    required this.success,
    this.otp,
  });

  String message;
  String? otp;
  bool success;

  factory ServerResponse.fromJson(Map<String, dynamic> json) => ServerResponse(
        message: json["message"],
        success: json["success"],
        otp: json["otp"]?.toString(),
      );

  Map<String, dynamic> toJson() => {
        "message": message,
        if (otp != null) "otp": otp,
      };
}
