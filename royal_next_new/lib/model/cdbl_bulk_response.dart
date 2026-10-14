// To parse this JSON data, do
//
//     final cdblBulkResponse = cdblBulkResponseFromJson(jsonString);

import 'dart:convert';

CdblBulkResponse cdblBulkResponseFromJson(String str) => CdblBulkResponse.fromJson(json.decode(str));

String cdblBulkResponseToJson(CdblBulkResponse data) => json.encode(data.toJson());

class CdblBulkResponse {
  CdblBulkResponse({
    required this.mrNo,
  });

  String mrNo;

  factory CdblBulkResponse.fromJson(Map<String, dynamic> json) => CdblBulkResponse(
    mrNo: json["mr_no"],
  );

  Map<String, dynamic> toJson() => {
    "mr_no": mrNo,
  };
}
