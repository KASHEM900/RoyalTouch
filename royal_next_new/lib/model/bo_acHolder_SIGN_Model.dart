import 'dart:convert';
import 'dart:io';

BOSIGN otpResponseFromJson(String str) => BOSIGN.fromJson(json.decode(str));

String otpResponseToJson(BOSIGN data) => json.encode(data.toJson());

class BOSIGN {
  BOSIGN({
    required this.trackingNo,
    required this.fSFile, // local file path
  });

  String trackingNo;
  String fSFile; // store file path

  factory BOSIGN.fromJson(Map<String, dynamic> json) => BOSIGN(
        trackingNo: json["TrackingNo"],
        fSFile: json["fSFile"] ?? "", // key for file path
      );

  Map<String, dynamic> toJson() => {
        "TrackingNo": trackingNo,
        "fSFile": fSFile,
      };

  File get file => File(fSFile); // get File object if needed
}
