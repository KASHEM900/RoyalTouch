// To parse this JSON data, do
//
//     final appliedIpoModel = appliedIpoModelFromJson(jsonString);

import 'dart:convert';

List<AppliedIpoModel> appliedIpoModelFromJson(String str) =>
    List<AppliedIpoModel>.from(
        json.decode(str).map((x) => AppliedIpoModel.fromJson(x)));

String appliedIpoModelToJson(List<AppliedIpoModel> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class AppliedIpoModel {
  AppliedIpoModel({
    required this.sl,
    required this.applyDate,
    required this.ipoName,
    required this.mrNo,
    required this.acType,
    required this.rcvType,
    required this.applyFrom,
    required this.appliedStatus,
    required this.ipoResult,
  });

  String sl;
  String applyDate;
  String ipoName;
  String mrNo;
  String acType;
  String rcvType;
  String applyFrom;
  String appliedStatus;
  String ipoResult;

  factory AppliedIpoModel.fromJson(Map<String, dynamic> json) =>
      AppliedIpoModel(
        sl: json["sl"],
        applyDate: json["applyDate"],
        ipoName: json["ipoName"],
        mrNo: json["mrNo"],
        acType: json["acType"],
        rcvType: json["rcvType"],
        applyFrom: json["applyFrom"],
        appliedStatus: json["appliedStatus"],
        ipoResult: json["ipoResult"],
      );

  Map<String, dynamic> toJson() => {
        "sl": sl,
        "applyDate": applyDate,
        "ipoName": ipoName,
        "mrNo": mrNo,
        "acType": acType,
        "rcvType": rcvType,
        "applyFrom": applyFrom,
        "appliedStatus": appliedStatus,
        "ipoResult": ipoResult,
      };
}
