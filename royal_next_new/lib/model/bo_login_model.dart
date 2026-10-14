// To parse this JSON data, do
//
//     final otpResponse = otpResponseFromJson(jsonString);

import 'dart:convert';

BOLogin otpResponseFromJson(String str) => BOLogin.fromJson(json.decode(str));

String otpResponseToJson(BOLogin data) => json.encode(data.toJson());

class BOLogin {
  BOLogin({
    required this.TrackingNo,
    required this.Password,
  });

  String TrackingNo;
  String Password;

  factory BOLogin.fromJson(Map<String, dynamic> json) => BOLogin(
        TrackingNo: json["TrackingNo"],
        Password: json["key"],
      );

  Map<String, dynamic> toJson() => {
        "TrackingNo": TrackingNo,
        "Password": Password,
      };
}
