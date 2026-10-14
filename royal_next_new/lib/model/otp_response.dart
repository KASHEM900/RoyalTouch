// To parse this JSON data, do
//
//     final otpResponse = otpResponseFromJson(jsonString);

import 'dart:convert';

OtpResponse otpResponseFromJson(String str) =>
    OtpResponse.fromJson(json.decode(str));

String otpResponseToJson(OtpResponse data) => json.encode(data.toJson());

class OtpResponse {
  OtpResponse({
    required this.message,
    required this.key,
    required this.otp,
  });

  String message;
  String key;
  String otp;

  factory OtpResponse.fromJson(Map<String, dynamic> json) => OtpResponse(
        message: json["message"] ?? 'Royal Message',
        key: json["key"] ?? 'Royal Key',
        otp: json["otp"] ?? 'Royal OTP',
      );

  Map<String, dynamic> toJson() => {
        "message": message,
        "key": key,
        "otp": otp,
      };
}
