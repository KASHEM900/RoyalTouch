import 'dart:convert';
import 'dart:io';

BONIDFNT otpResponseFromJson(String str) => BONIDFNT.fromJson(json.decode(str));

String otpResponseToJson(BONIDFNT data) => json.encode(data.toJson());

class BONIDFNT {
  BONIDFNT({
    required this.trackingNo,
    required this.fNFile, // local file path
  });

  String trackingNo;
  String fNFile; // store file path

  factory BONIDFNT.fromJson(Map<String, dynamic> json) => BONIDFNT(
        trackingNo: json["TrackingNo"],
        fNFile: json["fNFile"] ?? "", // key for file path
      );

  Map<String, dynamic> toJson() => {
        "TrackingNo": trackingNo,
        "fNFile": fNFile,
      };

  File get file => File(fNFile); // get File object if needed
}
