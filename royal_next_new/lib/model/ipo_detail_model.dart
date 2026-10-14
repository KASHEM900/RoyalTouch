// To parse this JSON data, do
//
//     final ipoDetailModel = ipoDetailModelFromJson(jsonString);

import 'dart:convert';

List<IpoDetailModel> ipoDetailModelFromJson(String str) => List<IpoDetailModel>.from(json.decode(str).map((x) => IpoDetailModel.fromJson(x)));

String ipoDetailModelToJson(List<IpoDetailModel> data) => json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class IpoDetailModel {
  IpoDetailModel({
    required this.ipocName,
    required this.ipoName,
    required this.lotSize,
    required this.price,
    required this.startDate,
    required this.endDate,
    required this.tPrice,
  });

  String ipocName;
  String ipoName;
  String lotSize;
  String price;
  String startDate;
  String endDate;
  String tPrice;

  factory IpoDetailModel.fromJson(Map<String, dynamic> json) => IpoDetailModel(
    ipocName: json["ipocName"],
    ipoName: json["ipoName"],
    lotSize: json["lotSize"],
    price: json["price"],
    startDate: json["startDate"],
    endDate: json["endDate"],
    tPrice: json["tPrice"],
  );

  Map<String, dynamic> toJson() => {
    "ipocName": ipocName,
    "ipoName": ipoName,
    "lotSize": lotSize,
    "price": price,
    "startDate": startDate,
    "endDate": endDate,
    "tPrice": tPrice,
  };
}
