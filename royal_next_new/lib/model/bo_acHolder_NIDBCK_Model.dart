import 'dart:convert';
import 'dart:io';

BONIDBCK otpResponseFromJson(String str) => BONIDBCK.fromJson(json.decode(str));

String otpResponseToJson(BONIDBCK data) => json.encode(data.toJson());

class BONIDBCK {
  BONIDBCK({
    required this.trackingNo,
    required this.fNBFile, // local file path
  });

  String trackingNo;
  String fNBFile; // store file path

  factory BONIDBCK.fromJson(Map<String, dynamic> json) => BONIDBCK(
        trackingNo: json["TrackingNo"],
        fNBFile: json["fNBFile"] ?? "", // key for file path
      );

  Map<String, dynamic> toJson() => {
        "TrackingNo": trackingNo,
        "fNBFile": fNBFile,
      };

  File get file => File(fNBFile); // get File object if needed
}
