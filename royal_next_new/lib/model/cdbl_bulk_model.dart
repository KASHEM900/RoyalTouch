// To parse this JSON data, do
//
//     final cdblBulkModel = cdblBulkModelFromMap(jsonString);

import 'dart:convert';

CdblBulkModel cdblBulkModelFromMap(String str) =>
    CdblBulkModel.fromMap(json.decode(str));

String cdblBulkModelToMap(CdblBulkModel data) => json.encode(data.toMap());

class CdblBulkModel {
  CdblBulkModel({
    required this.cdblBulkReceive,
  });

  List<CdblBulkReceive> cdblBulkReceive;

  factory CdblBulkModel.fromMap(Map<String, dynamic> json) => CdblBulkModel(
        cdblBulkReceive: List<CdblBulkReceive>.from(
            json["CDBLBulkReceive"].map((x) => CdblBulkReceive.fromMap(x))),
      );

  Map<String, dynamic> toMap() => {
        "CDBLBulkReceive":
            List<dynamic>.from(cdblBulkReceive.map((x) => x.toMap())),
      };
}

class CdblBulkReceive {
  CdblBulkReceive({
    required this.rCode,
    required this.name,
    required this.year,
    required this.totalAmount,
    required this.startYear,
    required this.endYear,
  });

  String rCode;
  String name;
  String year;
  String totalAmount;
  String startYear;
  String endYear;

  factory CdblBulkReceive.fromMap(Map<String, dynamic> json) => CdblBulkReceive(
        rCode: json["RCode"],
        name: json["Name"],
        year: json["Year"],
        totalAmount: json["TotalAmount"],
        startYear: json["StartYear"],
        endYear: json["EndYear"],
      );

  Map<String, dynamic> toMap() => {
        "RCode": rCode,
        "Name": name,
        "Year": year,
        "TotalAmount": totalAmount,
        "StartYear": startYear,
        "EndYear": endYear,
      };
}
