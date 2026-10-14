// To parse this JSON data, do
//
//     final ipoDetailModel = ipoDetailModelFromJson(jsonString);

// ignore_for_file: non_constant_identifier_names

import 'dart:convert';

List<IndexModel> indexModelFromJson(String str) =>
    List<IndexModel>.from(json.decode(str).map((x) => IndexModel.fromJson(x)));

String indexModelToJson(List<IndexModel> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class IndexModel {
  IndexModel({
    required this.idX_INDEX_ID,
    required this.idX_CAPITAL_VALUE,
    //  required this.idX_DATE_TIME,
    required this.idX_DEVIATION,
    required this.lDX_PERCENTAGE_DEVIATION,
    // required this.endDate,
    //  required this.tPrice,
  });

  String idX_INDEX_ID;
//  String idX_DATE_TIME;
  String idX_CAPITAL_VALUE;
  String idX_DEVIATION;
  String lDX_PERCENTAGE_DEVIATION;
//  String endDate;
//  String tPrice;

  factory IndexModel.fromJson(Map<String, dynamic> json) => IndexModel(
        idX_INDEX_ID: json["idX_INDEX_ID"],
        // idX_DATE_TIME: json["idX_DATE_TIME"],
        idX_CAPITAL_VALUE: json["idX_CAPITAL_VALUE"].toString(),
        idX_DEVIATION: json["idX_DEVIATION"].toString(),
        lDX_PERCENTAGE_DEVIATION: json["lDX_PERCENTAGE_DEVIATION"].toString(),
        //  endDate: json["endDate"],
        //  tPrice: json["tPrice"],
      );

  Map<String, dynamic> toJson() => {
        "idX_INDEX_ID": idX_INDEX_ID,
        //  "idX_DATE_TIME": idX_DATE_TIME,
        "idX_CAPITAL_VALUE": idX_CAPITAL_VALUE,
        "idX_DEVIATION": idX_DEVIATION,
        "lDX_PERCENTAGE_DEVIATION": lDX_PERCENTAGE_DEVIATION,
        // "endDate": endDate,
        //  "tPrice": tPrice,
      };
}
