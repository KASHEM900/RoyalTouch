// To parse this JSON data, do
//
//     final loginResponse = loginResponseFromJson(jsonString);

import 'dart:convert';

LoginResponse loginResponseFromJson(String str) =>
    LoginResponse.fromJson(json.decode(str));

String loginResponseToJson(LoginResponse data) => json.encode(data.toJson());

class LoginResponse {
  LoginResponse({
    required this.success,
    //required this.error,
    required this.key,
  });

  String success;
  String error = "Test Error";
  String key;

  factory LoginResponse.fromJson(Map<String, dynamic> json) => LoginResponse(
        success: json["success"],
        //error: json["error"],
        key: json["key"],
      );

  Map<String, dynamic> toJson() => {
        "success": success,
        //"error": error,
        "key": key,
      };
}
