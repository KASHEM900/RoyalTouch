import 'dart:convert';
import 'dart:io';

BOACImage otpResponseFromJson(String str) =>
    BOACImage.fromJson(json.decode(str));

String otpResponseToJson(BOACImage data) => json.encode(data.toJson());

class BOACImage {
  BOACImage({
    required this.trackingNo,
    required this.fIFilePath, // local file path
  });

  String trackingNo;
  String fIFilePath; // store file path

  factory BOACImage.fromJson(Map<String, dynamic> json) => BOACImage(
        trackingNo: json["TrackingNo"],
        fIFilePath: json["fIFilePath"] ?? "", // key for file path
      );

  Map<String, dynamic> toJson() => {
        "TrackingNo": trackingNo,
        "fIFilePath": fIFilePath,
      };

  File get file => File(fIFilePath); // get File object if needed
}
