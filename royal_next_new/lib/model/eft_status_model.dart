// To parse this JSON data, do
//
//     final eftStatusModel = eftStatusModelFromJson(jsonString);

import 'dart:convert';

EftStatusModel eftStatusModelFromJson(String str) =>
    EftStatusModel.fromJson(json.decode(str));

String eftStatusModelToJson(EftStatusModel data) => json.encode(data.toJson());

class EftStatusModel {
  EftStatusModel({
    required this.eftSumittedRequisitions,
    required this.eftApprovedRequisitions,
  });

  List<EftSumittedRequisition> eftSumittedRequisitions;
  List<EftApprovedRequisition> eftApprovedRequisitions;

  factory EftStatusModel.fromJson(Map<String, dynamic> json) => EftStatusModel(
        eftSumittedRequisitions: List<EftSumittedRequisition>.from(
            json["eftSumittedRequisitions"]
                .map((x) => EftSumittedRequisition.fromJson(x))),
        eftApprovedRequisitions: List<EftApprovedRequisition>.from(
            json["eftApprovedRequisitions"]
                .map((x) => EftApprovedRequisition.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "eftSumittedRequisitions":
            List<dynamic>.from(eftSumittedRequisitions.map((x) => x.toJson())),
        "eftApprovedRequisitions":
            List<dynamic>.from(eftApprovedRequisitions.map((x) => x.toJson())),
      };
}

class EftApprovedRequisition {
  EftApprovedRequisition({
    required this.date,
    required this.code,
    required this.amount,
    required this.status,
  });

  String date;
  String code;
  String amount;
  String status;

  factory EftApprovedRequisition.fromJson(Map<String, dynamic> json) =>
      EftApprovedRequisition(
        date: json["date"],
        code: json["code"],
        amount: json["amount"],
        status: json["status"],
      );

  Map<String, dynamic> toJson() => {
        "date": date,
        "code": code,
        "amount": amount,
        "status": status,
      };
}

class EftSumittedRequisition {
  EftSumittedRequisition({
    required this.date,
    required this.code,
    required this.amount,
    required this.status,
    required this.registered,
    required this.deleted,
    required this.eftSumittedRequisitionIf,
  });

  String date;
  String code;
  String amount;
  String status;
  String registered;
  String deleted;
  String eftSumittedRequisitionIf;

  factory EftSumittedRequisition.fromJson(Map<String, dynamic> json) =>
      EftSumittedRequisition(
        date: json["date"],
        code: json["code"],
        amount: json["amount"],
        status: json["status"],
        registered: json["registered"],
        deleted: json["deleted"],
        eftSumittedRequisitionIf: json["if"],
      );

  Map<String, dynamic> toJson() => {
        "date": date,
        "code": code,
        "amount": amount,
        "status": status,
        "registered": registered,
        "deleted": deleted,
        "if": eftSumittedRequisitionIf,
      };
}
