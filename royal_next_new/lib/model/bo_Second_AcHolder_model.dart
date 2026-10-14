// To parse this JSON data, do
//
//     final BOSecondAccHolder = BORegistrationFromJson(jsonString);

import 'dart:convert';

List<BOSecondAccHolder> BORegistrationFromJson(String str) =>
    List<BOSecondAccHolder>.from(
        json.decode(str).map((x) => BOSecondAccHolder.fromJson(x)));

String BOSecondAccHolderToJson(List<BOSecondAccHolder> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class BOSecondAccHolder {
  BOSecondAccHolder({
    required this.TRACKINGNO,
    required this.jFastName,
    required this.jLastName,
    required this.jDoB,
    required this.jSex,
    required this.jNID,
  });

  String TRACKINGNO;
  String jFastName;
  String jLastName;
  String jDoB;
  String jSex;
  String jNID;

  factory BOSecondAccHolder.fromJson(Map<String, dynamic> json) =>
      BOSecondAccHolder(
        TRACKINGNO: json["TRACKINGNO"],
        jFastName: json["jFastName"],
        jLastName: json["jLastName"],
        jDoB: json["jDoB"],
        jSex: json["jSex"],
        jNID: json["jNID"],
      );

  Map<String, dynamic> toJson() => {
        "TRACKINGNO": TRACKINGNO,
        "jFastName": jFastName,
        "jLastName": jLastName,
        "jDoB": jDoB,
        "jSex": jSex,
        "jNID": jNID,
      };
}
